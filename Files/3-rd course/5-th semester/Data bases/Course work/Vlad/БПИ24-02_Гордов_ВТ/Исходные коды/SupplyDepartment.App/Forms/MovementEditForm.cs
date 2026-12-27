using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог ручного оформления прихода или расхода ТМЦ на складе.
/// </summary>
public sealed class MovementEditForm : Form
{
    private readonly DbConnectionFactory _factory;
    private readonly MovementRepository _movementRepo;
    private readonly MaterialRepository _materialRepo;
    private readonly DepartmentRepository _deptRepo;
    private readonly int _idUser;

    private readonly ComboBox _cmbType;
    private readonly TextBox _txtDocNumber;
    private readonly DateTimePicker _dtpDate;
    private readonly ComboBox _cmbMaterial;
    private readonly Label _lblStockHint;
    private readonly NumericUpDown _numQty;
    private readonly NumericUpDown _numPrice;
    private readonly ComboBox _cmbDepartment;
    private readonly TextBox _txtNotes;
    private readonly CheckBox _chkOpenInvoice;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    private Dictionary<int, MaterialStockView> _materialsById = [];
    private bool _isLoadingLookups;

    public MovementEditForm(DbConnectionFactory factory, int idUser, string defaultType = "Приход")
    {
        _factory = factory;
        _movementRepo = new MovementRepository(factory);
        _materialRepo = new MaterialRepository(factory);
        _deptRepo = new DepartmentRepository(factory);
        _idUser = idUser;

        Text = defaultType == "Расход" ? "Оформление расхода / списания ТМЦ" : "Оформление прихода ТМЦ";
        Size = new Size(540, 506);
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        Font = new Font("Segoe UI", 9.5f);
        BackColor = Color.White;

        var layout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 2,
            Padding = new Padding(18)
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 165));
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));

        _cmbType = new ComboBox { Dock = DockStyle.Fill, DropDownStyle = ComboBoxStyle.DropDownList };
        _cmbType.Items.AddRange(["Приход", "Расход"]);
        _cmbType.SelectedItem = defaultType == "Расход" ? "Расход" : "Приход";
        _cmbType.SelectedIndexChanged += (_, _) =>
        {
            if (!_isLoadingLookups)
            {
                OnTypeChanged();
            }
        };

        _txtDocNumber = new TextBox { Dock = DockStyle.Fill, MaxLength = 40 };
        _dtpDate = new DateTimePicker
        {
            Dock = DockStyle.Fill,
            Format = DateTimePickerFormat.Custom,
            CustomFormat = "dd.MM.yyyy HH:mm",
            Value = DateTime.Now
        };

        _cmbMaterial = new ComboBox { Dock = DockStyle.Fill, DropDownStyle = ComboBoxStyle.DropDownList };
        _cmbMaterial.SelectedIndexChanged += (_, _) =>
        {
            if (!_isLoadingLookups)
            {
                UpdateMaterialHint();
            }
        };

        _lblStockHint = new Label
        {
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = UiHelper.PrimaryBlue,
            Font = new Font("Segoe UI", 8.75f, FontStyle.Bold)
        };

        // Не ограничиваем Maximum остатком, чтобы триггер БД tr_stock_movements_bi мог показать ошибку нехватки остатка.
        _numQty = new NumericUpDown
        {
            Dock = DockStyle.Fill,
            DecimalPlaces = 3,
            Minimum = 0.001m,
            Maximum = 999999999m,
            Value = 1m
        };

        _numPrice = new NumericUpDown
        {
            Dock = DockStyle.Fill,
            DecimalPlaces = 2,
            Minimum = 0m,
            Maximum = 999999999m,
            Value = 0m
        };

        _cmbDepartment = new ComboBox { Dock = DockStyle.Fill, DropDownStyle = ComboBoxStyle.DropDownList };

        _txtNotes = new TextBox
        {
            Dock = DockStyle.Fill,
            Multiline = true,
            Height = 62,
            MaxLength = 255,
            ScrollBars = ScrollBars.Vertical
        };

        _chkOpenInvoice = new CheckBox
        {
            Text = "Открыть накладную после проведения",
            Dock = DockStyle.Fill,
            Checked = true
        };

        AddRow(layout, 0, "Тип операции *:", _cmbType);
        AddRow(layout, 1, "Номер накладной *:", _txtDocNumber);
        AddRow(layout, 2, "Дата и время *:", _dtpDate);
        AddRow(layout, 3, "Материал *:", _cmbMaterial);
        AddRow(layout, 4, "Справка по остатку:", _lblStockHint, 28);
        AddRow(layout, 5, "Количество *:", _numQty);
        AddRow(layout, 6, "Цена за ед., руб.:", _numPrice);
        AddRow(layout, 7, "Подразделение:", _cmbDepartment);
        AddRow(layout, 8, "Примечание:", _txtNotes, 68);
        AddRow(layout, 9, string.Empty, _chkOpenInvoice, 30);

        var buttonsPanel = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 52,
            FlowDirection = FlowDirection.RightToLeft,
            Padding = new Padding(18, 8, 18, 10),
            BackColor = UiHelper.CanvasBg
        };

        _btnCancel = UiHelper.CreateSecondaryButton("Отмена", 110);
        _btnCancel.DialogResult = DialogResult.Cancel;

        _btnSave = UiHelper.CreateButton("Провести операцию", UiHelper.PrimaryBlue, Color.White, 165);
        _btnSave.Click += BtnSave_Click;

        buttonsPanel.Controls.Add(_btnCancel);
        buttonsPanel.Controls.Add(_btnSave);

        Controls.Add(layout);
        Controls.Add(buttonsPanel);

        AcceptButton = _btnSave;
        CancelButton = _btnCancel;

        LoadLookups();
    }

    private void LoadLookups()
    {
        _isLoadingLookups = true;
        try
        {
            var materials = _materialRepo.GetAllStock();
            _materialsById = materials.ToDictionary(m => m.IdMaterial);
            _cmbMaterial.Items.Clear();
            foreach (var m in materials)
            {
                _cmbMaterial.Items.Add(new ComboItem<int>(m.IdMaterial, $"{m.Sku} — {m.MaterialName} ({m.Unit})"));
            }
            if (_cmbMaterial.Items.Count > 0)
            {
                _cmbMaterial.SelectedIndex = 0;
            }

            _cmbDepartment.Items.Clear();
            _cmbDepartment.Items.Add(new ComboItem<int?>(null, "— Не указано (складская операция) —"));
            foreach (var d in _deptRepo.GetAll())
            {
                _cmbDepartment.Items.Add(new ComboItem<int?>(d.IdDepartment, d.DeptName));
            }
            _cmbDepartment.SelectedIndex = 0;
        }
        finally
        {
            _isLoadingLookups = false;
        }

        OnTypeChanged();
        UpdateMaterialHint();
    }

    private void OnTypeChanged()
    {
        var type = _cmbType.SelectedItem?.ToString() ?? "Приход";
        _txtDocNumber.Text = _movementRepo.GenerateNextDocNumber(type);
        _cmbDepartment.Enabled = type == "Расход";
        if (type == "Приход" && _cmbDepartment.Items.Count > 0)
        {
            _cmbDepartment.SelectedIndex = 0;
        }
    }

    private void UpdateMaterialHint()
    {
        if (_cmbMaterial.SelectedItem is ComboItem<int> selected &&
            _materialsById.TryGetValue(selected.Value, out var mat))
        {
            _lblStockHint.Text = $"Текущий остаток: {mat.CurrentStock:N3} {mat.Unit}  |  Мин.: {mat.MinStock:N3}";
            _lblStockHint.ForeColor = mat.IsDeficit ? UiHelper.DeficitCriticalFore : UiHelper.PrimaryBlue;
            UiHelper.SetNumericValue(_numPrice, mat.UnitPrice);
        }
    }

    private void BtnSave_Click(object? sender, EventArgs e)
    {
        var type = _cmbType.SelectedItem?.ToString() ?? "Приход";
        var selectedMat = _cmbMaterial.SelectedItem as ComboItem<int>;
        var selectedDept = _cmbDepartment.SelectedItem as ComboItem<int?>;

        var movement = new StockMovement
        {
            DocNumber = _txtDocNumber.Text.Trim(),
            MovementType = type,
            MovementDate = _dtpDate.Value,
            IdMaterial = selectedMat?.Value ?? 0,
            Quantity = _numQty.Value,
            UnitPrice = _numPrice.Value,
            IdDepartment = type == "Расход" ? selectedDept?.Value : null,
            IdUser = _idUser,
            Notes = InputValidator.NullIfWhiteSpace(_txtNotes.Text)
        };

        var validation = InputValidator.ValidateMovement(movement);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            _movementRepo.Create(movement);
            if (_chkOpenInvoice.Checked)
            {
                InvoiceLauncher.ShowInvoice(this, _factory, movement.DocNumber, movement.MovementType);
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка проведения складской операции");
        }
    }

    private static void AddRow(TableLayoutPanel panel, int rowIndex, string labelText, Control control, int rowHeight = 36)
    {
        panel.RowStyles.Add(new RowStyle(SizeType.Absolute, rowHeight));
        var lbl = new Label
        {
            Text = labelText,
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = UiHelper.DarkSlate
        };
        panel.Controls.Add(lbl, 0, rowIndex);
        panel.Controls.Add(control, 1, rowIndex);
    }
}
