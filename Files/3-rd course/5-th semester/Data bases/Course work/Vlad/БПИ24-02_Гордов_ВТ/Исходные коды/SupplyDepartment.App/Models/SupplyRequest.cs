namespace SupplyDepartment.App.Models;

/// <summary>
/// Внутренняя заявка подразделения на снабжение (supply_requests).
/// </summary>
public sealed class SupplyRequest
{
    public int IdRequest { get; set; }
    public string RequestNumber { get; set; } = string.Empty;
    public int IdDepartment { get; set; }
    public int IdUser { get; set; }
    public DateTime RequestDate { get; set; } = DateTime.Today;
    public DateTime NeededDate { get; set; } = DateTime.Today.AddDays(7);
    public string Status { get; set; } = "Новая";
    public string? Comment { get; set; }
}
