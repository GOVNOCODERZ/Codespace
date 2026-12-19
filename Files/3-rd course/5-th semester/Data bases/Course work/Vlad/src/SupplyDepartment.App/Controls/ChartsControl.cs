using System.Globalization;
using ScottPlot.WinForms;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Аналитика и графики»: 3 интерактивных графика ScottPlot.WinForms и экспорт в PNG.
/// </summary>
public sealed class ChartsControl : UserControl, ISectionView
{
    private static readonly CultureInfo RuCulture = CultureInfo.GetCultureInfo("ru-RU");

    private readonly ReportRepository _reportRepo;

    private readonly CheckBox _chkDateFrom;
    private readonly DateTimePicker _dtpFrom;
    private readonly CheckBox _chkDateTo;
    private readonly DateTimePicker _dtpTo;
    private readonly Button _btnRefresh;
    private readonly Button _btnReset;
    private readonly Button _btnSavePng;
    private readonly Button _btnSaveAllPng;
    private readonly Label _lblSummary;

    private readonly TabControl _tabs;
    private readonly FormsPlot _plotSuppliers;
    private readonly FormsPlot _plotMonthly;
    private readonly FormsPlot _plotCategories;

    private List<SupplierProcurementReportRow> _suppliersData = [];
    private List<MonthlySpendReportRow> _monthlyData = [];
    private List<CategoryStockValueRow> _categoriesData = [];
    private string _currentPeriodLabel = "Весь период";

    public ChartsControl(DbConnectionFactory factory, User currentUser)
    {
        _ = currentUser;
        _reportRepo = new ReportRepository(factory);

        Dock = DockStyle.Fill;
        BackColor = UiHelper.CanvasBg;

        var filterPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 54,
            BackColor = Color.White,
            Padding = new Padding(12, 10, 12, 10),
            BorderStyle = BorderStyle.FixedSingle
        };

        var lblPeriod = new Label { Text = "Период анализа:", Location = new Point(12, 15), AutoSize = true };

        _chkDateFrom = new CheckBox { Text = "С:", Location = new Point(128, 14), AutoSize = true };
        _dtpFrom = new DateTimePicker
        {
            Location = new Point(168, 11),
            Width = 120,
            Format = DateTimePickerFormat.Short,
            Value = new DateTime(DateTime.Today.Year, 1, 1),
            Enabled = false
        };
        _chkDateFrom.CheckedChanged += (_, _) => _dtpFrom.Enabled = _chkDateFrom.Checked;

        _chkDateTo = new CheckBox { Text = "По:", Location = new Point(304, 14), AutoSize = true };
        _dtpTo = new DateTimePicker
        {
            Location = new Point(350, 11),
            Width = 120,
            Format = DateTimePickerFormat.Short,
            Value = DateTime.Today,
            Enabled = false
        };
        _chkDateTo.CheckedChanged += (_, _) => _dtpTo.Enabled = _chkDateTo.Checked;

        _btnRefresh = UiHelper.CreateButton("Обновить графики", UiHelper.PrimaryBlue, Color.White, 150, 29);
        _btnRefresh.Location = new Point(488, 10);
        _btnRefresh.Click += (_, _) => LoadCharts();

        _btnReset = UiHelper.CreateSecondaryButton("Весь период", 110, 29);
        _btnReset.Location = new Point(646, 10);
        _btnReset.Click += (_, _) =>
        {
            _chkDateFrom.Checked = false;
            _chkDateTo.Checked = false;
            _dtpFrom.Value = new DateTime(DateTime.Today.Year, 1, 1);
            _dtpTo.Value = DateTime.Today;
            LoadCharts();
        };

        filterPanel.Controls.AddRange(
        [
            lblPeriod, _chkDateFrom, _dtpFrom, _chkDateTo, _dtpTo, _btnRefresh, _btnReset
        ]);

        var actionPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 46,
            Padding = new Padding(0, 8, 0, 6)
        };

        _btnSavePng = UiHelper.CreateButton("Сохранить график в PNG", UiHelper.PrimaryBlue, Color.White, 190);
        _btnSavePng.Location = new Point(0, 7);
        _btnSavePng.Click += (_, _) => SaveCurrentChartPng();

        _btnSaveAllPng = UiHelper.CreateButton("Сохранить все 3 графика в папку", UiHelper.SuccessGreen, Color.White, 235);
        _btnSaveAllPng.Location = new Point(198, 7);
        _btnSaveAllPng.Click += (_, _) => SaveAllChartsToFolder();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 520,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange([_btnSavePng, _btnSaveAllPng, _lblSummary]);

        _tabs = new TabControl
        {
            Dock = DockStyle.Fill,
            Font = new Font("Segoe UI", 9.5f)
        };

        _plotSuppliers = new FormsPlot { Dock = DockStyle.Fill };
        _plotMonthly = new FormsPlot { Dock = DockStyle.Fill };
        _plotCategories = new FormsPlot { Dock = DockStyle.Fill };

        var tab1 = new TabPage("1. Закупки по поставщикам") { BackColor = Color.White, Padding = new Padding(6) };
        tab1.Controls.Add(_plotSuppliers);

        var tab2 = new TabPage("2. Динамика по месяцам") { BackColor = Color.White, Padding = new Padding(6) };
        tab2.Controls.Add(_plotMonthly);

        var tab3 = new TabPage("3. Запасы по категориям") { BackColor = Color.White, Padding = new Padding(6) };
        tab3.Controls.Add(_plotCategories);

        _tabs.TabPages.AddRange([tab1, tab2, tab3]);

        Controls.Add(_tabs);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        LoadCharts();
    }

    public void RefreshData() => LoadCharts();

    private void LoadCharts()
    {
        try
        {
            DateTime? dateFrom = _chkDateFrom.Checked ? _dtpFrom.Value.Date : null;
            DateTime? dateTo = _chkDateTo.Checked ? _dtpTo.Value.Date : null;

            if (dateFrom.HasValue && dateTo.HasValue && dateFrom.Value > dateTo.Value)
            {
                MessageBox.Show(
                    this,
                    "Начальная дата периода не может быть больше конечной даты.",
                    "Параметры графиков",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Warning);
                return;
            }

            _currentPeriodLabel = FormatPeriod(dateFrom, dateTo);
            _suppliersData = _reportRepo.GetSupplierProcurement(dateFrom, dateTo);
            _monthlyData = _reportRepo.GetMonthlySpend(dateFrom, dateTo);
            _categoriesData = _reportRepo.GetStockValueByCategory();

            var periodArg = dateFrom.HasValue || dateTo.HasValue ? _currentPeriodLabel : null;

            ChartBuilderService.RenderSupplierProcurement(_plotSuppliers.Plot, _suppliersData, periodArg);
            _plotSuppliers.Refresh();

            ChartBuilderService.RenderMonthlySpend(_plotMonthly.Plot, _monthlyData, periodArg);
            _plotMonthly.Refresh();

            ChartBuilderService.RenderStockByCategory(_plotCategories.Plot, _categoriesData);
            _plotCategories.Refresh();

            var totalProcurement = _suppliersData.Sum(x => x.TotalProcurementAmount);
            var totalStockValue = _categoriesData.Sum(x => x.TotalStockValue);
            _lblSummary.Text =
                $"Закупки: {totalProcurement.ToString("N0", RuCulture)} руб.  |  Месяцев: {_monthlyData.Count}  |  Запасы: {totalStockValue.ToString("N0", RuCulture)} руб.";
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка построения графиков");
        }
    }

    private void SaveCurrentChartPng()
    {
        var (plotControl, defaultFileName) = _tabs.SelectedIndex switch
        {
            0 => (_plotSuppliers, "chart_01_supplier_procurement.png"),
            1 => (_plotMonthly, "chart_02_monthly_spend.png"),
            _ => (_plotCategories, "chart_03_stock_by_category.png")
        };

        using var dlg = new SaveFileDialog
        {
            Filter = "Изображение PNG (*.png)|*.png",
            DefaultExt = "png",
            FileName = defaultFileName,
            Title = "Сохранить текущий график в PNG"
        };

        if (dlg.ShowDialog(this) != DialogResult.OK)
        {
            return;
        }

        try
        {
            plotControl.Plot.SavePng(dlg.FileName, 1280, 720);
            MessageBox.Show(
                this,
                $"График успешно сохранён:\n{dlg.FileName}",
                "Сохранение графика",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка сохранения графика в PNG");
        }
    }

    private void SaveAllChartsToFolder()
    {
        using var dlg = new FolderBrowserDialog
        {
            Description = "Выберите папку для сохранения всех 3 графиков в PNG (1280×720)",
            UseDescriptionForTitle = true
        };

        if (dlg.ShowDialog(this) != DialogResult.OK || string.IsNullOrWhiteSpace(dlg.SelectedPath))
        {
            return;
        }

        try
        {
            var periodArg = _chkDateFrom.Checked || _chkDateTo.Checked ? _currentPeriodLabel : null;
            var files = ChartBuilderService.ExportAllChartsToDirectory(
                dlg.SelectedPath,
                _suppliersData,
                _monthlyData,
                _categoriesData,
                periodArg);

            MessageBox.Show(
                this,
                "Сохранены 3 графика (1280×720 PNG):\n" + string.Join("\n", files.Select(Path.GetFileName)),
                "Экспорт графиков завершён",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка пакетного сохранения графиков");
        }
    }

    private static string FormatPeriod(DateTime? dateFrom, DateTime? dateTo)
    {
        if (!dateFrom.HasValue && !dateTo.HasValue)
        {
            return "Весь период";
        }

        if (dateFrom.HasValue && dateTo.HasValue)
        {
            return $"{dateFrom.Value:dd.MM.yyyy} – {dateTo.Value:dd.MM.yyyy}";
        }

        return dateFrom.HasValue
            ? $"с {dateFrom.Value:dd.MM.yyyy}"
            : $"по {dateTo!.Value:dd.MM.yyyy}";
    }
}
