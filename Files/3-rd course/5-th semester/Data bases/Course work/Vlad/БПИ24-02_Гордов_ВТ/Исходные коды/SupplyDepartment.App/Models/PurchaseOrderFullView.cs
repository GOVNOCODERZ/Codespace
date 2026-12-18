namespace SupplyDepartment.App.Models;

/// <summary>
/// Сводное представление заказов поставщикам (v_purchase_orders_full).
/// </summary>
public sealed class PurchaseOrderFullView
{
    public int IdOrder { get; set; }
    public string OrderNumber { get; set; } = string.Empty;
    public int IdSupplier { get; set; }
    public string SupplierName { get; set; } = string.Empty;
    public string SupplierInn { get; set; } = string.Empty;
    public int IdUser { get; set; }
    public string ManagerName { get; set; } = string.Empty;
    public DateTime OrderDate { get; set; }
    public DateTime ExpectedDate { get; set; }
    public string Status { get; set; } = string.Empty;
    public decimal TotalAmount { get; set; }
    public int ItemsCount { get; set; }
    public decimal TotalQtyOrdered { get; set; }
    public decimal TotalQtyReceived { get; set; }
    public decimal DeliveryPercent { get; set; }
    public string? Comment { get; set; }
}
