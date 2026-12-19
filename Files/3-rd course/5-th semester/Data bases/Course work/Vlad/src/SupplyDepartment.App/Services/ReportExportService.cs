using System.Globalization;
using System.Net;
using System.Text;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Типы аналитических отчётов раздела «Отчёты».
/// </summary>
public enum ReportType
{
    SupplierProcurement,
    StockAndDeficit,
    RequestExecution,
    MaterialTurnover
}

/// <summary>
/// Описание столбца отчёта для предпросмотра и экспорта.
/// </summary>
public sealed record ReportColumn(
    string Key,
    string Header,
    bool IsNumeric = false,
    bool IsCenter = false,
    int Width = 120,
    bool Fill = false);

/// <summary>
/// Сформированный документ отчёта (заголовок, таблица данных, подсветка и итоги).
/// </summary>
public sealed class ReportDocument
{
    public ReportType ReportType { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Subtitle { get; set; } = string.Empty;
    public DateTime GeneratedAt { get; set; } = DateTime.Now;
    public string GeneratedBy { get; set; } = string.Empty;
    public List<ReportColumn> Columns { get; set; } = [];
    public List<string[]> Rows { get; set; } = [];
    public List<bool> HighlightWarningRows { get; set; } = [];
    public string[] TotalsRow { get; set; } = [];
    public string SummaryText { get; set; } = string.Empty;
    public string SuggestedFileBaseName { get; set; } = "report";
}

/// <summary>
/// Сервис формирования 4 аналитических отчётов на основе ReportRepository.
/// </summary>
public sealed class ReportBuilderService
{
    private static readonly CultureInfo RuCulture = CultureInfo.GetCultureInfo("ru-RU");
    private readonly ReportRepository _reportRepo;

    public ReportBuilderService(DbConnectionFactory factory)
    {
        _reportRepo = new ReportRepository(factory);
    }

    public ReportDocument BuildSupplierProcurementReport(
        DateTime? dateFrom = null,
        DateTime? dateTo = null,
        int? idSupplier = null,
        string? supplierLabel = null,
        string generatedBy = "")
    {
        var data = _reportRepo.GetSupplierProcurement(dateFrom, dateTo, idSupplier);

        var columns = new List<ReportColumn>
        {
            new("SupplierName", "Поставщик", Width: 220, Fill: true),
            new("Inn", "ИНН", IsCenter: true, Width: 115),
            new("Rating", "Рейтинг", IsNumeric: true, Width: 80),
            new("OrdersCount", "Заказов", IsNumeric: true, Width: 85),
            new("CompletedOrdersCount", "Поставлено", IsNumeric: true, Width: 95),
            new("TotalProcurementAmount", "Сумма закупок, руб.", IsNumeric: true, Width: 145),
            new("AvgOrderAmount", "Средний чек, руб.", IsNumeric: true, Width: 135),
            new("LastOrderDate", "Последний заказ", IsCenter: true, Width: 115)
        };

        var rows = new List<string[]>(data.Count);
        var highlights = new List<bool>(data.Count);

        foreach (var item in data)
        {
            rows.Add(
            [
                item.SupplierName,
                item.Inn,
                item.Rating.ToString("N2", RuCulture),
                item.OrdersCount.ToString("N0", RuCulture),
                item.CompletedOrdersCount.ToString("N0", RuCulture),
                item.TotalProcurementAmount.ToString("N2", RuCulture),
                item.AvgOrderAmount.ToString("N2", RuCulture),
                item.LastOrderDate?.ToString("dd.MM.yyyy", RuCulture) ?? "—"
            ]);
            highlights.Add(false);
        }

        var avgRating = data.Count > 0 ? data.Average(x => x.Rating) : 0m;
        var totalOrders = data.Sum(x => x.OrdersCount);
        var totalCompleted = data.Sum(x => x.CompletedOrdersCount);
        var totalAmount = data.Sum(x => x.TotalProcurementAmount);
        var overallAvgOrder = totalOrders > 0 ? totalAmount / totalOrders : 0m;
        var latestOrder = data.Where(x => x.LastOrderDate.HasValue)
            .Select(x => x.LastOrderDate!.Value)
            .DefaultIfEmpty()
            .Max();

        var totals = new[]
        {
            $"ИТОГО ({data.Count} пост.)",
            string.Empty,
            data.Count > 0 ? avgRating.ToString("N2", RuCulture) : "0,00",
            totalOrders.ToString("N0", RuCulture),
            totalCompleted.ToString("N0", RuCulture),
            totalAmount.ToString("N2", RuCulture),
            overallAvgOrder.ToString("N2", RuCulture),
            latestOrder == default ? "—" : latestOrder.ToString("dd.MM.yyyy", RuCulture)
        };

        var periodText = FormatPeriod(dateFrom, dateTo);
        var filterText = string.IsNullOrWhiteSpace(supplierLabel) ? "Все поставщики" : supplierLabel;

        return new ReportDocument
        {
            ReportType = ReportType.SupplierProcurement,
            Title = "Отчёт 1. Закупки по поставщикам за период",
            Subtitle = $"Период: {periodText}  |  Поставщик: {filterText}",
            GeneratedAt = DateTime.Now,
            GeneratedBy = generatedBy,
            Columns = columns,
            Rows = rows,
            HighlightWarningRows = highlights,
            TotalsRow = totals,
            SummaryText = $"Поставщиков: {data.Count}  |  Заказов: {totalOrders}  |  Итого закупок: {totalAmount.ToString("N2", RuCulture)} руб.",
            SuggestedFileBaseName = "report_supplier_procurement"
        };
    }

    public ReportDocument BuildStockAndDeficitReport(
        int? idCategory = null,
        string? categoryLabel = null,
        bool onlyDeficit = false,
        string generatedBy = "")
    {
        var data = _reportRepo.GetStockAndDeficitReport(idCategory, onlyDeficit);

        var columns = new List<ReportColumn>
        {
            new("Sku", "Артикул", Width: 95),
            new("MaterialName", "Наименование ТМЦ", Width: 210, Fill: true),
            new("CategoryName", "Категория", Width: 155),
            new("Unit", "Ед.", IsCenter: true, Width: 50),
            new("MinStock", "Мин. остаток", IsNumeric: true, Width: 100),
            new("CurrentStock", "Тек. остаток", IsNumeric: true, Width: 100),
            new("DeficitQty", "Дефицит", IsNumeric: true, Width: 90),
            new("UnitPrice", "Цена, руб.", IsNumeric: true, Width: 95),
            new("StockValue", "Стоимость, руб.", IsNumeric: true, Width: 125),
            new("Status", "Статус", IsCenter: true, Width: 90)
        };

        var rows = new List<string[]>(data.Count);
        var highlights = new List<bool>(data.Count);

        foreach (var item in data)
        {
            rows.Add(
            [
                item.Sku,
                item.MaterialName,
                item.CategoryName,
                item.Unit,
                item.MinStock.ToString("N3", RuCulture),
                item.CurrentStock.ToString("N3", RuCulture),
                item.DeficitQty.ToString("N3", RuCulture),
                item.UnitPrice.ToString("N2", RuCulture),
                item.StockValue.ToString("N2", RuCulture),
                item.IsDeficit ? "Дефицит" : "Норма"
            ]);
            highlights.Add(item.IsDeficit);
        }

        var deficitCount = data.Count(x => x.IsDeficit);
        var totalDeficitQty = data.Sum(x => x.DeficitQty);
        var totalStockValue = data.Sum(x => x.StockValue);

        var totals = new[]
        {
            "ИТОГО",
            $"Позиций: {data.Count}, дефицит: {deficitCount}",
            string.Empty,
            string.Empty,
            string.Empty,
            string.Empty,
            totalDeficitQty.ToString("N3", RuCulture),
            string.Empty,
            totalStockValue.ToString("N2", RuCulture),
            deficitCount > 0 ? $"Дефицит: {deficitCount}" : "Норма"
        };

        var catText = string.IsNullOrWhiteSpace(categoryLabel) ? "Все категории" : categoryLabel;
        var modeText = onlyDeficit ? "Только дефицитные позиции" : "Все позиции";

        return new ReportDocument
        {
            ReportType = ReportType.StockAndDeficit,
            Title = "Отчёт 2. Ведомость складских остатков и дефицитных позиций",
            Subtitle = $"Категория: {catText}  |  Выборка: {modeText}",
            GeneratedAt = DateTime.Now,
            GeneratedBy = generatedBy,
            Columns = columns,
            Rows = rows,
            HighlightWarningRows = highlights,
            TotalsRow = totals,
            SummaryText = $"Позиций: {data.Count}  |  Дефицит: {deficitCount}  |  Общая стоимость: {totalStockValue.ToString("N2", RuCulture)} руб.",
            SuggestedFileBaseName = "report_stock_deficit"
        };
    }

    public ReportDocument BuildRequestExecutionReport(
        DateTime? dateFrom = null,
        DateTime? dateTo = null,
        int? idDepartment = null,
        string? departmentLabel = null,
        string? status = null,
        string generatedBy = "")
    {
        var data = _reportRepo.GetRequestExecutionReport(dateFrom, dateTo, idDepartment, status);

        var columns = new List<ReportColumn>
        {
            new("RequestNumber", "№ заявки", Width: 115),
            new("RequestDate", "Дата заявки", IsCenter: true, Width: 95),
            new("NeededDate", "Срок", IsCenter: true, Width: 95),
            new("DeptName", "Подразделение", Width: 190, Fill: true),
            new("AuthorName", "Автор", Width: 145),
            new("Status", "Статус", IsCenter: true, Width: 105),
            new("ItemsCount", "Позиций", IsNumeric: true, Width: 75),
            new("TotalQtyRequested", "Запрошено", IsNumeric: true, Width: 95),
            new("TotalQtyIssued", "Выдано", IsNumeric: true, Width: 95),
            new("FulfillmentPercent", "Исполнение, %", IsNumeric: true, Width: 105)
        };

        var rows = new List<string[]>(data.Count);
        var highlights = new List<bool>(data.Count);

        foreach (var item in data)
        {
            rows.Add(
            [
                item.RequestNumber,
                item.RequestDate.ToString("dd.MM.yyyy", RuCulture),
                item.NeededDate.ToString("dd.MM.yyyy", RuCulture),
                item.DeptName,
                item.AuthorName,
                item.Status,
                item.ItemsCount.ToString("N0", RuCulture),
                item.TotalQtyRequested.ToString("N3", RuCulture),
                item.TotalQtyIssued.ToString("N3", RuCulture),
                item.FulfillmentPercent.ToString("N1", RuCulture) + "%"
            ]);
            highlights.Add(item.Status == "Отклонена");
        }

        var completedCount = data.Count(x => x.Status == "Выполнена");
        var totalItemsCount = data.Sum(x => x.ItemsCount);
        var totalRequested = data.Sum(x => x.TotalQtyRequested);
        var totalIssued = data.Sum(x => x.TotalQtyIssued);
        var overallPct = totalRequested > 0 ? Math.Round(totalIssued * 100m / totalRequested, 1) : 0m;

        var totals = new[]
        {
            "ИТОГО",
            string.Empty,
            string.Empty,
            $"Заявок: {data.Count} (вып.: {completedCount})",
            string.Empty,
            string.Empty,
            totalItemsCount.ToString("N0", RuCulture),
            totalRequested.ToString("N3", RuCulture),
            totalIssued.ToString("N3", RuCulture),
            overallPct.ToString("N1", RuCulture) + "%"
        };

        var periodText = FormatPeriod(dateFrom, dateTo);
        var deptText = string.IsNullOrWhiteSpace(departmentLabel) ? "Все подразделения" : departmentLabel;
        var statusText = string.IsNullOrWhiteSpace(status) ? "Все статусы" : status;

        return new ReportDocument
        {
            ReportType = ReportType.RequestExecution,
            Title = "Отчёт 3. Исполнение заявок подразделений",
            Subtitle = $"Период: {periodText}  |  Подразделение: {deptText}  |  Статус: {statusText}",
            GeneratedAt = DateTime.Now,
            GeneratedBy = generatedBy,
            Columns = columns,
            Rows = rows,
            HighlightWarningRows = highlights,
            TotalsRow = totals,
            SummaryText = $"Заявок: {data.Count}  |  Выполнено: {completedCount}  |  Исполнение по объёму: {overallPct.ToString("N1", RuCulture)}%",
            SuggestedFileBaseName = "report_request_execution"
        };
    }

    public ReportDocument BuildMaterialTurnoverReport(
        DateTime? dateFrom = null,
        DateTime? dateTo = null,
        int? idCategory = null,
        string? categoryLabel = null,
        string generatedBy = "")
    {
        var data = _reportRepo.GetMaterialTurnoverReport(dateFrom, dateTo, idCategory);

        var columns = new List<ReportColumn>
        {
            new("Sku", "Артикул", Width: 95),
            new("MaterialName", "Наименование ТМЦ", Width: 200, Fill: true),
            new("CategoryName", "Категория", Width: 145),
            new("Unit", "Ед.", IsCenter: true, Width: 50),
            new("IncomingQty", "Приход (кол-во)", IsNumeric: true, Width: 105),
            new("IncomingAmount", "Приход, руб.", IsNumeric: true, Width: 115),
            new("OutgoingQty", "Расход (кол-во)", IsNumeric: true, Width: 105),
            new("OutgoingAmount", "Расход, руб.", IsNumeric: true, Width: 115),
            new("CurrentStock", "Тек. остаток", IsNumeric: true, Width: 100),
            new("CurrentStockValue", "Стоимость ост., руб.", IsNumeric: true, Width: 125)
        };

        var rows = new List<string[]>(data.Count);
        var highlights = new List<bool>(data.Count);

        foreach (var item in data)
        {
            rows.Add(
            [
                item.Sku,
                item.MaterialName,
                item.CategoryName,
                item.Unit,
                item.IncomingQty.ToString("N3", RuCulture),
                item.IncomingAmount.ToString("N2", RuCulture),
                item.OutgoingQty.ToString("N3", RuCulture),
                item.OutgoingAmount.ToString("N2", RuCulture),
                item.CurrentStock.ToString("N3", RuCulture),
                item.CurrentStockValue.ToString("N2", RuCulture)
            ]);
            highlights.Add(false);
        }

        var totalInQty = data.Sum(x => x.IncomingQty);
        var totalInAmount = data.Sum(x => x.IncomingAmount);
        var totalOutQty = data.Sum(x => x.OutgoingQty);
        var totalOutAmount = data.Sum(x => x.OutgoingAmount);
        var totalCurrentStockValue = data.Sum(x => x.CurrentStockValue);

        var totals = new[]
        {
            "ИТОГО",
            $"Позиций ТМЦ: {data.Count}",
            string.Empty,
            string.Empty,
            totalInQty.ToString("N3", RuCulture),
            totalInAmount.ToString("N2", RuCulture),
            totalOutQty.ToString("N3", RuCulture),
            totalOutAmount.ToString("N2", RuCulture),
            string.Empty,
            totalCurrentStockValue.ToString("N2", RuCulture)
        };

        var periodText = FormatPeriod(dateFrom, dateTo);
        var catText = string.IsNullOrWhiteSpace(categoryLabel) ? "Все категории" : categoryLabel;

        return new ReportDocument
        {
            ReportType = ReportType.MaterialTurnover,
            Title = "Отчёт 4. Оборотная ведомость движения ТМЦ за период",
            Subtitle = $"Период: {periodText}  |  Категория: {catText}",
            GeneratedAt = DateTime.Now,
            GeneratedBy = generatedBy,
            Columns = columns,
            Rows = rows,
            HighlightWarningRows = highlights,
            TotalsRow = totals,
            SummaryText = $"Позиций: {data.Count}  |  Приход: {totalInAmount.ToString("N2", RuCulture)} руб.  |  Расход: {totalOutAmount.ToString("N2", RuCulture)} руб.  |  Остаток: {totalCurrentStockValue.ToString("N2", RuCulture)} руб.",
            SuggestedFileBaseName = "report_material_turnover"
        };
    }

    private static string FormatPeriod(DateTime? dateFrom, DateTime? dateTo)
    {
        if (!dateFrom.HasValue && !dateTo.HasValue)
        {
            return "Весь период";
        }

        if (dateFrom.HasValue && dateTo.HasValue)
        {
            return $"с {dateFrom.Value.ToString("dd.MM.yyyy", RuCulture)} по {dateTo.Value.ToString("dd.MM.yyyy", RuCulture)}";
        }

        return dateFrom.HasValue
            ? $"с {dateFrom.Value.ToString("dd.MM.yyyy", RuCulture)}"
            : $"по {dateTo!.Value.ToString("dd.MM.yyyy", RuCulture)}";
    }
}

/// <summary>
/// Экспорт сформированных отчётов в печатный HTML (подходит для сохранения в PDF) и CSV (Excel UTF-8 BOM).
/// </summary>
public static class ReportExportService
{
    public static string GenerateHtml(ReportDocument doc)
    {
        ArgumentNullException.ThrowIfNull(doc);

        var sb = new StringBuilder();
        sb.AppendLine("<!DOCTYPE html>");
        sb.AppendLine("<html lang=\"ru\">");
        sb.AppendLine("<head>");
        sb.AppendLine("  <meta charset=\"utf-8\">");
        sb.AppendLine($"  <title>{WebUtility.HtmlEncode(doc.Title)}</title>");
        sb.AppendLine("  <style>");
        sb.AppendLine("    * { box-sizing: border-box; }");
        sb.AppendLine("    body { font-family: 'Segoe UI', Arial, sans-serif; color: #1e293b; margin: 24px; font-size: 13px; background: #ffffff; }");
        sb.AppendLine("    .toolbar { margin-bottom: 16px; display: flex; gap: 10px; }");
        sb.AppendLine("    .btn-print { background: #2563eb; color: #fff; border: none; padding: 8px 16px; border-radius: 4px; cursor: pointer; font-size: 13px; font-weight: 600; }");
        sb.AppendLine("    .btn-print:hover { background: #1d4ed8; }");
        sb.AppendLine("    .header { border-bottom: 2px solid #1e293b; padding-bottom: 10px; margin-bottom: 14px; }");
        sb.AppendLine("    .org { font-size: 11px; text-transform: uppercase; letter-spacing: 0.06em; color: #64748b; margin-bottom: 4px; }");
        sb.AppendLine("    h1 { margin: 0 0 6px 0; font-size: 19px; color: #0f172a; }");
        sb.AppendLine("    .meta { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 8px; font-size: 12px; color: #475569; }");
        sb.AppendLine("    table { width: 100%; border-collapse: collapse; margin-top: 8px; font-size: 12px; }");
        sb.AppendLine("    th, td { border: 1px solid #cbd5e1; padding: 6px 8px; vertical-align: middle; }");
        sb.AppendLine("    thead th { background: #f1f5f9; color: #0f172a; font-weight: 700; text-align: left; }");
        sb.AppendLine("    tbody tr:nth-child(even) { background: #f8fafc; }");
        sb.AppendLine("    tbody tr.warning-row { background: #fef2f2; color: #991b1b; font-weight: 600; }");
        sb.AppendLine("    tfoot td { background: #e2e8f0; color: #0f172a; font-weight: 700; border-top: 2px solid #64748b; }");
        sb.AppendLine("    .num { text-align: right; white-space: nowrap; }");
        sb.AppendLine("    .center { text-align: center; }");
        sb.AppendLine("    .footer-sign { margin-top: 18px; display: flex; justify-content: space-between; font-size: 12px; color: #475569; }");
        sb.AppendLine("    @media print {");
        sb.AppendLine("      @page { size: A4 landscape; margin: 12mm; }");
        sb.AppendLine("      body { margin: 0; }");
        sb.AppendLine("      .no-print { display: none !important; }");
        sb.AppendLine("      thead { display: table-header-group; }");
        sb.AppendLine("      tfoot { display: table-row-group; }");
        sb.AppendLine("    }");
        sb.AppendLine("  </style>");
        sb.AppendLine("</head>");
        sb.AppendLine("<body>");
        sb.AppendLine("  <div class=\"toolbar no-print\">");
        sb.AppendLine("    <button class=\"btn-print\" onclick=\"window.print()\">Печать / Сохранить в PDF</button>");
        sb.AppendLine("  </div>");
        sb.AppendLine("  <div class=\"header\">");
        sb.AppendLine("    <div class=\"org\">Отдел материально-технического снабжения</div>");
        sb.AppendLine($"    <h1>{WebUtility.HtmlEncode(doc.Title)}</h1>");
        sb.AppendLine("    <div class=\"meta\">");
        sb.AppendLine($"      <span>{WebUtility.HtmlEncode(doc.Subtitle)}</span>");
        var generatedByText = string.IsNullOrWhiteSpace(doc.GeneratedBy)
            ? string.Empty
            : $"  |  Сформировал: {doc.GeneratedBy}";
        sb.AppendLine($"      <span>Дата формирования: {doc.GeneratedAt:dd.MM.yyyy HH:mm}{WebUtility.HtmlEncode(generatedByText)}</span>");
        sb.AppendLine("    </div>");
        sb.AppendLine("  </div>");
        sb.AppendLine("  <table>");
        sb.AppendLine("    <thead>");
        sb.AppendLine("      <tr>");

        foreach (var col in doc.Columns)
        {
            var cls = GetColumnCssClass(col);
            var clsAttr = string.IsNullOrEmpty(cls) ? string.Empty : $" class=\"{cls}\"";
            sb.AppendLine($"        <th{clsAttr}>{WebUtility.HtmlEncode(col.Header)}</th>");
        }

        sb.AppendLine("      </tr>");
        sb.AppendLine("    </thead>");
        sb.AppendLine("    <tbody>");

        for (var i = 0; i < doc.Rows.Count; i++)
        {
            var row = doc.Rows[i];
            var isWarning = i < doc.HighlightWarningRows.Count && doc.HighlightWarningRows[i];
            var trAttr = isWarning ? " class=\"warning-row\"" : string.Empty;
            sb.AppendLine($"      <tr{trAttr}>");
            for (var c = 0; c < doc.Columns.Count; c++)
            {
                var cell = c < row.Length ? row[c] : string.Empty;
                var cls = GetColumnCssClass(doc.Columns[c]);
                var clsAttr = string.IsNullOrEmpty(cls) ? string.Empty : $" class=\"{cls}\"";
                sb.AppendLine($"        <td{clsAttr}>{WebUtility.HtmlEncode(cell)}</td>");
            }
            sb.AppendLine("      </tr>");
        }

        sb.AppendLine("    </tbody>");

        if (doc.TotalsRow.Length > 0)
        {
            sb.AppendLine("    <tfoot>");
            sb.AppendLine("      <tr>");
            for (var c = 0; c < doc.Columns.Count; c++)
            {
                var cell = c < doc.TotalsRow.Length ? doc.TotalsRow[c] : string.Empty;
                var cls = GetColumnCssClass(doc.Columns[c]);
                var clsAttr = string.IsNullOrEmpty(cls) ? string.Empty : $" class=\"{cls}\"";
                sb.AppendLine($"        <td{clsAttr}>{WebUtility.HtmlEncode(cell)}</td>");
            }
            sb.AppendLine("      </tr>");
            sb.AppendLine("    </tfoot>");
        }

        sb.AppendLine("  </table>");
        sb.AppendLine("  <div class=\"footer-sign\">");
        sb.AppendLine($"    <span>{WebUtility.HtmlEncode(doc.SummaryText)}</span>");
        sb.AppendLine("    <span>Подпись ответственного: _____________________</span>");
        sb.AppendLine("  </div>");
        sb.AppendLine("</body>");
        sb.AppendLine("</html>");

        return sb.ToString();
    }

    public static void ExportToHtml(ReportDocument doc, string filePath)
    {
        ArgumentNullException.ThrowIfNull(doc);
        if (string.IsNullOrWhiteSpace(filePath))
        {
            throw new ArgumentException("Укажите путь для сохранения HTML-файла.", nameof(filePath));
        }

        EnsureParentDirectory(filePath);
        File.WriteAllText(filePath, GenerateHtml(doc), new UTF8Encoding(encoderShouldEmitUTF8Identifier: false));
    }

    public static string GenerateCsv(ReportDocument doc)
    {
        ArgumentNullException.ThrowIfNull(doc);

        var sb = new StringBuilder();
        AppendCsvRow(sb, doc.Columns.Select(c => c.Header));

        foreach (var row in doc.Rows)
        {
            AppendCsvRow(sb, row);
        }

        if (doc.TotalsRow.Length > 0)
        {
            AppendCsvRow(sb, doc.TotalsRow);
        }

        return sb.ToString();
    }

    public static void ExportToCsv(ReportDocument doc, string filePath)
    {
        ArgumentNullException.ThrowIfNull(doc);
        if (string.IsNullOrWhiteSpace(filePath))
        {
            throw new ArgumentException("Укажите путь для сохранения CSV-файла.", nameof(filePath));
        }

        EnsureParentDirectory(filePath);
        File.WriteAllText(filePath, GenerateCsv(doc), new UTF8Encoding(encoderShouldEmitUTF8Identifier: true));
    }

    private static string GetColumnCssClass(ReportColumn col)
    {
        if (col.IsNumeric) return "num";
        if (col.IsCenter) return "center";
        return string.Empty;
    }

    private static void AppendCsvRow(StringBuilder sb, IEnumerable<string> cells)
    {
        var first = true;
        foreach (var cell in cells)
        {
            if (!first)
            {
                sb.Append(';');
            }
            first = false;
            sb.Append(EscapeCsvCell(cell));
        }
        sb.Append("\r\n");
    }

    private static string EscapeCsvCell(string? value)
    {
        var text = value ?? string.Empty;
        if (text.IndexOfAny([';', '"', '\r', '\n']) >= 0)
        {
            return $"\"{text.Replace("\"", "\"\"")}\"";
        }
        return text;
    }

    private static void EnsureParentDirectory(string filePath)
    {
        var dir = Path.GetDirectoryName(filePath);
        if (!string.IsNullOrWhiteSpace(dir))
        {
            Directory.CreateDirectory(dir);
        }
    }
}
