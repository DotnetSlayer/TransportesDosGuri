using Microsoft.AspNetCore.Components.Authorization;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text.Json;
using TransportesDosGuri.Core.Common;

namespace TransportesDosGuri.Infrastructure.Auth
{
    public class CustomAuthStateProvider : AuthenticationStateProvider
    {
        private readonly ITokenStorageService _tokenStorage;
        private readonly JwtSecurityTokenHandler _jwtTokenHandler = new();
        private readonly ClaimsPrincipal _anonymous = new(new ClaimsIdentity());

        public CustomAuthStateProvider(ITokenStorageService tokenStorage)
        {
            _tokenStorage = tokenStorage;
        }

        public override async Task<AuthenticationState> GetAuthenticationStateAsync()
        {
            try
            {
                var (accessToken, _) = await _tokenStorage.GetTokensAsync();

                if (string.IsNullOrWhiteSpace(accessToken) || IsTokenExpired(accessToken))
                {
                    return new AuthenticationState(_anonymous);
                }

                var claims = ParseClaimsFromJwt(accessToken);
                var identity = new ClaimsIdentity(claims, "jwt", ClaimTypes.Name, ClaimTypes.Role);
                return new AuthenticationState(new ClaimsPrincipal(identity));
            }
            catch
            {
                return new AuthenticationState(_anonymous);
            }
        }

        public void MarkUserAsAuthenticated(string token)
        {
            var claims = ParseClaimsFromJwt(token);
            var identity = new ClaimsIdentity(claims, "jwt", ClaimTypes.Name, ClaimTypes.Role);
            var user = new ClaimsPrincipal(identity);

            NotifyAuthenticationStateChanged(Task.FromResult(new AuthenticationState(user)));
        }

        public async Task MarkUserAsAuthenticatedAsync(string token, string refreshToken)
        {
            await _tokenStorage.SetTokensAsync(token, refreshToken);
            MarkUserAsAuthenticated(token);
        }

        public void MarkUserAsLoggedOut()
        {
            NotifyAuthenticationStateChanged(Task.FromResult(new AuthenticationState(_anonymous)));
        }

        public async Task MarkUserAsLoggedOutAsync()
        {
            await _tokenStorage.ClearTokensAsync();
            MarkUserAsLoggedOut();
        }

        private bool IsTokenExpired(string token)
        {
            if (!_jwtTokenHandler.CanReadToken(token))
                return true;

            var jwtToken = _jwtTokenHandler.ReadJwtToken(token);
            return jwtToken.ValidTo.ToUniversalTime() <= DateTime.UtcNow.AddSeconds(30);
        }

        public static IEnumerable<Claim> ParseClaimsFromJwt(string jwt)
        {
            var handler = new JwtSecurityTokenHandler();
            if (!handler.CanReadToken(jwt))
                return Enumerable.Empty<Claim>();

            var jwtToken = handler.ReadJwtToken(jwt);
            return jwtToken.Claims;
        }
    }
}
