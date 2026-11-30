namespace StudentPortal.Models.Bc;
//DTO > Data Transfer Object

public class EnrolmentDto{
    public Guid Id {get; set;}
    public string StundentNumber { get; set; } = string.Empty;
    public string CourseCode { get; set; } = string.Empty;
    public string? CourseTitle { get; set; }
    public string AcademicYear { get; set; } = string.Empty;
    public string EnrollmentStatus { get; set; } = string.Empty;
    public DateOnly? EnrollmentDate { get; set;}
}