using StudentPortal.Models.Bc;
namespace StudentPortal.Models;

public record UnitRow(string Code, string Title, string AcademicYear, string Status, string BadgeClass);

public class DashboardViewModel
{
    public string StudentNo { get; init; } = string.Empty;
    public string FullName { get; init; } = string.Empty;
    public string Status { get; init; } = string.Empty;
    public string StatusBadgeClass { get; init; } = "text-bg-secondary";
    public string? BannerClass { get; init; }
    public string? BannerIcon { get; init; }
    public string? BannerText { get; init; }
    public string Email { get; init; } = "-";
    public string Phone { get; init; } = "-";
    public string Gender { get; init; } = "-";
    public string DateOfBirth { get; init; } = "-";
    public string EnrolledSince { get; init; } = "-";
    public bool MustChangePassword { get; init; }
    public int CurrentUnitCount { get; init; }
    public List<UnitRow> Units { get; init; } = new();

    public static DashboardViewModel From(StudentDto s, bool mustChangePassword)
    {
        var (badge, bannerClass, bannerIcon, bannerText) = DescribeStatus(s.Status);

        var units = s.Enrolments
            .OrderByDescending(e => e.AcademicYear)
            .ThenBy(e => e.CourseCode)
            .Select(e => new UnitRow(
                e.CourseCode,
                string.IsNullOrWhiteSpace(e.CourseTitle) ? "-" : e.CourseTitle!,
                e.AcademicYear,
                e.EnrollmentStatus,
                UnitBadge(e.EnrollmentStatus)))
            .ToList();

        return new DashboardViewModel
        {
            StudentNo = s.Number,
            FullName = $"{s.FirstName} {s.LastName}".Trim(),
            Status = s.Status,
            StatusBadgeClass = badge,
            BannerClass = bannerClass,
            BannerIcon = bannerIcon,
            BannerText = bannerText,
            Email = Clean(s.Email),
            Phone = Clean(s.PhoneNumber),
            Gender = CleanGender(s.Gender),
            DateOfBirth = FormatDate(s.DateOfBirth),
            EnrolledSince = FormatDate(s.EnrollmentDate),
            MustChangePassword = mustChangePassword,
            CurrentUnitCount = s.Enrolments.Count(e => e.EnrollmentStatus == "Enrolled"),
            Units = units
        };
    }
    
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
        "Dropped" => "text-bg-secondary",
        _ => "text-bg-secondary"
    };

    private static string Clean(string? value) =>
        string.IsNullOrWhiteSpace(value) ? "-" : value.Trim();

    // BC writes a blank enum value as an encoded space, so treat that as empty.
    private static string CleanGender(string? value) =>
        string.IsNullOrWhiteSpace(value) || value.StartsWith("_x0020_") ? "-" : value.Trim();

    // BC sends blank dates as 0001-01-01.
    private static string FormatDate(DateOnly? date) =>
        date is null || date.Value == DateOnly.MinValue ? "-" : date.Value.ToString("dd MMM yyyy");
}