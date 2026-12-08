namespace StudentPortal.Models.Bc;
using System.Text.Json.Serialization;

public class FinanceSummaryDto
{
    public string Number { get; set; } = string.Empty;
    [JsonPropertyName("customerNo")]
    public string? CustomerNumber { get; set; }
    public decimal Balance { get; set; }
    public decimal TotalInvoiced { get; set; }
    public decimal TotalPaid { get; set; }
    public List<LedgerEntryDto> LedgerEntries { get; set; } = new();
}