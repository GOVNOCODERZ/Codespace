using System.Globalization;
using System.Net;
using System.Text;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Построение первичной накладной (приходной / расходной) по складским операциям из БД.
/// </summary>
public sealed class InvoiceBuilderService
{
    private readonly MovementRepository _movementRepo;

    public InvoiceBuilderService(DbConnectionFactory factory)
    {
        _movementRepo = new MovementRepository(factory);
    }

    public InvoiceDocument Build(string docNumber, string movementType)
    {
        if (string.IsNullOrWhiteSpace(docNumber))
        {
            throw new ArgumentException("Укажите номер накладной.", nameof(docNumber));
        }

        var lines = _movementRepo.GetInvoiceLines(docNumber, movementType);
        if (lines.Count == 0)
        {
            throw new InvalidOperationException($"Накладная {docNumber.Trim()} не найдена.");
        }

        var first = lines[0];
        var total = lines.Sum(l => l.LineAmount);
        var notes = string.Join("; ", lines
            .Select(l => l.Notes?.Trim())
            .Where(n => !string.IsNullOrWhiteSpace(n))
            .Distinct(StringComparer.Ordinal));

        return new InvoiceDocument
        {
            DocNumber = first.DocNumber,
            MovementType = first.MovementType,
            DocDate = lines.Min(l => l.MovementDate),
            IsIncome = string.Equals(first.MovementType, "Приход", StringComparison.OrdinalIgnoreCase),
            OrderNumber = lines.Select(l => l.OrderNumber).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
            OrderDate = lines.Select(l => l.OrderDate).FirstOrDefault(d => d.HasValue),
            SupplierName = lines.Select(l => l.SupplierName).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
            SupplierInn = lines.Select(l => l.SupplierInn).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
            SupplierAddress = lines.Select(l => l.SupplierAddress).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
            SupplierPhone = lines.Select(l => l.SupplierPhone).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
            DeptName = lines.Select(l => l.DeptName).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
            DeptHeadName = lines.Select(l => l.DeptHeadName).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
            RequestNumber = lines.Select(l => l.RequestNumber).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
            RequestDate = lines.Select(l => l.RequestDate).FirstOrDefault(d => d.HasValue),
            ResponsibleName = first.UserName,
            Notes = string.IsNullOrWhiteSpace(notes) ? null : notes,
            Lines = lines,
            TotalAmount = total,
            TotalAmountInWords = RussianMoneyWords.ToWords(total),
            GeneratedAt = DateTime.Now
        };
    }
}

/// <summary>
/// Экспорт первичной накладной в печатный HTML-документ формата A4 portrait (подходит для сохранения в PDF).
/// </summary>
public static class InvoiceExportService
{
    private static readonly CultureInfo RuCulture = CultureInfo.GetCultureInfo("ru-RU");

    public static string GenerateHtml(InvoiceDocument doc)
    {
        ArgumentNullException.ThrowIfNull(doc);

        var title = doc.IsIncome
            ? $"ПРИХОДНАЯ НАКЛАДНАЯ № {doc.DocNumber}"
            : $"РАСХОДНАЯ НАКЛАДНАЯ (требование-накладная) № {doc.DocNumber}";

        var sb = new StringBuilder();
        sb.AppendLine("<!DOCTYPE html>");
        sb.AppendLine("<html lang=\"ru\">");
        sb.AppendLine("<head>");
        sb.AppendLine("  <meta charset=\"utf-8\">");
        sb.AppendLine($"  <title>{WebUtility.HtmlEncode(title)}</title>");
        sb.AppendLine("  <style>");
        sb.AppendLine("    * { box-sizing: border-box; }");
        sb.AppendLine("    body { font-family: 'Segoe UI', Arial, sans-serif; color: #1e293b; margin: 24px auto; max-width: 820px; font-size: 13px; background: #ffffff; line-height: 1.4; }");
        sb.AppendLine("    .toolbar { margin-bottom: 16px; display: flex; gap: 10px; }");
        sb.AppendLine("    .btn-print { background: #2563eb; color: #fff; border: none; padding: 8px 16px; border-radius: 4px; cursor: pointer; font-size: 13px; font-weight: 600; }");
        sb.AppendLine("    .btn-print:hover { background: #1d4ed8; }");
        sb.AppendLine("    .org { font-size: 11px; text-transform: uppercase; letter-spacing: 0.06em; color: #64748b; border-bottom: 1px solid #cbd5e1; padding-bottom: 6px; margin-bottom: 16px; }");
        sb.AppendLine("    .doc-title { text-align: center; margin-bottom: 18px; }");
        sb.AppendLine("    .doc-title h1 { margin: 0 0 4px 0; font-size: 18px; color: #0f172a; }");
        sb.AppendLine("    .doc-title .doc-date { font-size: 13px; color: #475569; }");
        sb.AppendLine("    table.meta { width: 100%; border-collapse: collapse; margin-bottom: 16px; font-size: 12.5px; }");
        sb.AppendLine("    table.meta td { padding: 4px 8px; vertical-align: top; border-bottom: 1px dotted #cbd5e1; }");
        sb.AppendLine("    table.meta td.lbl { width: 200px; color: #475569; font-weight: 600; }");
        sb.AppendLine("    table.items { width: 100%; border-collapse: collapse; margin-bottom: 12px; font-size: 12px; }");
        sb.AppendLine("    table.items th, table.items td { border: 1px solid #475569; padding: 6px 8px; vertical-align: middle; }");
        sb.AppendLine("    table.items thead th { background: #f1f5f9; color: #0f172a; font-weight: 700; text-align: left; }");
        sb.AppendLine("    table.items tfoot td { background: #e2e8f0; color: #0f172a; font-weight: 700; }");
        sb.AppendLine("    .num { text-align: right; white-space: nowrap; }");
        sb.AppendLine("    .center { text-align: center; white-space: nowrap; }");
        sb.AppendLine("    .summary { margin: 10px 0 24px 0; font-size: 13px; }");
        sb.AppendLine("    .summary p { margin: 4px 0; }");
        sb.AppendLine("    .signatures { margin-top: 28px; display: flex; flex-direction: column; gap: 22px; font-size: 13px; }");
        sb.AppendLine("    .sig-row { display: flex; align-items: baseline; gap: 12px; }");
        sb.AppendLine("    .sig-role { min-width: 280px; font-weight: 600; color: #0f172a; }");
        sb.AppendLine("    .sig-line { flex: 1; border-bottom: 1px solid #334155; text-align: center; padding-bottom: 2px; min-width: 140px; }");
        sb.AppendLine("    .sig-name { min-width: 200px; border-bottom: 1px solid #334155; text-align: center; padding-bottom: 2px; }");
        sb.AppendLine("    .sig-hints { display: flex; gap: 12px; font-size: 10px; color: #64748b; margin-top: -18px; }");
        sb.AppendLine("    .sig-hints .h-role { min-width: 280px; }");
        sb.AppendLine("    .sig-hints .h-line { flex: 1; text-align: center; min-width: 140px; }");
        sb.AppendLine("    .sig-hints .h-name { min-width: 200px; text-align: center; }");
        sb.AppendLine("    .footer { margin-top: 32px; border-top: 1px solid #e2e8f0; padding-top: 8px; font-size: 11px; color: #64748b; text-align: right; }");
        sb.AppendLine("    @media print {");
        sb.AppendLine("      @page { size: A4 portrait; margin: 15mm; }");
        sb.AppendLine("      body { margin: 0; max-width: none; }");
        sb.AppendLine("      .no-print { display: none !important; }");
        sb.AppendLine("      thead { display: table-header-group; }");
        sb.AppendLine("    }");
        sb.AppendLine("  </style>");
        sb.AppendLine("</head>");
        sb.AppendLine("<body>");
        sb.AppendLine("  <div class=\"toolbar no-print\">");
        sb.AppendLine("    <button class=\"btn-print\" onclick=\"window.print()\">Печать / Сохранить в PDF</button>");
        sb.AppendLine("  </div>");
        sb.AppendLine("  <div class=\"org\">Отдел материально-технического снабжения</div>");
        sb.AppendLine("  <div class=\"doc-title\">");
        sb.AppendLine($"    <h1>{WebUtility.HtmlEncode(title)}</h1>");
        sb.AppendLine($"    <div class=\"doc-date\">от {doc.DocDate.ToString("dd.MM.yyyy", RuCulture)}</div>");
        sb.AppendLine("  </div>");

        sb.AppendLine("  <table class=\"meta\">");
        if (doc.IsIncome)
        {
            var supplierParts = new List<string>();
            if (!string.IsNullOrWhiteSpace(doc.SupplierName))
            {
                supplierParts.Add(doc.SupplierName);
                if (!string.IsNullOrWhiteSpace(doc.SupplierInn))
                    supplierParts.Add($"ИНН {doc.SupplierInn}");
                if (!string.IsNullOrWhiteSpace(doc.SupplierAddress))
                    supplierParts.Add(doc.SupplierAddress);
                if (!string.IsNullOrWhiteSpace(doc.SupplierPhone))
                    supplierParts.Add($"тел. {doc.SupplierPhone}");
            }
            var supplierText = supplierParts.Count > 0
                ? string.Join(", ", supplierParts)
                : "не указан (ручное оприходование)";

            var orderBasis = !string.IsNullOrWhiteSpace(doc.OrderNumber)
                ? (doc.OrderDate.HasValue
                    ? $"Заказ поставщику № {doc.OrderNumber} от {doc.OrderDate.Value.ToString("dd.MM.yyyy", RuCulture)}"
                    : $"Заказ поставщику № {doc.OrderNumber}")
                : "—";

            AppendMetaRow(sb, "Поставщик:", supplierText);
            AppendMetaRow(sb, "Получатель:", "Склад отдела снабжения");
            AppendMetaRow(sb, "Основание:", orderBasis);
        }
        else
        {
            var deptText = !string.IsNullOrWhiteSpace(doc.DeptName)
                ? doc.DeptName
                : "не указано (складское списание)";

            var requestBasis = !string.IsNullOrWhiteSpace(doc.RequestNumber)
                ? (doc.RequestDate.HasValue
                    ? $"Заявка № {doc.RequestNumber} от {doc.RequestDate.Value.ToString("dd.MM.yyyy", RuCulture)}"
                    : $"Заявка № {doc.RequestNumber}")
                : "—";

            AppendMetaRow(sb, "Отправитель:", "Склад отдела снабжения");
            AppendMetaRow(sb, "Получатель:", deptText);
            if (!string.IsNullOrWhiteSpace(doc.DeptHeadName))
            {
                AppendMetaRow(sb, "Руководитель подразделения:", doc.DeptHeadName);
            }
            AppendMetaRow(sb, "Основание:", requestBasis);
        }

        if (!string.IsNullOrWhiteSpace(doc.Notes))
        {
            AppendMetaRow(sb, "Примечание:", doc.Notes);
        }
        sb.AppendLine("  </table>");

        sb.AppendLine("  <table class=\"items\">");
        sb.AppendLine("    <thead>");
        sb.AppendLine("      <tr>");
        sb.AppendLine("        <th class=\"center\" style=\"width: 40px;\">№</th>");
        sb.AppendLine("        <th style=\"width: 100px;\">Артикул</th>");
        sb.AppendLine("        <th>Наименование ТМЦ</th>");
        sb.AppendLine("        <th class=\"center\" style=\"width: 55px;\">Ед.</th>");
        sb.AppendLine("        <th class=\"num\" style=\"width: 100px;\">Количество</th>");
        sb.AppendLine("        <th class=\"num\" style=\"width: 105px;\">Цена, руб.</th>");
        sb.AppendLine("        <th class=\"num\" style=\"width: 115px;\">Сумма, руб.</th>");
        sb.AppendLine("      </tr>");
        sb.AppendLine("    </thead>");
        sb.AppendLine("    <tbody>");

        for (var i = 0; i < doc.Lines.Count; i++)
        {
            var line = doc.Lines[i];
            sb.AppendLine("      <tr>");
            sb.AppendLine($"        <td class=\"center\">{i + 1}</td>");
            sb.AppendLine($"        <td>{WebUtility.HtmlEncode(line.Sku)}</td>");
            sb.AppendLine($"        <td>{WebUtility.HtmlEncode(line.MaterialName)}</td>");
            sb.AppendLine($"        <td class=\"center\">{WebUtility.HtmlEncode(line.Unit)}</td>");
            sb.AppendLine($"        <td class=\"num\">{line.Quantity.ToString("N3", RuCulture)}</td>");
            sb.AppendLine($"        <td class=\"num\">{line.UnitPrice.ToString("N2", RuCulture)}</td>");
            sb.AppendLine($"        <td class=\"num\">{line.LineAmount.ToString("N2", RuCulture)}</td>");
            sb.AppendLine("      </tr>");
        }

        sb.AppendLine("    </tbody>");
        sb.AppendLine("    <tfoot>");
        sb.AppendLine("      <tr>");
        sb.AppendLine("        <td colspan=\"6\" class=\"num\">Итого:</td>");
        sb.AppendLine($"        <td class=\"num\">{doc.TotalAmount.ToString("N2", RuCulture)}</td>");
        sb.AppendLine("      </tr>");
        sb.AppendLine("    </tfoot>");
        sb.AppendLine("  </table>");

        sb.AppendLine("  <div class=\"summary\">");
        sb.AppendLine($"    <p>Всего наименований: <strong>{doc.Lines.Count}</strong> на сумму <strong>{doc.TotalAmount.ToString("N2", RuCulture)}</strong> руб.</p>");
        sb.AppendLine($"    <p>Сумма прописью: <strong>{WebUtility.HtmlEncode(doc.TotalAmountInWords)}</strong>.</p>");
        sb.AppendLine("  </div>");

        sb.AppendLine("  <div class=\"signatures\">");
        if (doc.IsIncome)
        {
            AppendSignatureRow(sb, "Сдал (представитель поставщика):", string.Empty);
            AppendSignatureRow(sb, "Принял (кладовщик):", doc.ResponsibleName);
        }
        else
        {
            AppendSignatureRow(sb, "Отпустил (кладовщик):", doc.ResponsibleName);
            AppendSignatureRow(sb, "Получил:", string.Empty);
            AppendSignatureRow(sb, "Разрешил (руководитель подразделения):", doc.DeptHeadName ?? string.Empty);
        }
        sb.AppendLine("  </div>");

        sb.AppendLine($"  <div class=\"footer\">Сформировано {doc.GeneratedAt.ToString("dd.MM.yyyy HH:mm", RuCulture)} в ИС «Отдел снабжения»</div>");
        sb.AppendLine("</body>");
        sb.AppendLine("</html>");

        return sb.ToString();
    }

    public static void ExportToHtml(InvoiceDocument doc, string filePath)
    {
        ArgumentNullException.ThrowIfNull(doc);
        if (string.IsNullOrWhiteSpace(filePath))
        {
            throw new ArgumentException("Укажите путь для сохранения HTML-файла.", nameof(filePath));
        }

        var dir = Path.GetDirectoryName(filePath);
        if (!string.IsNullOrWhiteSpace(dir))
        {
            Directory.CreateDirectory(dir);
        }

        File.WriteAllText(filePath, GenerateHtml(doc), new UTF8Encoding(encoderShouldEmitUTF8Identifier: false));
    }

    private static void AppendMetaRow(StringBuilder sb, string label, string value)
    {
        sb.AppendLine("    <tr>");
        sb.AppendLine($"      <td class=\"lbl\">{WebUtility.HtmlEncode(label)}</td>");
        sb.AppendLine($"      <td>{WebUtility.HtmlEncode(value)}</td>");
        sb.AppendLine("    </tr>");
    }

    private static void AppendSignatureRow(StringBuilder sb, string roleLabel, string personName)
    {
        sb.AppendLine("    <div class=\"sig-row\">");
        sb.AppendLine($"      <div class=\"sig-role\">{WebUtility.HtmlEncode(roleLabel)}</div>");
        sb.AppendLine("      <div class=\"sig-line\">&nbsp;</div>");
        sb.AppendLine($"      <div class=\"sig-name\">{(string.IsNullOrWhiteSpace(personName) ? "&nbsp;" : WebUtility.HtmlEncode(personName))}</div>");
        sb.AppendLine("    </div>");
        sb.AppendLine("    <div class=\"sig-hints\">");
        sb.AppendLine("      <div class=\"h-role\"></div>");
        sb.AppendLine("      <div class=\"h-line\">подпись</div>");
        sb.AppendLine("      <div class=\"h-name\">расшифровка подписи</div>");
        sb.AppendLine("    </div>");
    }
}
