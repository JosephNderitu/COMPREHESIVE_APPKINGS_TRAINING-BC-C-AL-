namespace StudentPortal.Models;

public class LoginResult
{
    public string Status { get; set; } = "invalid";
    public string? StudentNo { get; set; }
    public bool MustChange { get; set; }
    public int Minutes { get; set; }
}