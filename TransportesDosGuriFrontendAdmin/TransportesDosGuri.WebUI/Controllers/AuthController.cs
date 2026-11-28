using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using TransportesDosGuri.Core.DTOs;
using TransportesDosGuri.Core.Interfaces;

namespace TransportesDosGuri.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;

    public AuthController(IAuthService authService)
    {
        _authService = authService;
    }

    [HttpPost("login")]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Login([FromForm] LoginDTO loginDto)
    {
        if (!ModelState.IsValid)
        {
            return Redirect("/login?error=InvalidInput");
        }

        var success = await _authService.LoginAsync(loginDto);

        if (!success)
        {
            return Redirect("/login?error=UnauthorizedOrInvalid");
        }

        return Redirect("/adminHome");
    }

    [HttpPost("logout")]
    [ValidateAntiForgeryToken]
    [ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
    public async Task<IActionResult> Logout()
    {
        try
        {
            await _authService.LogoutAsync();
        }
        catch
        {
        }

        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);

        return Redirect("/login");
    }
}