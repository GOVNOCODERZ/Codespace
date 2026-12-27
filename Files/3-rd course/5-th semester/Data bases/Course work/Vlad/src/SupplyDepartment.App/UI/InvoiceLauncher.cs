using System.Diagnostics;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Services;

namespace SupplyDepartment.App.UI;

/// <summary>
/// Построение и открытие печатной HTML-накладной во внешнем браузере.
/// </summary>
public static class InvoiceLauncher
{
    public static void ShowInvoice(Control owner, DbConnectionFactory factory, string docNumber, string movementType)
    {
        try
        {
            var builder = new InvoiceBuilderService(factory);
            var doc = builder.Build(docNumber, movementType);

            var outDir = Path.Combine(Path.GetTempPath(), "SupplyDepartment", "Накладные");
            Directory.CreateDirectory(outDir);

            var safeDoc = SanitizeFileName(doc.DocNumber);
            var safeType = SanitizeFileName(doc.MovementType);
            var filePath = Path.Combine(outDir, $"{safeDoc}_{safeType}.html");

            InvoiceExportService.ExportToHtml(doc, filePath);

            try
            {
                Process.Start(new ProcessStartInfo(filePath) { UseShellExecute = true });
            }
            catch (Exception openEx)
            {
                MessageBox.Show(
                    owner,
                    $"Накладная сохранена:\n{filePath}\n\nНе удалось автоматически открыть браузер: {openEx.Message}",
                    "Накладная",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Information);
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(owner, ex, "Ошибка формирования накладной");
        }
    }

    private static string SanitizeFileName(string value)
    {
        var invalid = Path.GetInvalidFileNameChars();
        var chars = value.Trim().Select(ch => invalid.Contains(ch) ? '_' : ch).ToArray();
        return new string(chars);
    }
}
