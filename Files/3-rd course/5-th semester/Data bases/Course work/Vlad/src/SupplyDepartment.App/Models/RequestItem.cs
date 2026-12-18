namespace SupplyDepartment.App.Models;

/// <summary>
/// Позиция заявки подразделения (request_items + данные материала).
/// </summary>
public sealed class RequestItem
{
    public int IdRequestItem { get; set; }
    public int IdRequest { get; set; }
    public int IdMaterial { get; set; }
    public string MaterialSku { get; set; } = string.Empty;
    public string MaterialName { get; set; } = string.Empty;
    public string Unit { get; set; } = string.Empty;
    public decimal CurrentStock { get; set; }
    public decimal QtyRequested { get; set; }
    public decimal QtyIssued { get; set; }

    public decimal QtyRemaining => Math.Max(0m, QtyRequested - QtyIssued);
}
