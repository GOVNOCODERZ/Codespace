namespace SupplyDepartment.App.Models;

/// <summary>
/// Расширенное представление номенклатуры и складских остатков (v_materials_stock).
/// </summary>
public sealed class MaterialStockView
{
    public int IdMaterial { get; set; }
    public string Sku { get; set; } = string.Empty;
    public string MaterialName { get; set; } = string.Empty;
    public int IdCategory { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public string Unit { get; set; } = string.Empty;
    public decimal MinStock { get; set; }
    public decimal CurrentStock { get; set; }
    public decimal UnitPrice { get; set; }
    public decimal StockValue { get; set; }
    public bool IsDeficit { get; set; }
    public decimal DeficitQty { get; set; }
    public string? Description { get; set; }
    public int PhotosCount { get; set; }
    public string? PrimaryPhotoPath { get; set; }
}
