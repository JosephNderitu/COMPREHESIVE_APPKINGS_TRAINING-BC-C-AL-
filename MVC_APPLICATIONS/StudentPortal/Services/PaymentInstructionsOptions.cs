namespace StudentPortal.Services;

public class PaymentInstructionsOptions
{
    public string? Bank { get; set; }
    public string? AccountName { get; set; }
    public string? AccountNumber { get; set; }
    public string? Paybill { get; set; }
    public string? Note { get; set; }
}