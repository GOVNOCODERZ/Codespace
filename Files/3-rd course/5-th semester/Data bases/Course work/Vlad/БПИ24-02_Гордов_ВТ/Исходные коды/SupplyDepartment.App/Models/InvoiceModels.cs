namespace SupplyDepartment.App.Models;

/// <summary>
/// Строка печатной накладной (представление v_movement_invoice_lines).
/// </summary>
public sealed class InvoiceLine
{
    public int IdMovement { get; set; }
    public string DocNumber { get; set; } = string.Empty;
    public string MovementType { get; set; } = string.Empty;
    public DateTime MovementDate { get; set; }
    public int IdMaterial { get; set; }
    public string Sku { get; set; } = string.Empty;
    public string MaterialName { get; set; } = string.Empty;
    public string Unit { get; set; } = string.Empty;
    public decimal Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public decimal LineAmount { get; set; }
    public int? IdOrder { get; set; }
    public string? OrderNumber { get; set; }
    public DateTime? OrderDate { get; set; }
    public string? SupplierName { get; set; }
    public string? SupplierInn { get; set; }
    public string? SupplierAddress { get; set; }
    public string? SupplierPhone { get; set; }
    public int? IdDepartment { get; set; }
    public string? DeptName { get; set; }
    public string? DeptHeadName { get; set; }
    public int? IdRequest { get; set; }
    public string? RequestNumber { get; set; }
    public DateTime? RequestDate { get; set; }
    public int IdUser { get; set; }
    public string UserName { get; set; } = string.Empty;
    public string? Notes { get; set; }
}

/// <summary>
/// Сформированный документ первичной накладной (приходной или расходной).
/// </summary>
public sealed class InvoiceDocument
{
    public string DocNumber { get; set; } = string.Empty;
    public string MovementType { get; set; } = string.Empty;
    public DateTime DocDate { get; set; }
    public bool IsIncome { get; set; }
    public string? OrderNumber { get; set; }
    public DateTime? OrderDate { get; set; }
    public string? SupplierName { get; set; }
    public string? SupplierInn { get; set; }
    public string? SupplierAddress { get; set; }
    public string? SupplierPhone { get; set; }
    public string? DeptName { get; set; }
    public string? DeptHeadName { get; set; }
    public string? RequestNumber { get; set; }
    public DateTime? RequestDate { get; set; }
    public string ResponsibleName { get; set; } = string.Empty;
    public string? Notes { get; set; }
    public List<InvoiceLine> Lines { get; set; } = [];
    public decimal TotalAmount { get; set; }
    public string TotalAmountInWords { get; set; } = string.Empty;
    public DateTime GeneratedAt { get; set; } = DateTime.Now;
}
