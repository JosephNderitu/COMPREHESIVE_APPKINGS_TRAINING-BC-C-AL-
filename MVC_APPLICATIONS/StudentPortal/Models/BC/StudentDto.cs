namespace StudentPortal.Models.Bc;

public class StudentDto
{
    public Guid Id {get; set;}
    public string Number { get; set; } = string.Empty;
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string? Email {get; set; }
    public string? PhoneNumber { get; set; }
    public DateOnly? DateOfBirth { get; set; }
    public string? Gender { get; set; }
    public string Status { get; set; } = string.Empty;
    public DateOnly? EnrollmentDate { get; set; }
    public List<EnrolmentDto> Enrolments {get; set; } = new();


}