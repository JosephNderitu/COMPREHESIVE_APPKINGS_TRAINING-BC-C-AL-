using System.Globalization;
using StudentPortal.Models.Bc;

namespace StudentPortal.Models;

public static class Money
{
    public static string Kes(decimal value) =>
        "KES " + value.ToString("N2", CultureInfo.InvariantCulture);

    public static (string Text, string Note) Describe(FinanceSummaryDto f)
    {
        if (f.Balance > 0)
            return (Kes(f.Balance), "Amount due");
        if (f.Balance < 0)
            return (Kes(-f.Balance), "Credit on your account");
        if (f.TotalInvoiced > 0)
            return (Kes(0), "Fully paid");
        return (Kes(0), "No fees charged yet");
    }
}