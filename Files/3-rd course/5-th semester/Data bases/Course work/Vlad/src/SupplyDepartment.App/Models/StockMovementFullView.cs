namespace SupplyDepartment.App.Models;

/// <summary>
/// Расширенное представление журнала движения ТМЦ (v_stock_movements_full).
/// </summary>
public sealed class StockMovementFullView
{
    public int IdMovement { get; set; }
    public string DocNumber { get; set; } = string.Empty;
    public string MovementType { get; set; } = string.Empty;
    public DateTime MovementDate { get; set; }
    public int IdMaterial { get; set; }
    public string Sku { get; set; } = string.Empty;
    public string MaterialName { get; set; } = string.Empty;
    public string CategoryName { get; set; } = string.Empty;
    public string Unit { get; set; } = string.Empty;
    public decimal Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public decimal LineAmount { get; set; }
    public int? IdOrder { get; set; }
    public string? OrderNumber { get; set; }
    public string? SupplierName { get; set; }
    public int? IdDepartment { get; set; }
    public string? DeptName { get; set; }
    public int? IdRequest { get; set; }
    public string? RequestNumber { get; set; }
    public string CounterpartyName { get; set; } = string.Empty;
    public int IdUser { get; set; }
    public string UserName { get; set; } = string.Empty;
    public string? Notes { get; set; }
}
