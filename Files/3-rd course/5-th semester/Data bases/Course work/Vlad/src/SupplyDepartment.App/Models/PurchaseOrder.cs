namespace SupplyDepartment.App.Models;

/// <summary>
/// Заказ на закупку поставщику (purchase_orders).
/// </summary>
public sealed class PurchaseOrder
{
    public int IdOrder { get; set; }
    public string OrderNumber { get; set; } = string.Empty;
    public int IdSupplier { get; set; }
    public int IdUser { get; set; }
    public DateTime OrderDate { get; set; } = DateTime.Today;
    public DateTime ExpectedDate { get; set; } = DateTime.Today.AddDays(7);
    public string Status { get; set; } = "Черновик";
    public decimal TotalAmount { get; set; }
    public string? Comment { get; set; }
}
