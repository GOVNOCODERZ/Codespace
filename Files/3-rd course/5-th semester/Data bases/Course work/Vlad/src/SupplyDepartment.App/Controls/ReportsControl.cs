using System.Diagnostics;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Отчёты»: выбор из 4 отчётов, настройка параметров, предпросмотр с итогами и экспорт в HTML/CSV.
/// </summary>
public sealed class ReportsControl : UserControl, ISectionView
{
    private readonly ReportBuilderService _reportBuilder;
    private readonly SupplierRepository _supplierRepo;
    private readonly DepartmentRepository _departmentRepo;
    private readonly MaterialRepository _materialRepo;
    private readonly User _currentUser;

    private readonly ComboBox _cmbReportType;
    private readonly CheckBox _chkDateFrom;
    private readonly DateTimePicker _dtpFrom;
    private readonly CheckBox _chkDateTo;
    private readonly DateTimePicker _dtpTo;

    private readonly Label _lblSupplier;
    private readonly ComboBox _cmbSupplier;
    private readonly Label _lblCategory;
    private readonly ComboBox _cmbCategory;
    private readonly CheckBox _chkOnlyDeficit;
    private readonly Label _lblDepartment;
    private readonly ComboBox _cmbDepartment;
    private readonly Label _lblStatus;
    private readonly ComboBox _cmbStatus;

    private readonly Button _btnGenerate;
    private readonly Button _btnReset;
    private readonly Button _btnExportHtml;
    private readonly Button _btnExportCsv;
    private readonly Label _lblSummary;
    private readonly DataGridView _grid;

    private ReportDocument? _currentDocument;
    private bool _isBinding;

    public ReportsControl(DbConnectionFactory factory, User currentUser)
    {
        _reportBuilder = new ReportBuilderService(factory);
        _supplierRepo = new SupplierRepository(factory);
        _departmentRepo = new DepartmentRepository(factory);
        _materialRepo = new MaterialRepository(factory);
        _currentUser = currentUser;

        Dock = DockStyle.Fill;
        BackColor = UiHelper.CanvasBg;

        var filterPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 92,
            BackColor = Color.White,
            Padding = new Padding(12, 10, 12, 8),
            BorderStyle = BorderStyle.FixedSingle
        };

        var lblReport = new Label { Text = "Тип отчёта:", Location = new Point(12, 14), AutoSize = true };
        _cmbReportType = new ComboBox
        {
            Location = new Point(98, 11),
            Width = 370,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbReportType.Items.AddRange(
        [
            new ComboItem<ReportType>(ReportType.SupplierProcurement, "1. Закупки по поставщикам за период"),
            new ComboItem<ReportType>(ReportType.StockAndDeficit, "2. Ведомость складских остатков и дефицитных позиций"),
            new ComboItem<ReportType>(ReportType.RequestExecution, "3. Исполнение заявок подразделений"),
            new ComboItem<ReportType>(ReportType.MaterialTurnover, "4. Оборотная ведомость движения ТМЦ за период")
        ]);
        _cmbReportType.SelectedIndex = currentUser.RoleCode == RoleCodes.Storekeeper ? 1 : 0;
        _cmbReportType.SelectedIndexChanged += (_, _) =>
        {
            if (_isBinding) return;
            UpdateParameterVisibility();
            BuildAndShowReport();
        };

        _chkDateFrom = new CheckBox { Text = "С:", Location = new Point(488, 13), AutoSize = true };
        _dtpFrom = new DateTimePicker
        {
            Location = new Point(528, 11),
            Width = 120,
            Format = DateTimePickerFormat.Short,
            Value = new DateTime(DateTime.Today.Year, 1, 1),
            Enabled = false
        };
        _chkDateFrom.CheckedChanged += (_, _) => _dtpFrom.Enabled = _chkDateFrom.Checked && _chkDateFrom.Enabled;

        _chkDateTo = new CheckBox { Text = "По:", Location = new Point(662, 13), AutoSize = true };
        _dtpTo = new DateTimePicker
        {
            Location = new Point(708, 11),
            Width = 120,
            Format = DateTimePickerFormat.Short,
            Value = DateTime.Today,
            Enabled = false
        };
        _chkDateTo.CheckedChanged += (_, _) => _dtpTo.Enabled = _chkDateTo.Checked && _chkDateTo.Enabled;

        _lblSupplier = new Label { Text = "Поставщик:", Location = new Point(12, 51), AutoSize = true };
        _cmbSupplier = new ComboBox
        {
            Location = new Point(98, 48),
            Width = 370,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbSupplier.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) BuildAndShowReport();
        };

        _lblCategory = new Label { Text = "Категория:", Location = new Point(12, 51), AutoSize = true };
        _cmbCategory = new ComboBox
        {
            Location = new Point(98, 48),
            Width = 260,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbCategory.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) BuildAndShowReport();
        };

        _chkOnlyDeficit = new CheckBox
        {
            Text = "Только дефицитные позиции",
            Location = new Point(374, 50),
            AutoSize = true
        };
        _chkOnlyDeficit.CheckedChanged += (_, _) =>
        {
            if (!_isBinding) BuildAndShowReport();
        };

        _lblDepartment = new Label { Text = "Подразделение:", Location = new Point(12, 51), AutoSize = true };
        _cmbDepartment = new ComboBox
        {
            Location = new Point(124, 48),
            Width = 250,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbDepartment.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) BuildAndShowReport();
        };

        _lblStatus = new Label { Text = "Статус:", Location = new Point(388, 51), AutoSize = true };
        _cmbStatus = new ComboBox
        {
            Location = new Point(444, 48),
            Width = 150,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbStatus.Items.AddRange(["Все", "Новая", "Согласована", "В закупке", "Выполнена", "Отклонена"]);
        _cmbStatus.SelectedIndex = 0;
        _cmbStatus.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) BuildAndShowReport();
        };

        _btnGenerate = UiHelper.CreateButton("Сформировать", UiHelper.PrimaryBlue, Color.White, 125, 29);
        _btnGenerate.Location = new Point(612, 46);
        _btnGenerate.Click += (_, _) => BuildAndShowReport();

        _btnReset = UiHelper.CreateSecondaryButton("Сбросить", 95, 29);
        _btnReset.Location = new Point(745, 46);
        _btnReset.Click += (_, _) => ResetFilters();

        filterPanel.Controls.AddRange(
        [
            lblReport, _cmbReportType,
            _chkDateFrom, _dtpFrom, _chkDateTo, _dtpTo,
            _lblSupplier, _cmbSupplier,
            _lblCategory, _cmbCategory, _chkOnlyDeficit,
            _lblDepartment, _cmbDepartment, _lblStatus, _cmbStatus,
            _btnGenerate, _btnReset
        ]);

        var actionPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 46,
            Padding = new Padding(0, 8, 0, 6)
        };

        _btnExportHtml = UiHelper.CreateButton("Экспорт в HTML (печать/PDF)", UiHelper.PrimaryBlue, Color.White, 220);
        _btnExportHtml.Location = new Point(0, 7);
        _btnExportHtml.Click += (_, _) => ExportHtml();

        _btnExportCsv = UiHelper.CreateButton("Экспорт в CSV (Excel)", UiHelper.SuccessGreen, Color.White, 185);
        _btnExportCsv.Location = new Point(228, 7);
        _btnExportCsv.Click += (_, _) => ExportCsv();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 540,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange([_btnExportHtml, _btnExportCsv, _lblSummary]);

        _grid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_grid);

        Controls.Add(_grid);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        LoadLookupFilters();
        UpdateParameterVisibility();
        BuildAndShowReport();
    }

    public void RefreshData()
    {
        LoadLookupFilters();
        BuildAndShowReport();
    }

    private ReportType SelectedReportType =>
        (_cmbReportType.SelectedItem as ComboItem<ReportType>)?.Value ?? ReportType.SupplierProcurement;

    private void LoadLookupFilters()
    {
        try
        {
            _isBinding = true;

            var prevSup = (_cmbSupplier.SelectedItem as ComboItem<int?>)?.Value;
            _cmbSupplier.Items.Clear();
            _cmbSupplier.Items.Add(new ComboItem<int?>(null, "Все поставщики"));
            foreach (var s in _supplierRepo.GetAll())
            {
                _cmbSupplier.Items.Add(new ComboItem<int?>(s.IdSupplier, s.SupplierName));
            }
            SelectComboValue(_cmbSupplier, prevSup);

            var prevCat = (_cmbCategory.SelectedItem as ComboItem<int?>)?.Value;
            _cmbCategory.Items.Clear();
            _cmbCategory.Items.Add(new ComboItem<int?>(null, "Все категории"));
            foreach (var c in _materialRepo.GetCategories())
            {
                _cmbCategory.Items.Add(new ComboItem<int?>(c.IdCategory, c.CategoryName));
            }
            SelectComboValue(_cmbCategory, prevCat);

            var prevDept = (_cmbDepartment.SelectedItem as ComboItem<int?>)?.Value;
            _cmbDepartment.Items.Clear();
            _cmbDepartment.Items.Add(new ComboItem<int?>(null, "Все подразделения"));
            foreach (var d in _departmentRepo.GetAll())
            {
                _cmbDepartment.Items.Add(new ComboItem<int?>(d.IdDepartment, d.DeptName));
            }
            SelectComboValue(_cmbDepartment, prevDept);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки справочников для отчётов");
        }
        finally
        {
            _isBinding = false;
        }
    }

    private void UpdateParameterVisibility()
    {
        var type = SelectedReportType;
        var useDates = type != ReportType.StockAndDeficit;

        _chkDateFrom.Enabled = useDates;
        _dtpFrom.Enabled = useDates && _chkDateFrom.Checked;
        _chkDateTo.Enabled = useDates;
        _dtpTo.Enabled = useDates && _chkDateTo.Checked;

        _lblSupplier.Visible = type == ReportType.SupplierProcurement;
        _cmbSupplier.Visible = type == ReportType.SupplierProcurement;

        _lblCategory.Visible = type is ReportType.StockAndDeficit or ReportType.MaterialTurnover;
        _cmbCategory.Visible = type is ReportType.StockAndDeficit or ReportType.MaterialTurnover;

        _chkOnlyDeficit.Visible = type == ReportType.StockAndDeficit;

        _lblDepartment.Visible = type == ReportType.RequestExecution;
        _cmbDepartment.Visible = type == ReportType.RequestExecution;
        _lblStatus.Visible = type == ReportType.RequestExecution;
        _cmbStatus.Visible = type == ReportType.RequestExecution;
    }

    private void ResetFilters()
    {
        _isBinding = true;
        _chkDateFrom.Checked = false;
        _chkDateTo.Checked = false;
        _dtpFrom.Value = new DateTime(DateTime.Today.Year, 1, 1);
        _dtpTo.Value = DateTime.Today;
        if (_cmbSupplier.Items.Count > 0) _cmbSupplier.SelectedIndex = 0;
        if (_cmbCategory.Items.Count > 0) _cmbCategory.SelectedIndex = 0;
        if (_cmbDepartment.Items.Count > 0) _cmbDepartment.SelectedIndex = 0;
        if (_cmbStatus.Items.Count > 0) _cmbStatus.SelectedIndex = 0;
        _chkOnlyDeficit.Checked = false;
        _isBinding = false;

        UpdateParameterVisibility();
        BuildAndShowReport();
    }

    private void BuildAndShowReport()
    {
        try
        {
            DateTime? dateFrom = _chkDateFrom.Enabled && _chkDateFrom.Checked ? _dtpFrom.Value.Date : null;
            DateTime? dateTo = _chkDateTo.Enabled && _chkDateTo.Checked ? _dtpTo.Value.Date : null;

            if (dateFrom.HasValue && dateTo.HasValue && dateFrom.Value > dateTo.Value)
            {
                MessageBox.Show(
                    this,
                    "Начальная дата периода не может быть больше конечной даты.",
                    "Параметры отчёта",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Warning);
                return;
            }

            var author = _currentUser.FullName;
            var supItem = _cmbSupplier.SelectedItem as ComboItem<int?>;
            var catItem = _cmbCategory.SelectedItem as ComboItem<int?>;
            var deptItem = _cmbDepartment.SelectedItem as ComboItem<int?>;
            var status = _cmbStatus.SelectedIndex > 0 ? _cmbStatus.SelectedItem?.ToString() : null;

            _currentDocument = SelectedReportType switch
            {
                ReportType.SupplierProcurement => _reportBuilder.BuildSupplierProcurementReport(
                    dateFrom,
                    dateTo,
                    supItem?.Value,
                    supItem?.Value.HasValue == true ? supItem.Text : null,
                    author),
                ReportType.StockAndDeficit => _reportBuilder.BuildStockAndDeficitReport(
                    catItem?.Value,
                    catItem?.Value.HasValue == true ? catItem.Text : null,
                    _chkOnlyDeficit.Checked,
                    author),
                ReportType.RequestExecution => _reportBuilder.BuildRequestExecutionReport(
                    dateFrom,
                    dateTo,
                    deptItem?.Value,
                    deptItem?.Value.HasValue == true ? deptItem.Text : null,
                    status,
                    author),
                ReportType.MaterialTurnover => _reportBuilder.BuildMaterialTurnoverReport(
                    dateFrom,
                    dateTo,
                    catItem?.Value,
                    catItem?.Value.HasValue == true ? catItem.Text : null,
                    author),
                _ => throw new ArgumentOutOfRangeException()
            };

            RenderDocumentToGrid(_currentDocument);
            _lblSummary.Text = _currentDocument.SummaryText;
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка формирования отчёта");
        }
    }

    private void RenderDocumentToGrid(ReportDocument doc)
    {
        _grid.SuspendLayout();
        try
        {
            _grid.DataSource = null;
            _grid.Rows.Clear();
            _grid.Columns.Clear();

            foreach (var colDef in doc.Columns)
            {
                var alignment = colDef.IsNumeric
                    ? DataGridViewContentAlignment.MiddleRight
                    : colDef.IsCenter
                        ? DataGridViewContentAlignment.MiddleCenter
                        : DataGridViewContentAlignment.MiddleLeft;

                var col = new DataGridViewTextBoxColumn
                {
                    Name = colDef.Key,
                    HeaderText = colDef.Header,
                    Width = colDef.Width,
                    MinimumWidth = Math.Min(colDef.Width, 55),
                    SortMode = DataGridViewColumnSortMode.NotSortable,
                    AutoSizeMode = colDef.Fill ? DataGridViewAutoSizeColumnMode.Fill : DataGridViewAutoSizeColumnMode.None,
                    DefaultCellStyle = new DataGridViewCellStyle { Alignment = alignment }
                };
                _grid.Columns.Add(col);
            }

            for (var i = 0; i < doc.Rows.Count; i++)
            {
                var rowIndex = _grid.Rows.Add(doc.Rows[i]);
                if (i < doc.HighlightWarningRows.Count && doc.HighlightWarningRows[i])
                {
                    var row = _grid.Rows[rowIndex];
                    row.DefaultCellStyle.BackColor = UiHelper.DeficitCriticalBack;
                    row.DefaultCellStyle.ForeColor = UiHelper.DeficitCriticalFore;
                    row.DefaultCellStyle.Font = new Font(_grid.Font, FontStyle.Bold);
                }
            }

            if (doc.TotalsRow.Length > 0)
            {
                var totalsIndex = _grid.Rows.Add(doc.TotalsRow);
                var totalsRow = _grid.Rows[totalsIndex];
                totalsRow.DefaultCellStyle.BackColor = Color.FromArgb(226, 232, 240);
                totalsRow.DefaultCellStyle.ForeColor = UiHelper.DarkSlate;
                totalsRow.DefaultCellStyle.SelectionBackColor = Color.FromArgb(203, 213, 225);
                totalsRow.DefaultCellStyle.SelectionForeColor = UiHelper.DarkSlate;
                totalsRow.DefaultCellStyle.Font = new Font(_grid.Font, FontStyle.Bold);
            }
        }
        finally
        {
            _grid.ResumeLayout();
        }
    }

    private void ExportHtml()
    {
        if (_currentDocument is null)
        {
            MessageBox.Show(this, "Сначала сформируйте отчёт.", "Экспорт", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        using var dlg = new SaveFileDialog
        {
            Filter = "HTML-документ (*.html)|*.html",
            DefaultExt = "html",
            FileName = $"{_currentDocument.SuggestedFileBaseName}_{DateTime.Now:yyyy-MM-dd}.html",
            Title = "Сохранить отчёт в HTML (для печати / PDF)"
        };

        if (dlg.ShowDialog(this) != DialogResult.OK)
        {
            return;
        }

        try
        {
            ReportExportService.ExportToHtml(_currentDocument, dlg.FileName);
            try
            {
                Process.Start(new ProcessStartInfo(dlg.FileName) { UseShellExecute = true });
            }
            catch (Exception openEx)
            {
                MessageBox.Show(
                    this,
                    $"HTML-отчёт сохранён:\n{dlg.FileName}\n\nНе удалось автоматически открыть браузер: {openEx.Message}",
                    "Экспорт в HTML",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Information);
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка экспорта в HTML");
        }
    }

    private void ExportCsv()
    {
        if (_currentDocument is null)
        {
            MessageBox.Show(this, "Сначала сформируйте отчёт.", "Экспорт", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        using var dlg = new SaveFileDialog
        {
            Filter = "CSV (разделитель — точка с запятой) (*.csv)|*.csv",
            DefaultExt = "csv",
            FileName = $"{_currentDocument.SuggestedFileBaseName}_{DateTime.Now:yyyy-MM-dd}.csv",
            Title = "Экспорт отчёта в CSV (Excel)"
        };

        if (dlg.ShowDialog(this) != DialogResult.OK)
        {
            return;
        }

        try
        {
            ReportExportService.ExportToCsv(_currentDocument, dlg.FileName);
            MessageBox.Show(
                this,
                $"Отчёт успешно экспортирован в CSV (UTF-8 BOM, разделитель ';'):\n{dlg.FileName}",
                "Экспорт завершён",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка экспорта в CSV");
        }
    }

    private static void SelectComboValue(ComboBox combo, int? value)
    {
        if (combo.Items.Count == 0)
        {
            return;
        }

        combo.SelectedIndex = 0;
        if (!value.HasValue)
        {
            return;
        }

        for (var i = 0; i < combo.Items.Count; i++)
        {
            if (combo.Items[i] is ComboItem<int?> item && item.Value == value)
            {
                combo.SelectedIndex = i;
                return;
            }
        }
    }
}
