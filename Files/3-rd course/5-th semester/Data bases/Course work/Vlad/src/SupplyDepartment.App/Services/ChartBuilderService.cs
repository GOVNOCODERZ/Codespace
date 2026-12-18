using System.Globalization;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Построение 3 аналитических графиков на ScottPlot 5.1 и экспорт изображений в PNG.
/// </summary>
public static class ChartBuilderService
{
    private static readonly CultureInfo RuCulture = CultureInfo.GetCultureInfo("ru-RU");

    private static readonly string[] PaletteHex =
    [
        "#2563EB",
        "#16A34A",
        "#D97706",
        "#0891B2",
        "#7C3AED",
        "#DC2626",
        "#0D9488",
        "#4F46E5",
        "#EA580C",
        "#65A30D",
        "#0284C7",
        "#9333EA"
    ];

    private static readonly string[] ShortMonthNames =
    [
        "Янв", "Фев", "Мар", "Апр", "Май", "Июн",
        "Июл", "Авг", "Сен", "Окт", "Ноя", "Дек"
    ];

    public static void ResetPlot(ScottPlot.Plot plot)
    {
        ArgumentNullException.ThrowIfNull(plot);

        plot.Clear();
        foreach (var panel in plot.Axes.GetPanels().OfType<ScottPlot.Panels.LegendPanel>().ToList())
        {
            plot.Axes.Remove(panel);
        }

        plot.HideLegend();
        plot.FigureBackground.Color = ScottPlot.Color.FromHex("#FFFFFF");
        plot.DataBackground.Color = ScottPlot.Color.FromHex("#F8FAFC");
        plot.Font.Set("Segoe UI");
    }

    public static void RenderSupplierProcurement(
        ScottPlot.Plot plot,
        IReadOnlyList<SupplierProcurementReportRow> rows,
        string? periodLabel = null)
    {
        ResetPlot(plot);

        var title = string.IsNullOrWhiteSpace(periodLabel)
            ? "Объём закупок по поставщикам (руб.)"
            : $"Объём закупок по поставщикам ({periodLabel})";

        var items = rows
            .Where(r => r.TotalProcurementAmount > 0)
            .OrderByDescending(r => r.TotalProcurementAmount)
            .ToList();

        if (items.Count == 0)
        {
            RenderEmptyState(plot, title, "За выбранный период нет данных о закупках по поставщикам.");
            return;
        }

        plot.ShowAxesAndGrid();

        var bars = new List<ScottPlot.Bar>(items.Count);
        var tickGen = new ScottPlot.TickGenerators.NumericManual();

        for (var i = 0; i < items.Count; i++)
        {
            var item = items[i];
            var val = (double)item.TotalProcurementAmount;
            var color = ScottPlot.Color.FromHex(PaletteHex[i % PaletteHex.Length]);

            bars.Add(new ScottPlot.Bar
            {
                Position = i,
                Value = val,
                Size = 0.65,
                FillColor = color,
                LineColor = color,
                Label = FormatShortRub(item.TotalProcurementAmount)
            });

            tickGen.AddMajor(i, ShortenSupplierName(item.SupplierName));
        }

        var barPlot = plot.Add.Bars(bars);
        barPlot.ValueLabelStyle.FontName = "Segoe UI";
        barPlot.ValueLabelStyle.FontSize = 9.5f;
        barPlot.ValueLabelStyle.Bold = true;
        barPlot.ValueLabelStyle.ForeColor = ScottPlot.Color.FromHex("#1E293B");

        plot.Axes.Bottom.TickGenerator = tickGen;
        plot.Axes.Bottom.TickLabelStyle.FontName = "Segoe UI";
        plot.Axes.Bottom.TickLabelStyle.FontSize = 9.5f;
        plot.Axes.Bottom.TickLabelStyle.Rotation = -28;
        plot.Axes.Bottom.TickLabelStyle.Alignment = ScottPlot.Alignment.MiddleRight;
        plot.Axes.Bottom.MinimumSize = 115;

        plot.Axes.Left.TickGenerator = new ScottPlot.TickGenerators.NumericAutomatic
        {
            LabelFormatter = v => v.ToString("N0", RuCulture)
        };
        plot.Axes.Left.TickLabelStyle.FontName = "Segoe UI";
        plot.Axes.Left.TickLabelStyle.FontSize = 9.5f;

        plot.Title(title);
        plot.XLabel("Поставщики");
        plot.YLabel("Объём закупок, руб.");

        var maxVal = items.Max(x => (double)x.TotalProcurementAmount);
        plot.Axes.SetLimits(-0.7, bars.Count - 0.3, 0, Math.Max(maxVal * 1.18, 100));
    }

    public static void RenderMonthlySpend(
        ScottPlot.Plot plot,
        IReadOnlyList<MonthlySpendReportRow> rows,
        string? periodLabel = null)
    {
        ResetPlot(plot);

        var title = string.IsNullOrWhiteSpace(periodLabel)
            ? "Динамика расходов на закупки по месяцам"
            : $"Динамика расходов на закупки по месяцам ({periodLabel})";

        var ordered = rows
            .OrderBy(r => r.OrderYear)
            .ThenBy(r => r.OrderMonth)
            .ToList();

        if (ordered.Count == 0)
        {
            RenderEmptyState(plot, title, "За выбранный период нет данных о расходах на закупки.");
            return;
        }

        plot.ShowAxesAndGrid();

        var bars = new List<ScottPlot.Bar>(ordered.Count);
        var xs = new double[ordered.Count];
        var ys = new double[ordered.Count];
        var tickGen = new ScottPlot.TickGenerators.NumericManual();

        for (var i = 0; i < ordered.Count; i++)
        {
            var item = ordered[i];
            var val = (double)item.TotalSpend;
            xs[i] = i;
            ys[i] = val;

            bars.Add(new ScottPlot.Bar
            {
                Position = i,
                Value = val,
                Size = 0.55,
                FillColor = ScottPlot.Color.FromHex("#93C5FD"),
                LineColor = ScottPlot.Color.FromHex("#2563EB"),
                LineWidth = 1.2f,
                Label = FormatShortRub(item.TotalSpend)
            });

            tickGen.AddMajor(i, FormatMonthLabel(item.OrderYear, item.OrderMonth, item.MonthKey));
        }

        var barPlot = plot.Add.Bars(bars);
        barPlot.LegendText = "Сумма закупок";
        barPlot.ValueLabelStyle.FontName = "Segoe UI";
        barPlot.ValueLabelStyle.FontSize = 9.5f;
        barPlot.ValueLabelStyle.Bold = true;
        barPlot.ValueLabelStyle.ForeColor = ScottPlot.Color.FromHex("#1E293B");

        var line = plot.Add.Scatter(xs, ys);
        line.LegendText = "Динамика расходов";
        line.Color = ScottPlot.Color.FromHex("#1D4ED8");
        line.LineWidth = 2.5f;
        line.MarkerSize = 8f;
        line.MarkerShape = ScottPlot.MarkerShape.FilledCircle;
        line.MarkerFillColor = ScottPlot.Color.FromHex("#1D4ED8");
        line.MarkerLineColor = ScottPlot.Color.FromHex("#FFFFFF");
        line.MarkerLineWidth = 1.5f;

        plot.Axes.Bottom.TickGenerator = tickGen;
        plot.Axes.Bottom.TickLabelStyle.FontName = "Segoe UI";
        plot.Axes.Bottom.TickLabelStyle.FontSize = 9.5f;
        plot.Axes.Bottom.TickLabelStyle.Rotation = -20;
        plot.Axes.Bottom.TickLabelStyle.Alignment = ScottPlot.Alignment.MiddleRight;
        plot.Axes.Bottom.MinimumSize = 70;

        plot.Axes.Left.TickGenerator = new ScottPlot.TickGenerators.NumericAutomatic
        {
            LabelFormatter = v => v.ToString("N0", RuCulture)
        };
        plot.Axes.Left.TickLabelStyle.FontName = "Segoe UI";
        plot.Axes.Left.TickLabelStyle.FontSize = 9.5f;

        plot.Title(title);
        plot.XLabel("Месяц");
        plot.YLabel("Расходы, руб.");

        var legend = plot.ShowLegend(ScottPlot.Alignment.UpperRight);
        legend.FontName = "Segoe UI";
        legend.FontSize = 9.5f;

        var maxVal = ordered.Max(x => (double)x.TotalSpend);
        plot.Axes.SetLimits(-0.7, ordered.Count - 0.3, 0, Math.Max(maxVal * 1.24, 100));
    }

    public static void RenderStockByCategory(
        ScottPlot.Plot plot,
        IReadOnlyList<CategoryStockValueRow> rows)
    {
        ResetPlot(plot);

        const string title = "Структура стоимости складских запасов по категориям ТМЦ";

        var items = rows
            .Where(r => r.TotalStockValue > 0)
            .OrderByDescending(r => r.TotalStockValue)
            .ToList();

        if (items.Count == 0)
        {
            RenderEmptyState(plot, title, "На складе отсутствуют запасы с ненулевой стоимостью.");
            return;
        }

        var total = items.Sum(x => x.TotalStockValue);
        var slices = new List<ScottPlot.PieSlice>(items.Count);

        for (var i = 0; i < items.Count; i++)
        {
            var item = items[i];
            var pct = total > 0 ? (double)(item.TotalStockValue * 100m / total) : 0.0;
            slices.Add(new ScottPlot.PieSlice
            {
                Value = (double)item.TotalStockValue,
                FillColor = ScottPlot.Color.FromHex(PaletteHex[i % PaletteHex.Length]),
                Label = pct >= 4.5 ? $"{pct.ToString("F1", RuCulture)}%" : string.Empty,
                LegendText = $"{item.CategoryName} — {item.TotalStockValue.ToString("N0", RuCulture)} руб. ({pct.ToString("F1", RuCulture)}%)",
                LabelFontName = "Segoe UI",
                LabelFontSize = 10f,
                LabelBold = true,
                LabelFontColor = ScottPlot.Color.FromHex("#FFFFFF")
            });
        }

        var pie = plot.Add.Pie(slices);
        pie.ExplodeFraction = 0.04;
        pie.SliceLabelDistance = 0.65;

        // HideAxesAndGrid + явное сохранение заголовка, чтобы заголовок графика остался видимым.
        plot.HideAxesAndGrid();
        plot.Axes.Title.IsVisible = true;
        plot.Title(title);

        var legendPanel = plot.ShowLegend(ScottPlot.Edge.Right);
        legendPanel.Legend.FontName = "Segoe UI";
        legendPanel.Legend.FontSize = 10f;

        plot.Axes.AutoScale();
    }

    public static IReadOnlyList<string> ExportAllChartsToDirectory(
        string directoryPath,
        IReadOnlyList<SupplierProcurementReportRow> suppliers,
        IReadOnlyList<MonthlySpendReportRow> monthly,
        IReadOnlyList<CategoryStockValueRow> categories,
        string? periodLabel = null,
        int width = 1280,
        int height = 720)
    {
        if (string.IsNullOrWhiteSpace(directoryPath))
        {
            throw new ArgumentException("Укажите папку для сохранения графиков.", nameof(directoryPath));
        }

        Directory.CreateDirectory(directoryPath);

        var file1 = Path.Combine(directoryPath, "chart_01_supplier_procurement.png");
        var file2 = Path.Combine(directoryPath, "chart_02_monthly_spend.png");
        var file3 = Path.Combine(directoryPath, "chart_03_stock_by_category.png");

        using (var p1 = new ScottPlot.Plot())
        {
            RenderSupplierProcurement(p1, suppliers, periodLabel);
            p1.SavePng(file1, width, height);
        }

        using (var p2 = new ScottPlot.Plot())
        {
            RenderMonthlySpend(p2, monthly, periodLabel);
            p2.SavePng(file2, width, height);
        }

        using (var p3 = new ScottPlot.Plot())
        {
            RenderStockByCategory(p3, categories);
            p3.SavePng(file3, width, height);
        }

        return [file1, file2, file3];
    }

    private static void RenderEmptyState(ScottPlot.Plot plot, string title, string message)
    {
        plot.HideAxesAndGrid();
        plot.Axes.Title.IsVisible = true;
        plot.Title(title);

        var txt = plot.Add.Text(message, 0, 0);
        txt.LabelFontName = "Segoe UI";
        txt.LabelFontSize = 13f;
        txt.LabelAlignment = ScottPlot.Alignment.MiddleCenter;
        txt.LabelFontColor = ScottPlot.Color.FromHex("#64748B");

        plot.Axes.SetLimits(-1, 1, -1, 1);
    }

    private static string ShortenSupplierName(string name)
    {
        var cleaned = name
            .Replace("ООО «", string.Empty, StringComparison.Ordinal)
            .Replace("АО «", string.Empty, StringComparison.Ordinal)
            .Replace("ЗАО «", string.Empty, StringComparison.Ordinal)
            .Replace("»", string.Empty, StringComparison.Ordinal)
            .Trim();

        return cleaned.Length <= 22 ? cleaned : cleaned[..21] + "…";
    }

    private static string FormatMonthLabel(int year, int month, string fallback)
    {
        if (month is >= 1 and <= 12)
        {
            return $"{ShortMonthNames[month - 1]} {year}";
        }

        return fallback;
    }

    private static string FormatShortRub(decimal amount)
    {
        if (amount >= 1_000_000m)
        {
            return $"{(amount / 1_000_000m).ToString("N2", RuCulture)} млн";
        }

        if (amount >= 10_000m)
        {
            return $"{(amount / 1_000m).ToString("N1", RuCulture)} тыс.";
        }

        return amount.ToString("N0", RuCulture);
    }
}
