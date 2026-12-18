namespace SupplyDepartment.App.Models;

/// <summary>
/// Складская операция движения ТМЦ (stock_movements).
/// </summary>
public sealed class StockMovement
{
    public int IdMovement { get; set; }
    public string DocNumber { get; set; } = string.Empty;
    public string MovementType { get; set; } = "Приход";
    public DateTime MovementDate { get; set; } = DateTime.Now;
    public int IdMaterial { get; set; }
    public decimal Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public int? IdOrder { get; set; }
    public int? IdDepartment { get; set; }
    public int? IdRequest { get; set; }
    public int IdUser { get; set; }
    public string? Notes { get; set; }
}
