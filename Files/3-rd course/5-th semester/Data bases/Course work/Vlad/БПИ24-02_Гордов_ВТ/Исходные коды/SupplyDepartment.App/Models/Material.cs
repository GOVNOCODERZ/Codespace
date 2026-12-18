namespace SupplyDepartment.App.Models;

/// <summary>
/// Товарно-материальная ценность (ТМЦ) из таблицы materials.
/// </summary>
public sealed class Material
{
    public int IdMaterial { get; set; }
    public string Sku { get; set; } = string.Empty;
    public string MaterialName { get; set; } = string.Empty;
    public int IdCategory { get; set; }
    public string Unit { get; set; } = string.Empty;
    public decimal MinStock { get; set; }
    public decimal CurrentStock { get; set; }
    public decimal UnitPrice { get; set; }
    public string? Description { get; set; }

    public override string ToString() => $"{Sku} — {MaterialName}";
}
