using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using StudentPortal.Models;
using StudentPortal.Models.Bc;
using StudentPortal.Services;

namespace StudentPortal.Controllers;

[Authorize]
public class PortalController : Controller
{
    private readonly IBcClient _bc;
    private readonly ILogger<PortalController> _logger;

    public PortalController(IBcClient bc, ILogger<PortalController> logger)
    {
        _bc = bc;
        _logger = logger;
    }

    // Note: this action takes NO student parameter. The student is whoever the cookie says.
    public async Task<IActionResult> Dashboard(bool all = false, CancellationToken ct = default)
    {
        var studentNo = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(studentNo))
            return RedirectToAction("Login", "Account");

        StudentDto? student;
        try
        {
            student = await _bc.GetStudentAsync(studentNo, ct);
        }
        catch (BcUnavailableException)
        {
            Response.StatusCode = StatusCodes.Status503ServiceUnavailable;
            return MessagePage("Service unavailable", "fa-plug-circle-xmark",
                "The portal cannot reach the university system right now. Please try again in a few minutes.");
        }

        if (student is null)
        {
            _logger.LogWarning("Login exists for {StudentNo} but no student record was found in BC.", studentNo);
            await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
            return MessagePage("Record not found", "fa-circle-question",
                "We could not find your student record. Please contact the registrar's office.");
        }

        // Finance may fail without breaking the dashboard.
        FinanceSummaryDto? finance = null;
        var financeAvailable = true;
        try
        {
            finance = await _bc.GetFinanceAsync(studentNo, ct);
        }
        catch (BcUnavailableException)
        {
            financeAvailable = false;
        }

        var mustChange = User.FindFirstValue("must_change_password") == "true";
        return View(DashboardViewModel.From(student, finance, financeAvailable, mustChange, all));
    }

    private ViewResult MessagePage(string heading, string icon, string text)
    {
        ViewData["Heading"] = heading;
        ViewData["Icon"] = icon;
        ViewData["Text"] = text;
        return View("Message");
    }
}