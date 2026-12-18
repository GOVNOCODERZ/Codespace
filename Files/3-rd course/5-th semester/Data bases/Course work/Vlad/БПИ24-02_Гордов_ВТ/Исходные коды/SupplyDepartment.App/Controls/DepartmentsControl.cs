using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Подразделения»: справочник подразделений, поиск, фильтр по бюджету и CRUD.
/// </summary>
public sealed class DepartmentsControl : UserControl, ISectionView
{
    private readonly DbConnectionFactory _factory;
    private readonly DepartmentRepository _repo;
    private readonly bool _canManage;

    private readonly TextBox _txtSearch;
    private readonly CheckBox _chkMinBudget;
    private readonly NumericUpDown _numMinBudget;
    private readonly Button _btnAdd;
    private readonly Button _btnEdit;
    private readonly Button _btnDelete;
    private readonly Button _btnRefresh;
    private readonly Label _lblSummary;
    private readonly DataGridView _grid;

    public DepartmentsControl(DbConnectionFactory factory, User currentUser)
    {
        _factory = factory;
        _repo = new DepartmentRepository(factory);
        _canManage = RolePermissions.CanManageDepartments(currentUser.RoleCode);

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
            Width = 280,
            PlaceholderText = "Подразделение, руководитель, телефон..."
        };
        _txtSearch.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                LoadDepartments();
            }
        };

        _chkMinBudget = new CheckBox { Text = "Бюджет от:", Location = new Point(360, 14), AutoSize = true };
        _numMinBudget = new NumericUpDown
        {
            Location = new Point(458, 12),
            Width = 120,
            DecimalPlaces = 2,
            Minimum = 0m,
            Maximum = 999999999m,
            Increment = 5000m,
            Value = 50000m,
            Enabled = false
        };
        _chkMinBudget.CheckedChanged += (_, _) =>
        {
            _numMinBudget.Enabled = _chkMinBudget.Checked;
            LoadDepartments();
        };

        var btnFind = UiHelper.CreateButton("Найти", UiHelper.PrimaryBlue, Color.White, 95, 28);
        btnFind.Location = new Point(595, 11);
        btnFind.Click += (_, _) => LoadDepartments();

        var btnReset = UiHelper.CreateSecondaryButton("Сбросить", 95, 28);
        btnReset.Location = new Point(698, 11);
        btnReset.Click += (_, _) =>
        {
            _txtSearch.Clear();
            _chkMinBudget.Checked = false;
            LoadDepartments();
        };

        filterPanel.Controls.AddRange([lblSearch, _txtSearch, _chkMinBudget, _numMinBudget, btnFind, btnReset]);

        var actionPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 46,
            Padding = new Padding(0, 8, 0, 6)
        };

        _btnAdd = UiHelper.CreateButton("Добавить подразделение", UiHelper.SuccessGreen, Color.White, 180);
        _btnAdd.Location = new Point(0, 7);
        _btnAdd.Visible = _canManage;
        _btnAdd.Click += (_, _) => AddDepartment();

        _btnEdit = UiHelper.CreateButton("Редактировать", UiHelper.PrimaryBlue, Color.White, 125);
        _btnEdit.Location = new Point(188, 7);
        _btnEdit.Visible = _canManage;
        _btnEdit.Click += (_, _) => EditSelectedDepartment();

        _btnDelete = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 100);
        _btnDelete.Location = new Point(321, 7);
        _btnDelete.Visible = _canManage;
        _btnDelete.Click += (_, _) => DeleteSelectedDepartment();

        _btnRefresh = UiHelper.CreateSecondaryButton("Обновить", 105);
        _btnRefresh.Location = new Point(_canManage ? 429 : 0, 7);
        _btnRefresh.Click += (_, _) => LoadDepartments();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 360,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange([_btnAdd, _btnEdit, _btnDelete, _btnRefresh, _lblSummary]);

        _grid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_grid);
        UiHelper.AddColumn(_grid, nameof(Department.DeptName), "Наименование подразделения", 260);
        UiHelper.AddColumn(_grid, nameof(Department.HeadName), "Руководитель", 220);
        UiHelper.AddColumn(_grid, nameof(Department.Phone), "Телефон", 150);
        UiHelper.AddColumn(_grid, nameof(Department.MonthlyBudget), "Месячный бюджет, руб.", 180, DataGridViewContentAlignment.MiddleRight, "N2", fill: true);

        _grid.SelectionChanged += (_, _) => UpdateActionButtons();
        _grid.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0 && _canManage)
            {
                EditSelectedDepartment();
            }
        };

        Controls.Add(_grid);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        LoadDepartments();
    }

    public void RefreshData() => LoadDepartments();

    private void LoadDepartments(int? selectId = null)
    {
        try
        {
            var selectedBefore = selectId ?? (_grid.CurrentRow?.DataBoundItem as Department)?.IdDepartment;
            decimal? minBudget = _chkMinBudget.Checked ? _numMinBudget.Value : null;

            var list = _repo.GetAll(_txtSearch.Text, minBudget);
            _grid.DataSource = new SortableBindingList<Department>(list);

            if (selectedBefore.HasValue)
            {
                foreach (DataGridViewRow row in _grid.Rows)
                {
                    if (row.DataBoundItem is Department item && item.IdDepartment == selectedBefore.Value)
                    {
                        row.Selected = true;
                        break;
                    }
                }
            }

            var totalBudget = list.Sum(d => d.MonthlyBudget);
            _lblSummary.Text = $"Подразделений: {list.Count}  |  Бюджет: {totalBudget:N2} руб./мес.";
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки подразделений");
        }
        finally
        {
            UpdateActionButtons();
        }
    }

    private void UpdateActionButtons()
    {
        var hasRow = _grid.CurrentRow?.DataBoundItem is Department;
        _btnEdit.Enabled = _canManage && hasRow;
        _btnDelete.Enabled = _canManage && hasRow;
    }

    private void AddDepartment()
    {
        using var form = new DepartmentEditForm(_factory);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadDepartments();
        }
    }

    private void EditSelectedDepartment()
    {
        if (_grid.CurrentRow?.DataBoundItem is not Department selected)
        {
            return;
        }

        using var form = new DepartmentEditForm(_factory, selected);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadDepartments(selected.IdDepartment);
        }
    }

    private void DeleteSelectedDepartment()
    {
        if (_grid.CurrentRow?.DataBoundItem is not Department selected)
        {
            return;
        }

        var confirm = MessageBox.Show(
            this,
            $"Удалить подразделение «{selected.DeptName}»?",
            "Подтверждение удаления",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            _repo.Delete(selected.IdDepartment);
            LoadDepartments();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка удаления подразделения");
        }
    }
}
