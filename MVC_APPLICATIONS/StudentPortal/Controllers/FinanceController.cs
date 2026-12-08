using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using StudentPortal.Models;
using StudentPortal.Models.Bc;
using StudentPortal.Services;

namespace StudentPortal.Controllers;

[Authorize]
public class FinanceController : Controller
{
    private readonly IBcClient _bc;

    public FinanceController(IBcClient bc)
    {
        _bc = bc;
    }

    // No student parameter: the student is whoever the signed cookie says.
    public async Task<IActionResult> Statement(CancellationToken ct)
    {
        var studentNo = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(studentNo))
            return RedirectToAction("Login", "Account");

        FinanceSummaryDto? finance;
        try
        {
            finance = await _bc.GetFinanceAsync(studentNo, ct);
        }
        catch (BcUnavailableException)
        {
            Response.StatusCode = StatusCodes.Status503ServiceUnavailable;
            ViewData["Heading"] = "Statement unavailable";
            ViewData["Icon"] = "fa-plug-circle-xmark";
            ViewData["Text"] = "Your fee statement cannot be loaded right now. Please try again in a few minutes.";
            return View("~/Views/Portal/Message.cshtml");
        }

        return View(StatementViewModel.From(studentNo, finance));
    }
}