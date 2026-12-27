namespace SupplyDepartment.App.Models;

/// <summary>
/// Поставщик ТМЦ.
/// </summary>
public sealed class Supplier
{
    public int IdSupplier { get; set; }
    public string SupplierName { get; set; } = string.Empty;
    public string Inn { get; set; } = string.Empty;
    public string? Address { get; set; }
    public string? Phone { get; set; }
    public string? Email { get; set; }
    public string? ContactPerson { get; set; }
    public decimal Rating { get; set; } = 5.00m;

    public override string ToString() => $"{SupplierName} (ИНН {Inn})";
}
