using System.Text;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using Xunit;

namespace SupplyDepartment.Tests;

[Collection("Database")]
public sealed class ReportsAndChartsTests
{
    private readonly DbConnectionFactory _factory;

    public ReportsAndChartsTests(DatabaseTestFixture fixture)
    {
        _factory = fixture.Factory;
    }

    [Fact]
    public void ReportBuilder_BuildsAllFourReportsWithTotalsAndFilters()
    {
        var builder = new ReportBuilderService(_factory);
        var periodFrom = new DateTime(2026, 5, 1);
        var periodTo = new DateTime(2026, 12, 31);

        var r1All = builder.BuildSupplierProcurementReport(generatedBy: "Тест");
        Assert.Equal(ReportType.SupplierProcurement, r1All.ReportType);
        Assert.Equal(8, r1All.Columns.Count);
        Assert.True(r1All.Rows.Count >= 10);
        Assert.Equal(8, r1All.TotalsRow.Length);
        Assert.StartsWith("ИТОГО", r1All.TotalsRow[0]);

        var r1Single = builder.BuildSupplierProcurementReport(periodFrom, periodTo, idSupplier: 1, supplierLabel: "Поставщик 1");
        Assert.Single(r1Single.Rows);
        Assert.Contains("Поставщик 1", r1Single.Subtitle);

        var r2All = builder.BuildStockAndDeficitReport();
        Assert.Equal(10, r2All.Columns.Count);
        Assert.True(r2All.Rows.Count >= 30);
        Assert.Contains(r2All.HighlightWarningRows, flag => flag);

        var r2Deficit = builder.BuildStockAndDeficitReport(onlyDeficit: true);
        Assert.True(r2Deficit.Rows.Count >= 5);
        Assert.True(r2Deficit.Rows.Count < r2All.Rows.Count);
        Assert.All(r2Deficit.Rows, row => Assert.Equal("Дефицит", row[9]));

        var r3All = builder.BuildRequestExecutionReport();
        Assert.Equal(10, r3All.Columns.Count);
        Assert.True(r3All.Rows.Count >= 20);

        var r3Filtered = builder.BuildRequestExecutionReport(periodFrom, periodTo, status: "Выполнена");
        Assert.NotEmpty(r3Filtered.Rows);
        Assert.All(r3Filtered.Rows, row => Assert.Equal("Выполнена", row[5]));

        var r4All = builder.BuildMaterialTurnoverReport(periodFrom, periodTo, idCategory: 1, categoryLabel: "Металлопрокат");
        Assert.Equal(10, r4All.Columns.Count);
        Assert.NotEmpty(r4All.Rows);
        Assert.All(r4All.Rows, row => Assert.Equal("Металлопрокат", row[2]));
    }

    [Fact]
    public void ReportExportService_ExportsValidHtmlAndUtf8BomCsv()
    {
        var doc = new ReportDocument
        {
            ReportType = ReportType.StockAndDeficit,
            Title = "Тестовый отчёт <Склад>",
            Subtitle = "Категория: Все; \"дефицит\"",
            GeneratedAt = new DateTime(2026, 12, 18, 12, 30, 0),
            GeneratedBy = "Гордов В.Т.",
            Columns =
            [
                new("Sku", "Артикул"),
                new("Name", "Наименование"),
                new("Amount", "Сумма, руб.", IsNumeric: true)
            ],
            Rows =
            [
                ["МЕТ-001", "Лист \"Ст3\"; 4 мм", "1 250,00"],
                ["ЭЛК-002", "Автомат 3П", "490,00"]
            ],
            HighlightWarningRows = [true, false],
            TotalsRow = ["ИТОГО", "Позиций: 2", "1 740,00"],
            SummaryText = "Итого: 1 740,00 руб.",
            SuggestedFileBaseName = "test_report"
        };

        var tempDir = Path.Combine(Path.GetTempPath(), $"supply_report_test_{Guid.NewGuid():N}");
        Directory.CreateDirectory(tempDir);

        try
        {
            var htmlPath = Path.Combine(tempDir, "report.html");
            var csvPath = Path.Combine(tempDir, "report.csv");

            ReportExportService.ExportToHtml(doc, htmlPath);
            ReportExportService.ExportToCsv(doc, csvPath);

            var html = File.ReadAllText(htmlPath, Encoding.UTF8);
            Assert.Contains("<!DOCTYPE html>", html);
            Assert.Contains("Тестовый отчёт &lt;Склад&gt;", html);
            Assert.Contains("class=\"warning-row\"", html);
            Assert.Contains("<tfoot>", html);
            Assert.Contains("ИТОГО", html);

            var csvBytes = File.ReadAllBytes(csvPath);
            Assert.True(csvBytes.Length > 3);
            // Проверяем UTF-8 BOM (EF BB BF) для корректного открытия кириллицы в Excel.
            Assert.Equal(0xEF, csvBytes[0]);
            Assert.Equal(0xBB, csvBytes[1]);
            Assert.Equal(0xBF, csvBytes[2]);

            var csvText = Encoding.UTF8.GetString(csvBytes, 3, csvBytes.Length - 3);
            var lines = csvText.Split("\r\n", StringSplitOptions.RemoveEmptyEntries);
            Assert.Equal(4, lines.Length);
            Assert.Equal("Артикул;Наименование;Сумма, руб.", lines[0]);
            Assert.Contains("\"Лист \"\"Ст3\"\"; 4 мм\"", lines[1]);
            Assert.StartsWith("ИТОГО;", lines[3]);
        }
        finally
        {
            if (Directory.Exists(tempDir))
            {
                Directory.Delete(tempDir, recursive: true);
            }
        }
    }

    [Fact]
    public void ChartBuilderService_RendersAndExportsAllThreePngCharts()
    {
        var reportRepo = new ReportRepository(_factory);
        var suppliers = reportRepo.GetSupplierProcurement();
        var monthly = reportRepo.GetMonthlySpend();
        var categories = reportRepo.GetStockValueByCategory();

        Assert.NotEmpty(suppliers);
        Assert.True(monthly.Count >= 6);
        Assert.True(categories.Count >= 5);

        // Проверяем хронологический порядок месяцев
        for (var i = 1; i < monthly.Count; i++)
        {
            var prev = monthly[i - 1].OrderYear * 100 + monthly[i - 1].OrderMonth;
            var curr = monthly[i].OrderYear * 100 + monthly[i].OrderMonth;
            Assert.True(curr >= prev);
        }

        var tempDir = Path.Combine(Path.GetTempPath(), $"supply_charts_test_{Guid.NewGuid():N}");
        try
        {
            var files = ChartBuilderService.ExportAllChartsToDirectory(
                tempDir,
                suppliers,
                monthly,
                categories,
                "Весь период");

            Assert.Equal(3, files.Count);
            foreach (var file in files)
            {
                Assert.True(File.Exists(file), $"Файл графика не создан: {file}");
                var bytes = File.ReadAllBytes(file);
                Assert.True(bytes.Length > 4096, $"Файл графика слишком мал: {file}");
                // PNG magic signature: 89 50 4E 47
                Assert.Equal(0x89, bytes[0]);
                Assert.Equal(0x50, bytes[1]);
                Assert.Equal(0x4E, bytes[2]);
                Assert.Equal(0x47, bytes[3]);
            }

            // Проверяем рендеринг пустых выборок без исключений
            using var emptyPlot = new ScottPlot.Plot();
            ChartBuilderService.RenderSupplierProcurement(emptyPlot, Array.Empty<SupplierProcurementReportRow>());
            ChartBuilderService.RenderMonthlySpend(emptyPlot, Array.Empty<MonthlySpendReportRow>());
            ChartBuilderService.RenderStockByCategory(emptyPlot, Array.Empty<CategoryStockValueRow>());
        }
        finally
        {
            if (Directory.Exists(tempDir))
            {
                Directory.Delete(tempDir, recursive: true);
            }
        }
    }
}
