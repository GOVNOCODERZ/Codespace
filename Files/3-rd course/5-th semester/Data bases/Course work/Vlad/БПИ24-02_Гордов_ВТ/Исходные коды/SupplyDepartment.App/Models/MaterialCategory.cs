namespace SupplyDepartment.App.Models;

/// <summary>
/// Категория товарно-материальных ценностей.
/// </summary>
public sealed class MaterialCategory
{
    public int IdCategory { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public string? Description { get; set; }

    public override string ToString() => CategoryName;
}
