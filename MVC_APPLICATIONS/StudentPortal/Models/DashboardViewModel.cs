using System.Globalization;
using StudentPortal.Models.Bc;

namespace StudentPortal.Models;

public record UnitRow(string Code, string Title, string AcademicYear, string Status, string BadgeClass);

public class DashboardViewModel
{
    public string StudentNo { get; init; } = string.Empty;
    public string FirstName { get; init; } = string.Empty;
    public string FullName { get; init; } = string.Empty;
    public string Status { get; init; } = string.Empty;
    public string StatusBadgeClass { get; init; } = "text-bg-secondary";
    public string? BannerClass { get; init; }
    public string? BannerIcon { get; init; }
    public string? BannerText { get; init; }
    public bool MustChangePassword { get; init; }
    public bool ShowAll { get; init; }
    public string AcademicYear { get; init; } = "-";
    public int SessionUnits { get; init; }
    public int SessionCompleted { get; init; }
    public int SessionPercent { get; init; }
    public List<UnitRow> Units { get; init; } = new();

    public bool FinanceAvailable { get; init; } = true;
    public bool HasFeeAccount { get; init; }
    public string BalanceText { get; init; } = "-";
    public string BalanceNote { get; init; } = string.Empty;

    public static DashboardViewModel From(StudentDto s, FinanceSummaryDto? finance, bool financeAvailable, bool mustChangePassword, bool showAll)
    {
        var (badge, bannerClass, bannerIcon, bannerText) = DescribeStatus(s.Status);

        var latestYear = s.Enrolments
            .OrderByDescending(e => e.AcademicYear)
            .Select(e => e.AcademicYear)
            .FirstOrDefault();

        var session = s.Enrolments
            .Where(e => e.AcademicYear == latestYear && e.EnrollmentStatus != "Dropped")
            .ToList();
        var completed = session.Count(e => e.EnrollmentStatus == "Completed");
        var percent = session.Count == 0 ? 0 : (int)Math.Round(100.0 * completed / session.Count);

        var shown = showAll ? s.Enrolments : s.Enrolments.Where(e => e.EnrollmentStatus == "Enrolled").ToList();
        var units = shown
            .OrderByDescending(e => e.AcademicYear)
            .ThenBy(e => e.CourseCode)
            .Select(e => new UnitRow(
                e.CourseCode,
                string.IsNullOrWhiteSpace(e.CourseTitle) ? "-" : e.CourseTitle!,
                e.AcademicYear,
                e.EnrollmentStatus,
                UnitBadge(e.EnrollmentStatus)))
            .ToList();

        var hasAccount = finance is not null && !string.IsNullOrWhiteSpace(finance.CustomerNumber);
        var balance = hasAccount ? Money.Describe(finance!) : ("-", string.Empty);

        return new DashboardViewModel
        {
            StudentNo = s.Number,
            FirstName = Proper(s.FirstName.Split(' ', StringSplitOptions.RemoveEmptyEntries).FirstOrDefault() ?? s.FirstName),
            FullName = Proper($"{s.FirstName} {s.LastName}".Trim()),
            Status = s.Status,
            StatusBadgeClass = badge,
            BannerClass = bannerClass,
            BannerIcon = bannerIcon,
            BannerText = bannerText,
            MustChangePassword = mustChangePassword,
            ShowAll = showAll,
            AcademicYear = string.IsNullOrWhiteSpace(latestYear) ? "-" : latestYear,
            SessionUnits = session.Count,
            SessionCompleted = completed,
            SessionPercent = percent,
            Units = units,
            FinanceAvailable = financeAvailable,
            HasFeeAccount = hasAccount,
            BalanceText = balance.Item1,
            BalanceNote = balance.Item2
        };
    }

    private static string Proper(string value) =>
        CultureInfo.CurrentCulture.TextInfo.ToTitleCase(value.ToLowerInvariant());

    private static (string Badge, string? BannerClass, string? BannerIcon, string? BannerText) DescribeStatus(string status) =>
        status switch
        {
            "Active" => ("text-bg-success", null, null, null),
            "Applicant" => ("text-bg-info", "alert-info", "fa-hourglass-half",
                "Your application is being processed. Your units will appear here once you are admitted."),
            "Suspended" => ("text-bg-danger", "alert-danger", "fa-triangle-exclamation",
                "Your account is suspended. Please contact the registrar's office."),
            "Graduated" => ("text-bg-primary", "alert-success", "fa-graduation-cap",
                "Congratulations on your graduation. Your records remain available here."),
            "Deferred" => ("text-bg-warning", "alert-warning", "fa-pause",
                "Your studies are deferred. Contact the registrar's office when you are ready to resume."),
            "Withdrawn" => ("text-bg-secondary", "alert-secondary", "fa-door-open",
                "You have withdrawn from the programme. Contact the registrar's office if this is a mistake."),
            _ => ("text-bg-secondary", null, null, null)
        };

    private static string UnitBadge(string status) => status switch
    {
        "Enrolled" => "text-bg-success",
        "Completed" => "text-bg-primary",
        _ => "text-bg-secondary"
    };
}