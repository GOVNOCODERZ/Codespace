using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог сброса пароля выбранного пользователя.
/// </summary>
public sealed class ResetPasswordForm : Form
{
    private readonly UserRepository _repo;
    private readonly User _targetUser;

    private readonly TextBox _txtPassword;
    private readonly TextBox _txtConfirm;
    private readonly CheckBox _chkShowPassword;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    public ResetPasswordForm(DbConnectionFactory factory, User targetUser)
    {
        _repo = new UserRepository(factory);
        _targetUser = targetUser;

        Text = $"Сброс пароля — {targetUser.Login}";
        Size = new Size(440, 260);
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

        var lblUser = new Label
        {
            Text = $"{targetUser.FullName} ({targetUser.RoleName})",
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = UiHelper.MutedText,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        _txtPassword = new TextBox
        {
            Dock = DockStyle.Fill,
            MaxLength = 100,
            UseSystemPasswordChar = true,
            PlaceholderText = "Минимум 6 символов"
        };

        _txtConfirm = new TextBox
        {
            Dock = DockStyle.Fill,
            MaxLength = 100,
            UseSystemPasswordChar = true
        };

        _chkShowPassword = new CheckBox
        {
            Text = "Показать вводимый пароль",
            Dock = DockStyle.Fill
        };
        _chkShowPassword.CheckedChanged += (_, _) =>
        {
            var hide = !_chkShowPassword.Checked;
            _txtPassword.UseSystemPasswordChar = hide;
            _txtConfirm.UseSystemPasswordChar = hide;
        };

        AddRow(layout, 0, "Пользователь:", lblUser);
        AddRow(layout, 1, "Новый пароль *:", _txtPassword);
        AddRow(layout, 2, "Подтверждение *:", _txtConfirm);
        AddRow(layout, 3, string.Empty, _chkShowPassword, 30);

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

        _btnSave = UiHelper.CreateButton("Сменить пароль", UiHelper.PrimaryBlue, Color.White, 145);
        _btnSave.Click += BtnSave_Click;

        buttonsPanel.Controls.Add(_btnCancel);
        buttonsPanel.Controls.Add(_btnSave);

        Controls.Add(layout);
        Controls.Add(buttonsPanel);

        AcceptButton = _btnSave;
        CancelButton = _btnCancel;
    }

    private void BtnSave_Click(object? sender, EventArgs e)
    {
        var validation = InputValidator.ValidatePassword(_txtPassword.Text);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка пароля", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        if (!string.Equals(_txtPassword.Text, _txtConfirm.Text, StringComparison.Ordinal))
        {
            MessageBox.Show(this, "Новый пароль и его подтверждение не совпадают.", "Проверка пароля", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            _repo.UpdatePassword(_targetUser.IdUser, _txtPassword.Text);
            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка сброса пароля");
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
