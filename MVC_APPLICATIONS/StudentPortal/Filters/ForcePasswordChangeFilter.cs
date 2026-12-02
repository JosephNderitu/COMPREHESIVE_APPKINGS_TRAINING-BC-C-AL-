using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace StudentPortal.Filters;

public class ForcePasswordChangeFilter : IActionFilter
{
    public void OnActionExecuting(ActionExecutingContext context)
    {
        var user = context.HttpContext.User;
        if (user.Identity?.IsAuthenticated != true)
            return;
        if (user.FindFirst("must_change_password")?.Value != "true")
            return;

        var controller = context.RouteData.Values["controller"]?.ToString();
        var action = context.RouteData.Values["action"]?.ToString();

        var allowed =
            (Is(controller, "Account") && (Is(action, "ChangePassword") || Is(action, "Logout")))
            || (Is(controller, "Home") && Is(action, "Error"));

        if (!allowed)
            context.Result = new RedirectToActionResult("ChangePassword", "Account", null);
    }

    public void OnActionExecuted(ActionExecutedContext context)
    {
    }

    private static bool Is(string? value, string expected) =>
        string.Equals(value, expected, StringComparison.OrdinalIgnoreCase);
}