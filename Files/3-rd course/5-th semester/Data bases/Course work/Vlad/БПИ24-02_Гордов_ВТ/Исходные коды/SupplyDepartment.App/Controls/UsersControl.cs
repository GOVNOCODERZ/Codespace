using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Пользователи и роли» (только для администратора): управление учётными записями и резервное копирование БД.
/// </summary>
public sealed class UsersControl : UserControl, ISectionView
{
    private readonly DbConnectionFactory _factory;
    private readonly UserRepository _repo;
    private readonly DatabaseBackupService _backupService;
    private readonly User _currentUser;
    private readonly bool _canManage;
    private readonly bool _canBackup;

    private readonly TextBox _txtSearch;
    private readonly ComboBox _cmbRole;
    private readonly ComboBox _cmbStatus;

    private readonly Button _btnAdd;
    private readonly Button _btnEdit;
    private readonly Button _btnResetPassword;
    private readonly Button _btnToggleActive;
    private readonly Button _btnDelete;
    private readonly Button _btnRefresh;
    private readonly Label _lblSummary;
    private readonly DataGridView _grid;

    private readonly Label _lblBackupInfo;
    private readonly Button _btnBackup;

    private bool _isBinding;

    public UsersControl(DbConnectionFactory factory, User currentUser)
    {
        _factory = factory;
        _repo = new UserRepository(factory);
        _backupService = new DatabaseBackupService(factory);
        _currentUser = currentUser;
        _canManage = RolePermissions.CanManageUsers(currentUser.RoleCode);
        _canBackup = RolePermissions.CanBackupDatabase(currentUser.RoleCode);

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

        var lblSearch = new Label { Text = "Поиск:", Location = new Point(12, 15), AutoSize = true };
        _txtSearch = new TextBox
        {
            Location = new Point(62, 12),
            Width = 240,
            PlaceholderText = "Логин или ФИО сотрудника..."
        };
        _txtSearch.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                LoadUsers();
            }
        };

        var lblRole = new Label { Text = "Роль:", Location = new Point(316, 15), AutoSize = true };
        _cmbRole = new ComboBox
        {
            Location = new Point(362, 12),
            Width = 200,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbRole.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadUsers();
        };

        var lblStatus = new Label { Text = "Статус:", Location = new Point(576, 15), AutoSize = true };
        _cmbStatus = new ComboBox
        {
            Location = new Point(632, 12),
            Width = 140,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbStatus.Items.AddRange(["Все", "Активные", "Заблокированные"]);
        _cmbStatus.SelectedIndex = 0;
        _cmbStatus.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadUsers();
        };

        var btnFind = UiHelper.CreateButton("Найти", UiHelper.PrimaryBlue, Color.White, 90, 28);
        btnFind.Location = new Point(786, 11);
        btnFind.Click += (_, _) => LoadUsers();

        var btnReset = UiHelper.CreateSecondaryButton("Сбросить", 90, 28);
        btnReset.Location = new Point(884, 11);
        btnReset.Click += (_, _) => ResetFilters();

        filterPanel.Controls.AddRange(
        [
            lblSearch, _txtSearch,
            lblRole, _cmbRole,
            lblStatus, _cmbStatus,
            btnFind, btnReset
        ]);

        var actionPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 46,
            Padding = new Padding(0, 8, 0, 6)
        };

        _btnAdd = UiHelper.CreateButton("Добавить", UiHelper.SuccessGreen, Color.White, 105);
        _btnAdd.Location = new Point(0, 7);
        _btnAdd.Visible = _canManage;
        _btnAdd.Click += (_, _) => AddUser();

        _btnEdit = UiHelper.CreateButton("Редактировать", UiHelper.PrimaryBlue, Color.White, 125);
        _btnEdit.Location = new Point(113, 7);
        _btnEdit.Visible = _canManage;
        _btnEdit.Click += (_, _) => EditSelectedUser();

        _btnResetPassword = UiHelper.CreateButton("Сбросить пароль", UiHelper.DarkSlate, Color.White, 135);
        _btnResetPassword.Location = new Point(246, 7);
        _btnResetPassword.Visible = _canManage;
        _btnResetPassword.Click += (_, _) => ResetSelectedUserPassword();

        _btnToggleActive = UiHelper.CreateButton("Заблокировать", UiHelper.WarningAmber, Color.White, 130);
        _btnToggleActive.Location = new Point(389, 7);
        _btnToggleActive.Visible = _canManage;
        _btnToggleActive.Click += (_, _) => ToggleSelectedUserActive();

        _btnDelete = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 95);
        _btnDelete.Location = new Point(527, 7);
        _btnDelete.Visible = _canManage;
        _btnDelete.Click += (_, _) => DeleteSelectedUser();

        _btnRefresh = UiHelper.CreateSecondaryButton("Обновить", 100);
        _btnRefresh.Location = new Point(_canManage ? 630 : 0, 7);
        _btnRefresh.Click += (_, _) => RefreshData();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 300,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange(
        [
            _btnAdd, _btnEdit, _btnResetPassword, _btnToggleActive, _btnDelete, _btnRefresh, _lblSummary
        ]);

        var backupPanel = new Panel
        {
            Dock = DockStyle.Bottom,
            Height = 64,
            BackColor = Color.White,
            Padding = new Padding(14, 12, 14, 12),
            BorderStyle = BorderStyle.FixedSingle
        };

        _lblBackupInfo = new Label
        {
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = UiHelper.MutedText,
            Font = new Font("Segoe UI", 9f),
            Text = BuildBackupStatusText()
        };

        _btnBackup = UiHelper.CreateButton("Создать резервную копию БД (.sql)", UiHelper.PrimaryBlue, Color.White, 265, 36);
        _btnBackup.Dock = DockStyle.Right;
        _btnBackup.Visible = _canBackup;
        _btnBackup.Click += (_, _) => CreateDatabaseBackup();

        backupPanel.Controls.Add(_lblBackupInfo);
        backupPanel.Controls.Add(_btnBackup);

        _grid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_grid);
        UiHelper.AddColumn(_grid, nameof(User.IdUser), "ID", 55, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_grid, nameof(User.Login), "Логин", 145);
        UiHelper.AddColumn(_grid, nameof(User.FullName), "ФИО сотрудника", 250, fill: true);
        UiHelper.AddColumn(_grid, nameof(User.RoleName), "Роль", 190);
        UiHelper.AddColumn(_grid, nameof(User.StatusText), "Статус", 125, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_grid, nameof(User.CreatedAt), "Дата создания", 145, DataGridViewContentAlignment.MiddleCenter, "dd.MM.yyyy HH:mm");

        _grid.SelectionChanged += (_, _) => UpdateActionButtons();
        _grid.CellFormatting += Grid_CellFormatting;
        _grid.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0 && _canManage)
            {
                EditSelectedUser();
            }
        };

        Controls.Add(_grid);
        Controls.Add(backupPanel);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        LoadRolesFilter();
        LoadUsers();
    }

    public void RefreshData()
    {
        LoadRolesFilter();
        LoadUsers();
        _lblBackupInfo.Text = BuildBackupStatusText();
    }

    private string BuildBackupStatusText()
    {
        var settings = _factory.GetSettings();
        var mysqldump = DatabaseBackupService.FindMysqldumpExecutable();
        var toolText = mysqldump is not null
            ? $"mysqldump.exe найден ({mysqldump})"
            : "mysqldump.exe не найден (будет использован встроенный SQL-генератор)";
        return $"Резервное копирование БД «{settings.Database}» ({settings.Server}:{settings.Port})  |  {toolText}";
    }

    private void LoadRolesFilter()
    {
        try
        {
            _isBinding = true;
            var prevRole = (_cmbRole.SelectedItem as ComboItem<int?>)?.Value;
            _cmbRole.Items.Clear();
            _cmbRole.Items.Add(new ComboItem<int?>(null, "Все роли"));
            foreach (var role in _repo.GetAllRoles())
            {
                _cmbRole.Items.Add(new ComboItem<int?>(role.IdRole, role.RoleName));
            }
            _cmbRole.SelectedIndex = 0;

            if (prevRole.HasValue)
            {
                for (var i = 0; i < _cmbRole.Items.Count; i++)
                {
                    if (_cmbRole.Items[i] is ComboItem<int?> item && item.Value == prevRole)
                    {
                        _cmbRole.SelectedIndex = i;
                        break;
                    }
                }
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки ролей");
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
        if (_cmbRole.Items.Count > 0) _cmbRole.SelectedIndex = 0;
        _cmbStatus.SelectedIndex = 0;
        _isBinding = false;
        LoadUsers();
    }

    private void LoadUsers(int? selectId = null)
    {
        try
        {
            var selectedBefore = selectId ?? (_grid.CurrentRow?.DataBoundItem as User)?.IdUser;
            var roleId = (_cmbRole.SelectedItem as ComboItem<int?>)?.Value;
            bool? isActive = _cmbStatus.SelectedIndex switch
            {
                1 => true,
                2 => false,
                _ => null
            };

            var list = _repo.GetAll(_txtSearch.Text, roleId, isActive);
            _grid.DataSource = new SortableBindingList<User>(list);

            if (selectedBefore.HasValue)
            {
                foreach (DataGridViewRow row in _grid.Rows)
                {
                    if (row.DataBoundItem is User u && u.IdUser == selectedBefore.Value)
                    {
                        row.Selected = true;
                        break;
                    }
                }
            }

            var activeCount = list.Count(u => u.IsActive);
            _lblSummary.Text = $"Пользователей: {list.Count}  |  Активных: {activeCount}";
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки пользователей");
        }
        finally
        {
            UpdateActionButtons();
        }
    }

    private void UpdateActionButtons()
    {
        var selected = _grid.CurrentRow?.DataBoundItem as User;
        var hasRow = selected is not null;

        _btnEdit.Enabled = _canManage && hasRow;
        _btnResetPassword.Enabled = _canManage && hasRow;
        _btnToggleActive.Enabled = _canManage && hasRow;
        _btnDelete.Enabled = _canManage && hasRow;

        if (selected is not null)
        {
            _btnToggleActive.Text = selected.IsActive ? "Заблокировать" : "Активировать";
            _btnToggleActive.BackColor = selected.IsActive ? UiHelper.WarningAmber : UiHelper.SuccessGreen;
        }
    }

    private void Grid_CellFormatting(object? sender, DataGridViewCellFormattingEventArgs e)
    {
        if (e.RowIndex < 0 || e.CellStyle is null)
        {
            return;
        }

        if (_grid.Columns[e.ColumnIndex].DataPropertyName == nameof(User.StatusText) &&
            _grid.Rows[e.RowIndex].DataBoundItem is User user)
        {
            if (user.IsActive)
            {
                e.CellStyle.BackColor = Color.FromArgb(220, 252, 231);
                e.CellStyle.ForeColor = Color.FromArgb(22, 101, 52);
            }
            else
            {
                e.CellStyle.BackColor = UiHelper.DeficitCriticalBack;
                e.CellStyle.ForeColor = UiHelper.DeficitCriticalFore;
            }
            e.CellStyle.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
        }
    }

    private void AddUser()
    {
        using var form = new UserEditForm(_factory, _currentUser);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadUsers();
        }
    }

    private void EditSelectedUser()
    {
        if (_grid.CurrentRow?.DataBoundItem is not User selected)
        {
            return;
        }

        using var form = new UserEditForm(_factory, _currentUser, selected);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadUsers(selected.IdUser);
        }
    }

    private void ResetSelectedUserPassword()
    {
        if (_grid.CurrentRow?.DataBoundItem is not User selected)
        {
            return;
        }

        using var form = new ResetPasswordForm(_factory, selected);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            MessageBox.Show(
                this,
                $"Пароль для пользователя «{selected.Login}» успешно обновлён.",
                "Сброс пароля",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information);
        }
    }

    private void ToggleSelectedUserActive()
    {
        if (_grid.CurrentRow?.DataBoundItem is not User selected)
        {
            return;
        }

        if (selected.IdUser == _currentUser.IdUser)
        {
            MessageBox.Show(this, "Нельзя заблокировать собственную учётную запись.", "Ограничение", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        if (selected.IsActive &&
            string.Equals(selected.RoleCode, RoleCodes.Admin, StringComparison.Ordinal) &&
            _repo.CountActiveAdmins(excludeUserId: selected.IdUser) == 0)
        {
            MessageBox.Show(
                this,
                "В системе должен оставаться хотя бы один активный администратор.",
                "Ограничение",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
            return;
        }

        var nextActive = !selected.IsActive;
        var actionText = nextActive ? "активировать" : "заблокировать";
        var confirm = MessageBox.Show(
            this,
            $"Вы действительно хотите {actionText} пользователя «{selected.Login}» ({selected.FullName})?",
            "Подтверждение",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            _repo.SetActive(selected.IdUser, nextActive);
            LoadUsers(selected.IdUser);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка изменения статуса пользователя");
        }
    }

    private void DeleteSelectedUser()
    {
        if (_grid.CurrentRow?.DataBoundItem is not User selected)
        {
            return;
        }

        if (selected.IdUser == _currentUser.IdUser)
        {
            MessageBox.Show(this, "Нельзя удалить собственную учётную запись.", "Ограничение", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        if (selected.IsActive &&
            string.Equals(selected.RoleCode, RoleCodes.Admin, StringComparison.Ordinal) &&
            _repo.CountActiveAdmins(excludeUserId: selected.IdUser) == 0)
        {
            MessageBox.Show(
                this,
                "В системе должен оставаться хотя бы один активный администратор.",
                "Ограничение",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
            return;
        }

        var confirm = MessageBox.Show(
            this,
            $"Удалить пользователя «{selected.Login}» ({selected.FullName})?",
            "Подтверждение удаления",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            _repo.Delete(selected.IdUser);
            LoadUsers();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка удаления пользователя");
        }
    }

    private void CreateDatabaseBackup()
    {
        if (!_canBackup)
        {
            return;
        }

        var settings = _factory.GetSettings();
        using var dlg = new SaveFileDialog
        {
            Filter = "SQL-дамп базы данных (*.sql)|*.sql",
            DefaultExt = "sql",
            FileName = $"{settings.Database}_backup_{DateTime.Now:yyyyMMdd_HHmm}.sql",
            Title = "Сохранить резервную копию базы данных (.sql)"
        };

        if (dlg.ShowDialog(this) != DialogResult.OK)
        {
            return;
        }

        try
        {
            Cursor = Cursors.WaitCursor;
            var result = _backupService.CreateBackup(dlg.FileName);
            Cursor = Cursors.Default;

            var sizeKb = result.FileSizeBytes / 1024.0;
            MessageBox.Show(
                this,
                $"Резервная копия БД успешно создана.\n\nФайл: {result.FilePath}\nРазмер: {sizeKb:N1} КБ\nСпособ: {result.MethodDescription}",
                "Резервное копирование БД",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information);
        }
        catch (Exception ex)
        {
            Cursor = Cursors.Default;
            DbErrorHelper.ShowError(this, ex, "Ошибка резервного копирования БД");
        }
    }
}
