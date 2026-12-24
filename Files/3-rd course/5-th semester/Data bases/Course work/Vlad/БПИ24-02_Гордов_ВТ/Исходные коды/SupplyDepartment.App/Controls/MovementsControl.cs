using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Движение ТМЦ»: журнал операций прихода/расхода, фильтрация и ручное оформление операций.
/// </summary>
public sealed class MovementsControl : UserControl, ISectionView
{
    private readonly DbConnectionFactory _factory;
    private readonly MovementRepository _repo;
    private readonly MaterialRepository _materialRepo;
    private readonly User _currentUser;
    private readonly bool _canRecord;

    private readonly TextBox _txtSearch;
    private readonly ComboBox _cmbType;
    private readonly ComboBox _cmbMaterial;
    private readonly CheckBox _chkDateFrom;
    private readonly DateTimePicker _dtpFrom;
    private readonly CheckBox _chkDateTo;
    private readonly DateTimePicker _dtpTo;

    private readonly Button _btnIncome;
    private readonly Button _btnOutcome;
    private readonly Button _btnRefresh;
    private readonly Button _btnInvoice;
    private readonly Label _lblSummary;
    private readonly DataGridView _grid;

    private bool _isBinding;

    public MovementsControl(DbConnectionFactory factory, User currentUser)
    {
        _factory = factory;
        _repo = new MovementRepository(factory);
        _materialRepo = new MaterialRepository(factory);
        _currentUser = currentUser;
        _canRecord = RolePermissions.CanRecordMovements(currentUser.RoleCode);

        Dock = DockStyle.Fill;
        BackColor = UiHelper.CanvasBg;

        var filterPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 82,
            BackColor = Color.White,
            Padding = new Padding(12, 10, 12, 8),
            BorderStyle = BorderStyle.FixedSingle
        };

        var lblSearch = new Label { Text = "Поиск:", Location = new Point(12, 14), AutoSize = true };
        _txtSearch = new TextBox
        {
            Location = new Point(62, 11),
            Width = 245,
            PlaceholderText = "Накладная, материал, контрагент, примечание..."
        };
        _txtSearch.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                LoadMovements();
            }
        };

        var lblType = new Label { Text = "Тип:", Location = new Point(320, 14), AutoSize = true };
        _cmbType = new ComboBox
        {
            Location = new Point(358, 11),
            Width = 120,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbType.Items.AddRange(["Все", "Приход", "Расход"]);
        _cmbType.SelectedIndex = 0;
        _cmbType.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadMovements();
        };

        var lblMat = new Label { Text = "Материал:", Location = new Point(492, 14), AutoSize = true };
        _cmbMaterial = new ComboBox
        {
            Location = new Point(568, 11),
            Width = 285,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbMaterial.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadMovements();
        };

        _chkDateFrom = new CheckBox { Text = "С:", Location = new Point(12, 47), AutoSize = true };
        _dtpFrom = new DateTimePicker
        {
            Location = new Point(52, 44),
            Width = 120,
            Format = DateTimePickerFormat.Short,
            Value = new DateTime(DateTime.Today.Year, 1, 1),
            Enabled = false
        };
        _chkDateFrom.CheckedChanged += (_, _) => _dtpFrom.Enabled = _chkDateFrom.Checked;

        _chkDateTo = new CheckBox { Text = "По:", Location = new Point(185, 47), AutoSize = true };
        _dtpTo = new DateTimePicker
        {
            Location = new Point(232, 44),
            Width = 120,
            Format = DateTimePickerFormat.Short,
            Value = DateTime.Today,
            Enabled = false
        };
        _chkDateTo.CheckedChanged += (_, _) => _dtpTo.Enabled = _chkDateTo.Checked;

        var btnFind = UiHelper.CreateButton("Найти", UiHelper.PrimaryBlue, Color.White, 95, 28);
        btnFind.Location = new Point(368, 42);
        btnFind.Click += (_, _) => LoadMovements();

        var btnReset = UiHelper.CreateSecondaryButton("Сбросить", 95, 28);
        btnReset.Location = new Point(471, 42);
        btnReset.Click += (_, _) => ResetFilters();

        filterPanel.Controls.AddRange(
        [
            lblSearch, _txtSearch,
            lblType, _cmbType,
            lblMat, _cmbMaterial,
            _chkDateFrom, _dtpFrom,
            _chkDateTo, _dtpTo,
            btnFind, btnReset
        ]);

        var actionPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 46,
            Padding = new Padding(0, 8, 0, 6)
        };

        _btnIncome = UiHelper.CreateButton("Оформить приход", UiHelper.SuccessGreen, Color.White, 150);
        _btnIncome.Location = new Point(0, 7);
        _btnIncome.Visible = _canRecord;
        _btnIncome.Click += (_, _) => OpenMovementDialog("Приход");

        _btnOutcome = UiHelper.CreateButton("Оформить расход", UiHelper.WarningAmber, Color.White, 150);
        _btnOutcome.Location = new Point(158, 7);
        _btnOutcome.Visible = _canRecord;
        _btnOutcome.Click += (_, _) => OpenMovementDialog("Расход");

        _btnRefresh = UiHelper.CreateSecondaryButton("Обновить", 105);
        _btnRefresh.Location = new Point(_canRecord ? 316 : 0, 7);
        _btnRefresh.Click += (_, _) => RefreshData();

        _btnInvoice = UiHelper.CreateButton("Накладная", UiHelper.PrimaryBlue, Color.White, 120);
        _btnInvoice.Location = new Point(_btnRefresh.Left + 113, 7);
        _btnInvoice.Enabled = false;
        _btnInvoice.Click += (_, _) => OpenSelectedInvoice();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 440,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange([_btnIncome, _btnOutcome, _btnRefresh, _btnInvoice, _lblSummary]);

        _grid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_grid);
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.MovementDate), "Дата и время", 130, DataGridViewContentAlignment.MiddleCenter, "dd.MM.yyyy HH:mm");
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.MovementType), "Тип", 80, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.DocNumber), "Накладная", 130);
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.Sku), "Артикул", 100);
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.MaterialName), "Материал", 210);
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.Unit), "Ед.", 50, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.Quantity), "Кол-во", 85, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.UnitPrice), "Цена, руб.", 90, DataGridViewContentAlignment.MiddleRight, "N2");
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.LineAmount), "Сумма, руб.", 105, DataGridViewContentAlignment.MiddleRight, "N2");
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.CounterpartyName), "Контрагент", 160);
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.UserName), "Сотрудник", 140);
        UiHelper.AddColumn(_grid, nameof(StockMovementFullView.Notes), "Примечание", 180, fill: true);

        _grid.CellFormatting += Grid_CellFormatting;
        _grid.SelectionChanged += (_, _) => UpdateActionButtons();
        _grid.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0)
            {
                OpenSelectedInvoice();
            }
        };

        Controls.Add(_grid);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        LoadMaterialsFilter();
        LoadMovements();
    }

    public void RefreshData()
    {
        LoadMaterialsFilter();
        LoadMovements();
    }

    private void LoadMaterialsFilter()
    {
        try
        {
            _isBinding = true;
            var prevId = (_cmbMaterial.SelectedItem as ComboItem<int?>)?.Value;
            _cmbMaterial.Items.Clear();
            _cmbMaterial.Items.Add(new ComboItem<int?>(null, "Все материалы"));
            foreach (var m in _materialRepo.GetAllStock())
            {
                _cmbMaterial.Items.Add(new ComboItem<int?>(m.IdMaterial, $"{m.Sku} — {m.MaterialName}"));
            }
            _cmbMaterial.SelectedIndex = 0;

            if (prevId.HasValue)
            {
                for (var i = 0; i < _cmbMaterial.Items.Count; i++)
                {
                    if (((ComboItem<int?>)_cmbMaterial.Items[i]!).Value == prevId)
                    {
                        _cmbMaterial.SelectedIndex = i;
                        break;
                    }
                }
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки материалов");
        }
        finally
        {
            _isBinding = false;
        }
    }

    private void ResetFilters()
    {
        _isBinding = true;
        _txtSearch.Clear();
        _cmbType.SelectedIndex = 0;
        _cmbMaterial.SelectedIndex = 0;
        _chkDateFrom.Checked = false;
        _chkDateTo.Checked = false;
        _isBinding = false;
        LoadMovements();
    }

    private void LoadMovements()
    {
        try
        {
            var movementType = _cmbType.SelectedIndex > 0 ? _cmbType.SelectedItem?.ToString() : null;
            var idMaterial = (_cmbMaterial.SelectedItem as ComboItem<int?>)?.Value;
            DateTime? dateFrom = _chkDateFrom.Checked ? _dtpFrom.Value.Date : null;
            DateTime? dateTo = _chkDateTo.Checked ? _dtpTo.Value.Date : null;

            var list = _repo.GetAllFull(_txtSearch.Text, movementType, idMaterial, dateFrom, dateTo);
            _grid.DataSource = new SortableBindingList<StockMovementFullView>(list);

            var incomeSum = list.Where(m => m.MovementType == "Приход").Sum(m => m.LineAmount);
            var outcomeSum = list.Where(m => m.MovementType == "Расход").Sum(m => m.LineAmount);
            _lblSummary.Text = $"Операций: {list.Count}  |  Приход: {incomeSum:N2}  |  Расход: {outcomeSum:N2} руб.";
            UpdateActionButtons();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки журнала движения ТМЦ");
        }
    }

    private void UpdateActionButtons()
    {
        _btnInvoice.Enabled = _grid.CurrentRow?.DataBoundItem is StockMovementFullView;
    }

    private void OpenSelectedInvoice()
    {
        if (_grid.CurrentRow?.DataBoundItem is not StockMovementFullView mv)
        {
            return;
        }

        InvoiceLauncher.ShowInvoice(this, _factory, mv.DocNumber, mv.MovementType);
    }

    private void Grid_CellFormatting(object? sender, DataGridViewCellFormattingEventArgs e)
    {
        if (e.RowIndex < 0 || e.CellStyle is null)
        {
            return;
        }

        if (_grid.Columns[e.ColumnIndex].DataPropertyName == nameof(StockMovementFullView.MovementType) &&
            _grid.Rows[e.RowIndex].DataBoundItem is StockMovementFullView mv)
        {
            UiHelper.ApplyStatusCellStyle(e.CellStyle, mv.MovementType);
        }
    }

    private void OpenMovementDialog(string defaultType)
    {
        using var form = new MovementEditForm(_factory, _currentUser.IdUser, defaultType);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadMovements();
        }
    }
}
