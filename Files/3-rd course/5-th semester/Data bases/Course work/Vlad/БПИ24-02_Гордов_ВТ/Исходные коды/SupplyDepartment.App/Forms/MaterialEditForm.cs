using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог добавления и редактирования материала (ТМЦ).
/// </summary>
public sealed class MaterialEditForm : Form
{
    private readonly MaterialRepository _repo;
    private readonly Material _material;
    private readonly bool _isEditMode;

    private readonly TextBox _txtSku;
    private readonly TextBox _txtName;
    private readonly ComboBox _cmbCategory;
    private readonly ComboBox _cmbUnit;
    private readonly NumericUpDown _numMinStock;
    private readonly NumericUpDown _numCurrentStock;
    private readonly NumericUpDown _numUnitPrice;
    private readonly TextBox _txtDescription;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    public MaterialEditForm(DbConnectionFactory factory, Material? existing = null)
    {
        _repo = new MaterialRepository(factory);
        _isEditMode = existing is not null;
        _material = existing is null
            ? new Material { Unit = "шт" }
            : new Material
            {
                IdMaterial = existing.IdMaterial,
                Sku = existing.Sku,
                MaterialName = existing.MaterialName,
                IdCategory = existing.IdCategory,
                Unit = existing.Unit,
                MinStock = existing.MinStock,
                CurrentStock = existing.CurrentStock,
                UnitPrice = existing.UnitPrice,
                Description = existing.Description
            };

        Text = _isEditMode ? "Редактирование материала" : "Новый материал";
        Size = new Size(520, 445);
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
            Padding = new Padding(18),
            AutoSize = false
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 165));
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));

        _txtSku = new TextBox { Dock = DockStyle.Fill, MaxLength = 30, Text = _material.Sku };
        _txtName = new TextBox { Dock = DockStyle.Fill, MaxLength = 150, Text = _material.MaterialName };
        _cmbCategory = new ComboBox { Dock = DockStyle.Fill, DropDownStyle = ComboBoxStyle.DropDownList };
        _cmbUnit = new ComboBox { Dock = DockStyle.Fill, DropDownStyle = ComboBoxStyle.DropDown, MaxLength = 20 };

        _numMinStock = new NumericUpDown
        {
            Dock = DockStyle.Fill,
            DecimalPlaces = 3,
            Minimum = 0m,
            Maximum = 999999999m,
            Increment = 1m
        };
        _numCurrentStock = new NumericUpDown
        {
            Dock = DockStyle.Fill,
            DecimalPlaces = 3,
            Minimum = 0m,
            Maximum = 999999999m,
            Increment = 1m
        };
        _numUnitPrice = new NumericUpDown
        {
            Dock = DockStyle.Fill,
            DecimalPlaces = 2,
            Minimum = 0m,
            Maximum = 999999999m,
            Increment = 10m
        };

        _txtDescription = new TextBox
        {
            Dock = DockStyle.Fill,
            Multiline = true,
            Height = 68,
            MaxLength = 255,
            ScrollBars = ScrollBars.Vertical,
            Text = _material.Description ?? string.Empty
        };

        AddRow(layout, 0, "Артикул *:", _txtSku);
        AddRow(layout, 1, "Наименование *:", _txtName);
        AddRow(layout, 2, "Категория *:", _cmbCategory);
        AddRow(layout, 3, "Ед. измерения *:", _cmbUnit);
        AddRow(layout, 4, "Мин. остаток:", _numMinStock);
        AddRow(layout, 5, "Текущий остаток:", _numCurrentStock);
        AddRow(layout, 6, "Цена за ед., руб.:", _numUnitPrice);
        AddRow(layout, 7, "Описание / ГОСТ:", _txtDescription, 74);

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

        _btnSave = UiHelper.CreateButton("Сохранить", UiHelper.PrimaryBlue, Color.White, 125);
        _btnSave.Click += BtnSave_Click;

        buttonsPanel.Controls.Add(_btnCancel);
        buttonsPanel.Controls.Add(_btnSave);

        Controls.Add(layout);
        Controls.Add(buttonsPanel);

        AcceptButton = _btnSave;
        CancelButton = _btnCancel;

        LoadLookups();
        UiHelper.SetNumericValue(_numMinStock, _material.MinStock);
        UiHelper.SetNumericValue(_numCurrentStock, _material.CurrentStock);
        UiHelper.SetNumericValue(_numUnitPrice, _material.UnitPrice);
    }

    private void LoadLookups()
    {
        var categories = _repo.GetCategories();
        _cmbCategory.Items.Clear();
        foreach (var cat in categories)
        {
            _cmbCategory.Items.Add(new ComboItem<int>(cat.IdCategory, cat.CategoryName));
        }

        if (_cmbCategory.Items.Count > 0)
        {
            var idx = categories.FindIndex(c => c.IdCategory == _material.IdCategory);
            _cmbCategory.SelectedIndex = idx >= 0 ? idx : 0;
        }

        var units = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            "шт", "кг", "м", "л", "уп", "компл", "рул", "т"
        };
        foreach (var u in _repo.GetDistinctUnits())
        {
            units.Add(u);
        }

        _cmbUnit.Items.Clear();
        foreach (var u in units.OrderBy(x => x))
        {
            _cmbUnit.Items.Add(u);
        }

        _cmbUnit.Text = string.IsNullOrWhiteSpace(_material.Unit) ? "шт" : _material.Unit;
    }

    private void BtnSave_Click(object? sender, EventArgs e)
    {
        var selectedCategory = _cmbCategory.SelectedItem as ComboItem<int>;
        _material.Sku = _txtSku.Text.Trim();
        _material.MaterialName = _txtName.Text.Trim();
        _material.IdCategory = selectedCategory?.Value ?? 0;
        _material.Unit = _cmbUnit.Text.Trim();
        _material.MinStock = _numMinStock.Value;
        _material.CurrentStock = _numCurrentStock.Value;
        _material.UnitPrice = _numUnitPrice.Value;
        _material.Description = InputValidator.NullIfWhiteSpace(_txtDescription.Text);

        var validation = InputValidator.ValidateMaterial(_material);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            if (_isEditMode)
            {
                _repo.UpdateMaterial(_material);
            }
            else
            {
                _material.IdMaterial = _repo.CreateMaterial(_material);
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка сохранения материала");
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
