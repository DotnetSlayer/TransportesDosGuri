using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Caching.Memory;
using System.Security.Claims;
using TransportesDosGuri.Core.Common;

namespace TransportesDosGuri.Infrastructure.Auth
{
    public class TokenStorageService : ITokenStorageService
    {
        private readonly IHttpContextAccessor _httpContextAccessor;
        private readonly IMemoryCache _memoryCache;

        public TokenStorageService(IHttpContextAccessor httpContextAccessor, IMemoryCache memoryCache)
        {
            _httpContextAccessor = httpContextAccessor;
            _memoryCache = memoryCache;
        }

        private string? GetUserCacheKey()
        {
            var user = _httpContextAccessor.HttpContext?.User;
            if (user?.Identity?.IsAuthenticated != true)
                return null;

            return user.FindFirst(ClaimTypes.Email)?.Value ?? user.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        }

        public ValueTask SetTokensAsync(string accessToken, string refreshToken)
        {
            var cacheKey = GetUserCacheKey();
            if (cacheKey != null)
            {
                var cacheEntryOptions = new MemoryCacheEntryOptions()
                    .SetSlidingExpiration(TimeSpan.FromMinutes(20))
                    .SetAbsoluteExpiration(TimeSpan.FromHours(8));

                _memoryCache.Set(cacheKey, (accessToken, refreshToken), cacheEntryOptions);
            }
            return ValueTask.CompletedTask;
        }

        public async ValueTask<(string? AccessToken, string? RefreshToken)> GetTokensAsync()
        {
            var context = _httpContextAccessor.HttpContext;
            if (context == null)
                return (null, null);

            bool cookieExists = context.Request.Cookies.ContainsKey("TransportesDosGuri.Auth");

            if (!cookieExists || context.User?.Identity?.IsAuthenticated != true)
            {
                var cacheKeyEmail = GetUserCacheKey();
                if (cacheKeyEmail != null)
                {
                    _memoryCache.Remove(cacheKeyEmail);
                }

                if (!cookieExists && context.User?.Identity?.IsAuthenticated == true)
                {
                    await context.SignOutAsync();
                }

                return (null, null);
            }

            var cacheKeyStored = GetUserCacheKey();
            if (cacheKeyStored != null && _memoryCache.TryGetValue(cacheKeyStored, out (string AccessToken, string RefreshToken) cachedTokens))
            {
                return cachedTokens;
            }

            var token = await context.GetTokenAsync("access_token");
            var refresh = await context.GetTokenAsync("refresh_token");

            if (!string.IsNullOrEmpty(token) && cacheKeyStored != null)
            {
                _memoryCache.Set(cacheKeyStored, (token, refresh));
            }

            return (token, refresh);
        }

        public ValueTask ClearTokensAsync()
        {
            var cacheKey = GetUserCacheKey();
            if (cacheKey != null)
            {
                _memoryCache.Remove(cacheKey);
            }
            return ValueTask.CompletedTask;
        }
    }
}