using StudentPortal.Models;
using StudentPortal.Models.Bc;

namespace StudentPortal.Services;

public interface IBcClient
{
    /// <summary>Returns the login outcome: ok, invalid or locked.</summary>
    /// <exception cref="BcUnavailableException">BC could not be reached or answered with an error.</exception>
    Task<LoginResult> ValidateLoginAsync(string username, string password, CancellationToken ct = default);
    Task<StudentDto?> GetStudentAsync(string studentNo, CancellationToken ct = default);
    /// <summary>Changes the password. Returns BC's verdict, including its reason when refused.</summary>
    /// <exception cref="BcUnavailableException">BC could not be reached or answered with an error.</exception>
    Task<ChangePasswordResult> ChangePasswordAsync(string username, string currentPassword, string newPassword, CancellationToken ct = default);

    /// <summary>Returns the student's finance summary with its ledger entries, or null if there is no such student.</summary>
    /// <exception cref="BcUnavailableException">BC could not be reached or answered with an error.</exception>
    Task<FinanceSummaryDto?> GetFinanceAsync(string studentNo, CancellationToken ct = default);
}