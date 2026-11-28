using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Components.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;
using System.Net.Http.Json;
using System.Security.Claims;
using TransportesDosGuri.Core.Common;
using TransportesDosGuri.Core.DTOs;
using TransportesDosGuri.Core.Interfaces;
using TransportesDosGuri.Infrastructure.Auth;

namespace TransportesDosGuri.Infrastructure.Services
{
    public class AuthService : IAuthService
    {
        private readonly HttpClient _httpClient;
        private readonly ITokenStorageService _tokenStorage;
        private readonly AuthenticationStateProvider _authStateProvider;
        private readonly IHttpContextAccessor _httpContextAccessor;
        private readonly ILogger<AuthService> _logger;
        private static readonly SemaphoreSlim _refreshLock = new(1, 1);

        public AuthService(
            HttpClient httpClient,
            ITokenStorageService tokenStorage,
            AuthenticationStateProvider authStateProvider,
            IHttpContextAccessor httpContextAccessor,
            ILogger<AuthService> logger)
        {
            _httpClient = httpClient;
            _tokenStorage = tokenStorage;
            _authStateProvider = authStateProvider;
            _httpContextAccessor = httpContextAccessor;
            _logger = logger;
        }

        public async Task<bool> RegisterAsync(RegisterDTO registerDto)
        {
            var response = await _httpClient.PostAsJsonAsync("/api/v1/Account/Register", registerDto);
            return response.IsSuccessStatusCode;
        }

        public async Task<bool> LoginAsync(LoginDTO loginDto)
        {
            try
            {
                var response = await _httpClient.PostAsJsonAsync("/api/v1/Account/Login", loginDto);
                if (!response.IsSuccessStatusCode) return false;

                var result = await response.Content.ReadFromJsonAsync<AuthResponseDTO>();
                var jwtToken = result?.TokenData?.JwtToken;
                var refreshToken = result?.TokenData?.RefreshToken;

                if (string.IsNullOrEmpty(jwtToken) || string.IsNullOrEmpty(refreshToken))
                    return false;

                var claims = CustomAuthStateProvider.ParseClaimsFromJwt(jwtToken);

                await _tokenStorage.SetTokensAsync(jwtToken, refreshToken);

                var context = _httpContextAccessor.HttpContext;
                if (context != null)
                {
                    var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);

                    var authProperties = new AuthenticationProperties();
                    authProperties.StoreTokens(new[]
                    {
                        new AuthenticationToken { Name = "access_token", Value = jwtToken },
                        new AuthenticationToken { Name = "refresh_token", Value = refreshToken }
                    });

                    await context.SignInAsync(
                        CookieAuthenticationDefaults.AuthenticationScheme,
                        new ClaimsPrincipal(identity),
                        authProperties);
                }

                ((CustomAuthStateProvider)_authStateProvider).MarkUserAsAuthenticated(jwtToken);
                return true;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Erro ao realizar LoginAsync");
                return false;
            }
        }

        public async Task<string?> RefreshTokenAsync()
        {
            var (initialAccess, _) = await _tokenStorage.GetTokensAsync();

            await _refreshLock.WaitAsync();
            try
            {
                _logger.LogInformation("[Refresh] Iniciando tentativa de renovação de token...");

                var (accessToken, refreshToken) = await _tokenStorage.GetTokensAsync();
                if (string.IsNullOrEmpty(accessToken) || string.IsNullOrEmpty(refreshToken))
                {
                    _logger.LogWarning("[Refresh] AccessToken ou RefreshToken estão vazios no storage.");
                    return null;
                }

                if (accessToken != initialAccess)
                {
                    _logger.LogInformation("[Refresh] Token já foi renovado por outra thread concorrente. Reutilizando.");
                    return accessToken;
                }

                var response = await _httpClient.PostAsJsonAsync("/api/v1/Account/generate-new-jwt-token", new RefreshTokenDTO
                {
                    Token = accessToken,
                    RefreshToken = refreshToken
                });

                if (!response.IsSuccessStatusCode)
                {
                    var errorBody = await response.Content.ReadAsStringAsync();
                    _logger.LogError("[Refresh] O backend recusou o refresh. Status: {StatusCode}. Resposta: {ErrorBody}",
                        response.StatusCode, errorBody);

                    await LogoutAsync();
                    return null;
                }

                var result = await response.Content.ReadFromJsonAsync<AuthenticationResponseDTO>();
                var newJwtToken = result?.Token;
                var newRefreshToken = result?.RefreshToken;

                if (string.IsNullOrEmpty(newJwtToken) || string.IsNullOrEmpty(newRefreshToken))
                {
                    _logger.LogError("[Refresh] O backend retornou sucesso (200), mas o JSON veio com Token ou RefreshToken nulos.");
                    await LogoutAsync();
                    return null;
                }

                await _tokenStorage.SetTokensAsync(newJwtToken, newRefreshToken);

                ((CustomAuthStateProvider)_authStateProvider).MarkUserAsAuthenticated(newJwtToken);

                _logger.LogInformation("[Refresh] Token renovado com sucesso no storage e estado!");
                return newJwtToken;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "[Refresh] Exceção crítica capturada durante o RefreshTokenAsync: {Message}", ex.Message);
                await LogoutAsync();
                return null;
            }
            finally
            {
                _refreshLock.Release();
            }
        }

        public async Task LogoutAsync()
        {
            try
            {
                var (accessToken, refreshToken) = await _tokenStorage.GetTokensAsync();

                if (!string.IsNullOrEmpty(accessToken) && !string.IsNullOrEmpty(refreshToken))
                {
                    var dto = new RefreshTokenDTO
                    {
                        Token = accessToken,
                        RefreshToken = refreshToken
                    };

                    await _httpClient.PostAsJsonAsync("/api/v1/Account/Logout", dto);
                }
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Erro leve ao notificar Logout no backend.");
            }
            finally
            {
                await _tokenStorage.ClearTokensAsync();
                ((CustomAuthStateProvider)_authStateProvider).MarkUserAsLoggedOut();
                _logger.LogInformation("Usuário deslogado com sucesso e tokens limpos.");
            }
        }
    }
}
