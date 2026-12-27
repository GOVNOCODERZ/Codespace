using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог добавления и редактирования подразделения предприятия.
/// </summary>
public sealed class DepartmentEditForm : Form
{
    private readonly DepartmentRepository _repo;
    private readonly Department _department;
    private readonly bool _isEditMode;

    private readonly TextBox _txtName;
    private readonly TextBox _txtHead;
    private readonly TextBox _txtPhone;
    private readonly NumericUpDown _numBudget;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    public DepartmentEditForm(DbConnectionFactory factory, Department? existing = null)
    {
        _repo = new DepartmentRepository(factory);
        _isEditMode = existing is not null;
        _department = existing is null
            ? new Department()
            : new Department
            {
                IdDepartment = existing.IdDepartment,
                DeptName = existing.DeptName,
                HeadName = existing.HeadName,
                Phone = existing.Phone,
                MonthlyBudget = existing.MonthlyBudget
            };

        Text = _isEditMode ? "Редактирование подразделения" : "Новое подразделение";
        Size = new Size(490, 290);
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

        _txtName = new TextBox { Dock = DockStyle.Fill, MaxLength = 100, Text = _department.DeptName };
        _txtHead = new TextBox { Dock = DockStyle.Fill, MaxLength = 120, Text = _department.HeadName };
        _txtPhone = new TextBox { Dock = DockStyle.Fill, MaxLength = 30, Text = _department.Phone ?? string.Empty };
        _numBudget = new NumericUpDown
        {
            Dock = DockStyle.Fill,
            DecimalPlaces = 2,
            Minimum = 0m,
            Maximum = 999999999m,
            Increment = 1000m
        };

        AddRow(layout, 0, "Наименование *:", _txtName);
        AddRow(layout, 1, "Руководитель *:", _txtHead);
        AddRow(layout, 2, "Телефон:", _txtPhone);
        AddRow(layout, 3, "Месячный бюджет, руб.:", _numBudget);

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

        UiHelper.SetNumericValue(_numBudget, _department.MonthlyBudget);
    }

    private void BtnSave_Click(object? sender, EventArgs e)
    {
        _department.DeptName = _txtName.Text.Trim();
        _department.HeadName = _txtHead.Text.Trim();
        _department.Phone = InputValidator.NullIfWhiteSpace(_txtPhone.Text);
        _department.MonthlyBudget = _numBudget.Value;

        var validation = InputValidator.ValidateDepartment(_department);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            if (_isEditMode)
            {
                _repo.Update(_department);
            }
            else
            {
                _department.IdDepartment = _repo.Create(_department);
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка сохранения подразделения");
        }
    }

    private static void AddRow(TableLayoutPanel panel, int rowIndex, string labelText, Control control)
    {
        panel.RowStyles.Add(new RowStyle(SizeType.Absolute, 38));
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
