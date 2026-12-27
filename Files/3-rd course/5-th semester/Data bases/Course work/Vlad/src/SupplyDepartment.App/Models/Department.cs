namespace SupplyDepartment.App.Models;

/// <summary>
/// Подразделение предприятия (заказчик ТМЦ).
/// </summary>
public sealed class Department
{
    public int IdDepartment { get; set; }
    public string DeptName { get; set; } = string.Empty;
    public string HeadName { get; set; } = string.Empty;
    public string? Phone { get; set; }
    public decimal MonthlyBudget { get; set; }

    public override string ToString() => DeptName;
}
