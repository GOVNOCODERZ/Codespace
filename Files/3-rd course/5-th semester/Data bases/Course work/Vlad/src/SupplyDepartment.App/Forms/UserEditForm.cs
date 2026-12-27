using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог добавления и редактирования пользователя системы.
/// </summary>
public sealed class UserEditForm : Form
{
    private readonly UserRepository _repo;
    private readonly User _user;
    private readonly User _currentUser;
    private readonly bool _isEditMode;

    private readonly TextBox _txtLogin;
    private readonly TextBox _txtFullName;
    private readonly ComboBox _cmbRole;
    private readonly CheckBox _chkActive;
    private readonly TextBox? _txtPassword;
    private readonly TextBox? _txtPasswordConfirm;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    public UserEditForm(DbConnectionFactory factory, User currentUser, User? existing = null)
    {
        _repo = new UserRepository(factory);
        _currentUser = currentUser;
        _isEditMode = existing is not null;
        _user = existing is null
            ? new User { IsActive = true }
            : new User
            {
                IdUser = existing.IdUser,
                Login = existing.Login,
                FullName = existing.FullName,
                IdRole = existing.IdRole,
                RoleCode = existing.RoleCode,
                RoleName = existing.RoleName,
                IsActive = existing.IsActive,
                CreatedAt = existing.CreatedAt
            };

        Text = _isEditMode ? "Редактирование пользователя" : "Новый пользователь";
        Size = new Size(490, _isEditMode ? 310 : 385);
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

        _txtLogin = new TextBox
        {
            Dock = DockStyle.Fill,
            MaxLength = 50,
            Text = _user.Login,
            PlaceholderText = "Латиница, цифры, '_', '-', '.'"
        };
        _txtFullName = new TextBox
        {
            Dock = DockStyle.Fill,
            MaxLength = 120,
            Text = _user.FullName
        };
        _cmbRole = new ComboBox
        {
            Dock = DockStyle.Fill,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _chkActive = new CheckBox
        {
            Text = "Учётная запись активна",
            Checked = _user.IsActive,
            Dock = DockStyle.Fill
        };

        var row = 0;
        AddRow(layout, row++, "Логин *:", _txtLogin);
        AddRow(layout, row++, "ФИО *:", _txtFullName);
        AddRow(layout, row++, "Роль *:", _cmbRole);

        if (!_isEditMode)
        {
            _txtPassword = new TextBox
            {
                Dock = DockStyle.Fill,
                MaxLength = 100,
                UseSystemPasswordChar = true,
                PlaceholderText = "Минимум 6 символов"
            };
            _txtPasswordConfirm = new TextBox
            {
                Dock = DockStyle.Fill,
                MaxLength = 100,
                UseSystemPasswordChar = true
            };
            AddRow(layout, row++, "Пароль *:", _txtPassword);
            AddRow(layout, row++, "Повтор пароля *:", _txtPasswordConfirm);
        }

        AddRow(layout, row++, "Статус:", _chkActive);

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

        LoadRoles();
    }

    private void LoadRoles()
    {
        try
        {
            var roles = _repo.GetAllRoles();
            _cmbRole.Items.Clear();
            var selectedIdx = 0;
            for (var i = 0; i < roles.Count; i++)
            {
                var r = roles[i];
                _cmbRole.Items.Add(new ComboItem<Role>(r, $"{r.RoleName} ({r.RoleCode})"));
                if (_user.IdRole > 0 && r.IdRole == _user.IdRole)
                {
                    selectedIdx = i;
                }
            }

            if (_cmbRole.Items.Count > 0)
            {
                _cmbRole.SelectedIndex = selectedIdx;
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки ролей");
        }
    }

    private void BtnSave_Click(object? sender, EventArgs e)
    {
        var selectedRole = (_cmbRole.SelectedItem as ComboItem<Role>)?.Value;

        _user.Login = _txtLogin.Text.Trim();
        _user.FullName = _txtFullName.Text.Trim();
        _user.IdRole = selectedRole?.IdRole ?? 0;
        _user.RoleCode = selectedRole?.RoleCode ?? string.Empty;
        _user.RoleName = selectedRole?.RoleName ?? string.Empty;
        _user.IsActive = _chkActive.Checked;

        var plainPassword = _txtPassword?.Text;
        var validation = InputValidator.ValidateUser(_user, plainPassword, requirePassword: !_isEditMode);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        if (!_isEditMode && !string.Equals(plainPassword, _txtPasswordConfirm?.Text, StringComparison.Ordinal))
        {
            MessageBox.Show(this, "Пароль и его подтверждение не совпадают.", "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        if (_isEditMode && _user.IdUser == _currentUser.IdUser)
        {
            if (!_user.IsActive)
            {
                MessageBox.Show(this, "Нельзя заблокировать собственную учётную запись.", "Ограничение", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            if (!string.Equals(_user.RoleCode, RoleCodes.Admin, StringComparison.Ordinal))
            {
                MessageBox.Show(this, "Нельзя снять роль администратора с текущей учётной записи.", "Ограничение", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
        }

        try
        {
            if (_isEditMode && (!_user.IsActive || !string.Equals(_user.RoleCode, RoleCodes.Admin, StringComparison.Ordinal)))
            {
                if (_repo.CountActiveAdmins(excludeUserId: _user.IdUser) == 0)
                {
                    MessageBox.Show(
                        this,
                        "В системе должен оставаться хотя бы один активный администратор.",
                        "Ограничение",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Warning);
                    return;
                }
            }

            if (_isEditMode)
            {
                _repo.Update(_user);
            }
            else
            {
                _user.IdUser = _repo.Create(_user, plainPassword!);
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка сохранения пользователя");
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
