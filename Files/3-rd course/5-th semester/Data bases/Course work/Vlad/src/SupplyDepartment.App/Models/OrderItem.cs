namespace SupplyDepartment.App.Models;

/// <summary>
/// Позиция заказа поставщику (order_items + данные материала).
/// </summary>
public sealed class OrderItem
{
    public int IdOrderItem { get; set; }
    public int IdOrder { get; set; }
    public int IdMaterial { get; set; }
    public string MaterialSku { get; set; } = string.Empty;
    public string MaterialName { get; set; } = string.Empty;
    public string Unit { get; set; } = string.Empty;
    public decimal QtyOrdered { get; set; }
    public decimal QtyReceived { get; set; }
    public decimal UnitPrice { get; set; }

    public decimal LineTotal => Math.Round(QtyOrdered * UnitPrice, 2);
    public decimal QtyRemaining => Math.Max(0m, QtyOrdered - QtyReceived);
}
