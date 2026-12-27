using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог добавления и редактирования поставщика.
/// </summary>
public sealed class SupplierEditForm : Form
{
    private readonly SupplierRepository _repo;
    private readonly Supplier _supplier;
    private readonly bool _isEditMode;

    private readonly TextBox _txtName;
    private readonly TextBox _txtInn;
    private readonly NumericUpDown _numRating;
    private readonly TextBox _txtContact;
    private readonly TextBox _txtPhone;
    private readonly TextBox _txtEmail;
    private readonly TextBox _txtAddress;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    public SupplierEditForm(DbConnectionFactory factory, Supplier? existing = null)
    {
        _repo = new SupplierRepository(factory);
        _isEditMode = existing is not null;
        _supplier = existing is null
            ? new Supplier { Rating = 5.00m }
            : new Supplier
            {
                IdSupplier = existing.IdSupplier,
                SupplierName = existing.SupplierName,
                Inn = existing.Inn,
                Address = existing.Address,
                Phone = existing.Phone,
                Email = existing.Email,
                ContactPerson = existing.ContactPerson,
                Rating = existing.Rating
            };

        Text = _isEditMode ? "Редактирование поставщика" : "Новый поставщик";
        Size = new Size(520, 415);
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
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 155));
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));

        _txtName = new TextBox { Dock = DockStyle.Fill, MaxLength = 150, Text = _supplier.SupplierName };
        _txtInn = new TextBox { Dock = DockStyle.Fill, MaxLength = 12, Text = _supplier.Inn, PlaceholderText = "10 или 12 цифр" };
        _numRating = new NumericUpDown
        {
            Dock = DockStyle.Fill,
            DecimalPlaces = 2,
            Minimum = 1.00m,
            Maximum = 5.00m,
            Increment = 0.10m
        };
        _txtContact = new TextBox { Dock = DockStyle.Fill, MaxLength = 120, Text = _supplier.ContactPerson ?? string.Empty };
        _txtPhone = new TextBox { Dock = DockStyle.Fill, MaxLength = 30, Text = _supplier.Phone ?? string.Empty };
        _txtEmail = new TextBox { Dock = DockStyle.Fill, MaxLength = 100, Text = _supplier.Email ?? string.Empty };
        _txtAddress = new TextBox
        {
            Dock = DockStyle.Fill,
            Multiline = true,
            Height = 62,
            MaxLength = 200,
            ScrollBars = ScrollBars.Vertical,
            Text = _supplier.Address ?? string.Empty
        };

        AddRow(layout, 0, "Наименование *:", _txtName);
        AddRow(layout, 1, "ИНН (10/12 цифр) *:", _txtInn);
        AddRow(layout, 2, "Рейтинг (1–5):", _numRating);
        AddRow(layout, 3, "Контактное лицо:", _txtContact);
        AddRow(layout, 4, "Телефон:", _txtPhone);
        AddRow(layout, 5, "Email:", _txtEmail);
        AddRow(layout, 6, "Адрес:", _txtAddress, 68);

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

        UiHelper.SetNumericValue(_numRating, _supplier.Rating);
    }

    private void BtnSave_Click(object? sender, EventArgs e)
    {
        _supplier.SupplierName = _txtName.Text.Trim();
        _supplier.Inn = _txtInn.Text.Trim();
        _supplier.Rating = _numRating.Value;
        _supplier.ContactPerson = InputValidator.NullIfWhiteSpace(_txtContact.Text);
        _supplier.Phone = InputValidator.NullIfWhiteSpace(_txtPhone.Text);
        _supplier.Email = InputValidator.NullIfWhiteSpace(_txtEmail.Text);
        _supplier.Address = InputValidator.NullIfWhiteSpace(_txtAddress.Text);

        var validation = InputValidator.ValidateSupplier(_supplier);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            if (_isEditMode)
            {
                _repo.Update(_supplier);
            }
            else
            {
                _supplier.IdSupplier = _repo.Create(_supplier);
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка сохранения поставщика");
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
