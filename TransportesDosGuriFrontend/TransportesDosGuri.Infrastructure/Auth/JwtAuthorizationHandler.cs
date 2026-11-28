using Microsoft.Extensions.DependencyInjection;
using System.Net;
using System.Net.Http.Headers;
using TransportesDosGuri.Core.Common;
using TransportesDosGuri.Core.Interfaces;

namespace TransportesDosGuri.Infrastructure.Auth
{
    public class JwtAuthorizationHandler : DelegatingHandler
    {
        private readonly ITokenStorageService _tokenStorage;
        private readonly IServiceProvider _serviceProvider;
        private readonly SemaphoreSlim _semaphore = new(1, 1);

        public JwtAuthorizationHandler(ITokenStorageService tokenStorage, IServiceProvider serviceProvider)
        {
            _tokenStorage = tokenStorage;
            _serviceProvider = serviceProvider;
        }

        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            var path = request.RequestUri?.AbsolutePath ?? string.Empty;

            if (IsPublicAuthEndpoint(path))
            {
                return await base.SendAsync(request, cancellationToken);
            }

            var (accessToken, _) = await _tokenStorage.GetTokensAsync();

            if (!string.IsNullOrEmpty(accessToken))
            {
                request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
            }

            var response = await base.SendAsync(request, cancellationToken);

            if (response.StatusCode == HttpStatusCode.Unauthorized)
            {
                await _semaphore.WaitAsync(cancellationToken);
                try
                {
                    var (latestToken, _) = await _tokenStorage.GetTokensAsync();

                    if (!string.IsNullOrEmpty(latestToken) && latestToken != accessToken)
                    {
                        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", latestToken);
                        return await base.SendAsync(request, cancellationToken);
                    }

                    using var scope = _serviceProvider.CreateScope();
                    var authService = scope.ServiceProvider.GetRequiredService<IAuthService>();
                    var newToken = await authService.RefreshTokenAsync();

                    if (!string.IsNullOrEmpty(newToken))
                    {
                        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", newToken);

                        response = await base.SendAsync(request, cancellationToken);
                    }
                }
                finally
                {
                    _semaphore.Release();
                }
            }

            return response;
        }

        private static bool IsPublicAuthEndpoint(string path)
        {
            return path.Contains("/Account/Login", StringComparison.OrdinalIgnoreCase) ||
                   path.Contains("/Account/Register", StringComparison.OrdinalIgnoreCase) ||
                   path.Contains("/Account/generate-new-jwt-token", StringComparison.OrdinalIgnoreCase) ||
                   path.Contains("/Account/refresh-token", StringComparison.OrdinalIgnoreCase);
        }
    }
}