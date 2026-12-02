using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using StudentPortal.Models;
using StudentPortal.Services;

namespace StudentPortal.Controllers;

public class AccountController : Controller
{
    private readonly IBcClient _bc;

    public AccountController(IBcClient bc)
    {
        _bc = bc;
    }

    [HttpGet, AllowAnonymous]
    public IActionResult Login(string? returnUrl = null)
    {
        ViewData["ReturnUrl"] = returnUrl;
        return View(new LoginViewModel());
    }

    [HttpPost, AllowAnonymous, ValidateAntiForgeryToken]
    public async Task<IActionResult> Login(LoginViewModel model, string? returnUrl = null)
    {
        ViewData["ReturnUrl"] = returnUrl;

        if (!ModelState.IsValid)
            return View(model);

        LoginResult result;
        try
        {
            result = await _bc.ValidateLoginAsync(model.Username.Trim(), model.Password);
        }
        catch (BcUnavailableException)
        {
            ModelState.AddModelError(string.Empty,
                "The portal cannot reach the university system right now. Please try again later.");
            return View(model);
        }

        if (result.Status == "locked")
        {
            ViewData["LockedMinutes"] = Math.Max(result.Minutes, 1);
            return View(model);
        }

        if (result.Status != "ok" || string.IsNullOrWhiteSpace(result.StudentNo))
        {
            ModelState.AddModelError(string.Empty, "Invalid username or password.");
            return View(model);
        }

        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, result.StudentNo),
            new(ClaimTypes.Name, model.Username.Trim().ToUpperInvariant()),
            new("must_change_password", result.MustChange ? "true" : "false")
        };
        var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);

        await HttpContext.SignInAsync(
            CookieAuthenticationDefaults.AuthenticationScheme,
            new ClaimsPrincipal(identity),
            new AuthenticationProperties { IsPersistent = false });

        if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
            return LocalRedirect(returnUrl);

        return RedirectToAction("Dashboard", "Portal");
    }

    [HttpGet, Authorize]
    public IActionResult ChangePassword()
    {
        ViewData["Forced"] = IsPasswordChangeForced();
        return View(new ChangePasswordViewModel());
    }

    [HttpPost, Authorize, ValidateAntiForgeryToken]
    public async Task<IActionResult> ChangePassword(ChangePasswordViewModel model, CancellationToken ct)
    {
        ViewData["Forced"] = IsPasswordChangeForced();

        if (!ModelState.IsValid)
            return View(model);

        var username = User.FindFirstValue(ClaimTypes.Name);
        var studentNo = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(studentNo))
            return RedirectToAction(nameof(Login));

        ChangePasswordResult result;
        try
        {
            result = await _bc.ChangePasswordAsync(username, model.CurrentPassword, model.NewPassword, ct);
        }
        catch (BcUnavailableException)
        {
            ModelState.AddModelError(string.Empty,
                "The portal cannot reach the university system right now. Please try again later.");
            return View(model);
        }

        if (!result.Ok)
        {
            ModelState.AddModelError(string.Empty,
                string.IsNullOrWhiteSpace(result.Error) ? "The password could not be changed." : result.Error);
            return View(model);
        }

        // The cookie is a snapshot, so issue a new one without the "must change" claim.
        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, studentNo),
            new(ClaimTypes.Name, username),
            new("must_change_password", "false")
        };
        var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
        await HttpContext.SignInAsync(
            CookieAuthenticationDefaults.AuthenticationScheme,
            new ClaimsPrincipal(identity),
            new AuthenticationProperties { IsPersistent = false });

        TempData["PasswordChanged"] = "Your password has been changed.";
        return RedirectToAction("Dashboard", "Portal");
    }

    [HttpPost, Authorize, ValidateAntiForgeryToken]
    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return RedirectToAction("Index", "Home");
    }

    private bool IsPasswordChangeForced() =>
        User.FindFirstValue("must_change_password") == "true";
}