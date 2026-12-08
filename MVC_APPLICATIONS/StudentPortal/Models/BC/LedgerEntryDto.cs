namespace StudentPortal.Models.Bc;
using System.Text.Json.Serialization;

public class LedgerEntryDto
{
    public int EntryNumber { get; set; }
    public DateOnly? PostingDate { get; set; }
    public string DocumentType { get; set; } = string.Empty;
    [JsonPropertyName("documentNo")]
    public string DocumentNumber { get; set; } = string.Empty;
    public string? Description { get; set; }
    public DateOnly? DueDate { get; set; }
    public decimal OriginalAmount { get; set; }
    public decimal RemainingAmount { get; set; }
    public bool Open { get; set; }
}