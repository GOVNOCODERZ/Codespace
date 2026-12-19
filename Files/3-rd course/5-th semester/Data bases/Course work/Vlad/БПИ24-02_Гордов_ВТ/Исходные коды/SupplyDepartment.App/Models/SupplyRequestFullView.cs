namespace SupplyDepartment.App.Models;

/// <summary>
/// Сводное представление заявок подразделений (v_supply_requests_full).
/// </summary>
public sealed class SupplyRequestFullView
{
    public int IdRequest { get; set; }
    public string RequestNumber { get; set; } = string.Empty;
    public int IdDepartment { get; set; }
    public string DeptName { get; set; } = string.Empty;
    public int IdUser { get; set; }
    public string AuthorName { get; set; } = string.Empty;
    public DateTime RequestDate { get; set; }
    public DateTime NeededDate { get; set; }
    public string Status { get; set; } = string.Empty;
    public int ItemsCount { get; set; }
    public decimal TotalQtyRequested { get; set; }
    public decimal TotalQtyIssued { get; set; }
    public decimal FulfillmentPercent { get; set; }
    public string? Comment { get; set; }
}
