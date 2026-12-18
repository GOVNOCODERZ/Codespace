namespace SupplyDepartment.App.Models;

/// <summary>
/// Строка отчёта «Закупки по поставщикам» (v_report_supplier_procurement или выборка за период).
/// </summary>
public sealed class SupplierProcurementReportRow
{
    public int IdSupplier { get; set; }
    public string SupplierName { get; set; } = string.Empty;
    public string Inn { get; set; } = string.Empty;
    public decimal Rating { get; set; }
    public int OrdersCount { get; set; }
    public int CompletedOrdersCount { get; set; }
    public decimal TotalProcurementAmount { get; set; }
    public decimal AvgOrderAmount { get; set; }
    public DateTime? LastOrderDate { get; set; }
}

/// <summary>
/// Строка отчёта «Динамика затрат по месяцам» (v_report_monthly_spend).
/// </summary>
public sealed class MonthlySpendReportRow
{
    public string MonthKey { get; set; } = string.Empty;
    public int OrderYear { get; set; }
    public int OrderMonth { get; set; }
    public int OrdersCount { get; set; }
    public int SuppliersCount { get; set; }
    public decimal TotalSpend { get; set; }
    public decimal AvgOrderAmount { get; set; }
}

/// <summary>
/// Строка аналитики «Стоимость складских запасов по категориям».
/// </summary>
public sealed class CategoryStockValueRow
{
    public int IdCategory { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public int MaterialsCount { get; set; }
    public int DeficitCount { get; set; }
    public decimal TotalStockValue { get; set; }
}

/// <summary>
/// Строка отчёта «Оборотная ведомость движения ТМЦ за период».
/// </summary>
public sealed class TurnoverReportRow
{
    public int IdMaterial { get; set; }
    public string Sku { get; set; } = string.Empty;
    public string MaterialName { get; set; } = string.Empty;
    public string CategoryName { get; set; } = string.Empty;
    public string Unit { get; set; } = string.Empty;
    public decimal IncomingQty { get; set; }
    public decimal IncomingAmount { get; set; }
    public decimal OutgoingQty { get; set; }
    public decimal OutgoingAmount { get; set; }
    public decimal CurrentStock { get; set; }
    public decimal CurrentStockValue { get; set; }
}
