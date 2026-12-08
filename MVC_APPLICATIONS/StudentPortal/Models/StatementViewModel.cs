using System.Globalization;
using StudentPortal.Models.Bc;

namespace StudentPortal.Models;

public record StatementRow(string Date, string Document, string Description, string Charge, string Payment,
    string Outstanding, string Due, string Status, string StatusClass);

public class StatementViewModel
{
    public string StudentNo { get; init; } = string.Empty;
    public bool HasFeeAccount { get; init; }
    public string BalanceText { get; init; } = "-";
    public string BalanceNote { get; init; } = string.Empty;
    public string InvoicedText { get; init; } = "-";
    public string PaidText { get; init; } = "-";
    public List<StatementRow> Rows { get; init; } = new();

    public static StatementViewModel From(string studentNo, FinanceSummaryDto? f)
    {
        if (f is null || string.IsNullOrWhiteSpace(f.CustomerNumber))
            return new StatementViewModel { StudentNo = studentNo };

        var today = DateOnly.FromDateTime(DateTime.Today);
        var (balanceText, balanceNote) = Money.Describe(f);

        var rows = f.LedgerEntries
            .OrderBy(e => e.PostingDate)
            .ThenBy(e => e.EntryNumber)
            .Select(e =>
            {
                var (status, css) = EntryStatus(e, today);
                return new StatementRow(
                    FormatDate(e.PostingDate),
                    $"{Clean(e.DocumentType)} {e.DocumentNumber}".Trim(),
                    string.IsNullOrWhiteSpace(e.Description) ? "-" : e.Description!,
                    e.OriginalAmount > 0 ? Money.Kes(e.OriginalAmount) : string.Empty,
                    e.OriginalAmount < 0 ? Money.Kes(-e.OriginalAmount) : string.Empty,
                    e.RemainingAmount == 0 ? "-" : Money.Kes(e.RemainingAmount),
                    FormatDate(e.DueDate),
                    status,
                    css);
            })
            .ToList();

        return new StatementViewModel
        {
            StudentNo = studentNo,
            HasFeeAccount = true,
            BalanceText = balanceText,
            BalanceNote = balanceNote,
            InvoicedText = Money.Kes(f.TotalInvoiced),
            PaidText = Money.Kes(f.TotalPaid),
            Rows = rows
        };
    }

    private static (string Text, string Css) EntryStatus(LedgerEntryDto e, DateOnly today)
    {
        if (!e.Open || e.RemainingAmount == 0)
            return ("Settled", "text-bg-success");
        if (e.RemainingAmount < 0)
            return ("Credit available", "text-bg-info");
        if (e.DueDate is { } due && due != DateOnly.MinValue && due < today)
            return ("Overdue", "text-bg-danger");
        return ("Open", "text-bg-warning");
    }

    // BC encodes spaces in enum values, for example Credit_x0020_Memo.
    private static string Clean(string value) => value.Replace("_x0020_", " ");

    private static string FormatDate(DateOnly? date) =>
        date is null || date.Value == DateOnly.MinValue
            ? "-"
            : date.Value.ToString("dd MMM yyyy", CultureInfo.InvariantCulture);
}