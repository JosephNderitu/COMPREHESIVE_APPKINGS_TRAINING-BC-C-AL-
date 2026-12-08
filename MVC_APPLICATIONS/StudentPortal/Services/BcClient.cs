using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Options;
using StudentPortal.Models;
using StudentPortal.Models.Bc;

namespace StudentPortal.Services;

public class BcClient : IBcClient
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    private readonly HttpClient _http;
    private readonly BusinessCentralOptions _options;
    private readonly ILogger<BcClient> _logger;

    public BcClient(HttpClient http, IOptions<BusinessCentralOptions> options, ILogger<BcClient> logger)
    {
        _http = http;
        _options = options.Value;
        _logger = logger;
    }

    public async Task<LoginResult> ValidateLoginAsync(string username, string password, CancellationToken ct = default)
    {
        var url = $"ODataV4/{_options.AuthService}_ValidateLogin?company={Uri.EscapeDataString(_options.CompanyName)}";

        string body;
        try
        {
            using var response = await _http.PostAsJsonAsync(url, new { username, password }, ct);
            body = await response.Content.ReadAsStringAsync(ct);

            if (!response.IsSuccessStatusCode)
            {
                _logger.LogError("BC login call failed with HTTP {Status}. Response: {Body}",
                    (int)response.StatusCode, Truncate(body));
                throw new BcUnavailableException($"Business Central returned HTTP {(int)response.StatusCode}.");
            }
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "Could not reach Business Central at {BaseUrl}.", _options.BaseUrl);
            throw new BcUnavailableException("Business Central could not be reached.", ex);
        }
        catch (TaskCanceledException ex) when (!ct.IsCancellationRequested)
        {
            _logger.LogError(ex, "The call to Business Central timed out.");
            throw new BcUnavailableException("The call to Business Central timed out.", ex);
        }

        string? value;
        try
        {
            using var doc = JsonDocument.Parse(body);
            value = doc.RootElement.TryGetProperty("value", out var v) ? v.GetString() : null;
        }
        catch (JsonException ex)
        {
            _logger.LogError(ex, "BC returned a reply that is not valid JSON: {Body}", Truncate(body));
            throw new BcUnavailableException("Business Central returned an unreadable reply.", ex);
        }

        if (string.IsNullOrWhiteSpace(value))
        {
            _logger.LogInformation("BC returned an empty login result for username {Username}.", username);
            return new LoginResult { Status = "invalid" };
        }

        LoginResult? result;
        try
        {
            result = JsonSerializer.Deserialize<LoginResult>(value, JsonOptions);
        }
        catch (JsonException ex)
        {
            _logger.LogError(ex, "BC returned a login value that could not be read: {Value}", Truncate(value));
            throw new BcUnavailableException("Business Central returned an unreadable login result.", ex);
        }

        if (result is null)
            throw new BcUnavailableException("Business Central returned an empty login result.");

        _logger.LogInformation("BC login result for {Username}: {Status}.", username, result.Status);
        return result;
    }
    public async Task<StudentDto?> GetStudentAsync(string studentNo, CancellationToken ct = default)
    {
        // Escape the quote in OData text, then escape the whole filter for the URL.
        var safeNo = studentNo.Replace("'", "''");
        var filter = Uri.EscapeDataString($"number eq '{safeNo}'");
        var url = $"{_options.ApiRoute}/companies({_options.CompanyId})/{_options.StudentEntitySet}?$filter={filter}&$expand=enrolments";

        var list = await GetJsonAsync<ODataList<StudentDto>>(url, ct);
        return list?.Value.FirstOrDefault();
    }

    private async Task<T?> GetJsonAsync<T>(string url, CancellationToken ct)
    {
        try
        {
            using var response = await _http.GetAsync(url, ct);
            var body = await response.Content.ReadAsStringAsync(ct);

            if (!response.IsSuccessStatusCode)
            {
                _logger.LogError("BC GET failed with HTTP {Status} for {Url}. Response: {Body}",
                    (int)response.StatusCode, url, Truncate(body));
                throw new BcUnavailableException($"Business Central returned HTTP {(int)response.StatusCode}.");
            }

            return JsonSerializer.Deserialize<T>(body, JsonOptions);
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "Could not reach Business Central at {BaseUrl}.", _options.BaseUrl);
            throw new BcUnavailableException("Business Central could not be reached.", ex);
        }
        catch (TaskCanceledException ex) when (!ct.IsCancellationRequested)
        {
            _logger.LogError(ex, "The call to Business Central timed out.");
            throw new BcUnavailableException("The call to Business Central timed out.", ex);
        }
        catch (JsonException ex)
        {
            _logger.LogError(ex, "BC returned a reply that could not be read.");
            throw new BcUnavailableException("Business Central returned an unreadable reply.", ex);
        }
    }

    private static string Truncate(string text) => text.Length > 300 ? text[..300] : text;

    private async Task<string?> PostActionAsync(string action, object payload, CancellationToken ct)
    {
        var url = $"ODataV4/{_options.AuthService}_{action}?company={Uri.EscapeDataString(_options.CompanyName)}";

        string body;
        try
        {
            using var response = await _http.PostAsJsonAsync(url, payload, ct);
            body = await response.Content.ReadAsStringAsync(ct);

            if (!response.IsSuccessStatusCode)
            {
                _logger.LogError("BC action {Action} failed with HTTP {Status}. Response: {Body}",
                    action, (int)response.StatusCode, Truncate(body));
                throw new BcUnavailableException($"Business Central returned HTTP {(int)response.StatusCode}.");
            }
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "Could not reach Business Central at {BaseUrl}.", _options.BaseUrl);
            throw new BcUnavailableException("Business Central could not be reached.", ex);
        }
        catch (TaskCanceledException ex) when (!ct.IsCancellationRequested)
        {
            _logger.LogError(ex, "The call to Business Central timed out.");
            throw new BcUnavailableException("The call to Business Central timed out.", ex);
        }

        try
        {
            using var doc = JsonDocument.Parse(body);
            return doc.RootElement.TryGetProperty("value", out var v) ? v.GetString() : null;
        }
        catch (JsonException ex)
        {
            _logger.LogError(ex, "BC returned a reply that is not valid JSON: {Body}", Truncate(body));
            throw new BcUnavailableException("Business Central returned an unreadable reply.", ex);
        }
    }

    public async Task<ChangePasswordResult> ChangePasswordAsync(string username, string currentPassword, string newPassword, CancellationToken ct = default)
    {
        var value = await PostActionAsync("ChangePassword",
            new { username, oldPassword = currentPassword, newPassword }, ct);

        if (string.IsNullOrWhiteSpace(value))
            throw new BcUnavailableException("Business Central returned an empty reply.");

        try
        {
            var result = JsonSerializer.Deserialize<ChangePasswordResult>(value, JsonOptions)
                        ?? throw new BcUnavailableException("Business Central returned an unreadable reply.");
            _logger.LogInformation("BC password change for {Username}: ok={Ok}.", username, result.Ok);
            return result;
        }
        catch (JsonException ex)
        {
            _logger.LogError(ex, "BC returned a password change result that could not be read: {Value}", Truncate(value));
            throw new BcUnavailableException("Business Central returned an unreadable reply.", ex);
        }
    }
    public async Task<FinanceSummaryDto?> GetFinanceAsync(string studentNo, CancellationToken ct = default)
    {
        var safeNo = studentNo.Replace("'", "''");
        var filter = Uri.EscapeDataString($"number eq '{safeNo}'");
        var url = $"{_options.ApiRoute}/companies({_options.CompanyId})/{_options.FinanceEntitySet}?$filter={filter}&$expand=ledgerEntries";

        var list = await GetJsonAsync<ODataList<FinanceSummaryDto>>(url, ct);
        return list?.Value.FirstOrDefault();
    }
}