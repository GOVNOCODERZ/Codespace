using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Поставщики»: поиск, фильтрация по рейтингу и CRUD.
/// </summary>
public sealed class SuppliersControl : UserControl, ISectionView
{
    private readonly DbConnectionFactory _factory;
    private readonly SupplierRepository _repo;
    private readonly bool _canManage;

    private readonly TextBox _txtSearch;
    private readonly CheckBox _chkMinRating;
    private readonly NumericUpDown _numMinRating;
    private readonly Button _btnAdd;
    private readonly Button _btnEdit;
    private readonly Button _btnDelete;
    private readonly Button _btnRefresh;
    private readonly Label _lblSummary;
    private readonly DataGridView _grid;

    public SuppliersControl(DbConnectionFactory factory, User currentUser)
    {
        _factory = factory;
        _repo = new SupplierRepository(factory);
        _canManage = RolePermissions.CanManageSuppliers(currentUser.RoleCode);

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
            Width = 300,
            PlaceholderText = "Название, ИНН, контактное лицо, адрес..."
        };
        _txtSearch.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                LoadSuppliers();
            }
        };

        _chkMinRating = new CheckBox { Text = "Рейтинг от:", Location = new Point(380, 14), AutoSize = true };
        _numMinRating = new NumericUpDown
        {
            Location = new Point(478, 12),
            Width = 80,
            DecimalPlaces = 2,
            Minimum = 1.00m,
            Maximum = 5.00m,
            Increment = 0.25m,
            Value = 4.00m,
            Enabled = false
        };
        _chkMinRating.CheckedChanged += (_, _) =>
        {
            _numMinRating.Enabled = _chkMinRating.Checked;
            LoadSuppliers();
        };

        var btnFind = UiHelper.CreateButton("Найти", UiHelper.PrimaryBlue, Color.White, 95, 28);
        btnFind.Location = new Point(575, 11);
        btnFind.Click += (_, _) => LoadSuppliers();

        var btnReset = UiHelper.CreateSecondaryButton("Сбросить", 95, 28);
        btnReset.Location = new Point(678, 11);
        btnReset.Click += (_, _) =>
        {
            _txtSearch.Clear();
            _chkMinRating.Checked = false;
            LoadSuppliers();
        };

        filterPanel.Controls.AddRange([lblSearch, _txtSearch, _chkMinRating, _numMinRating, btnFind, btnReset]);

        var actionPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 46,
            Padding = new Padding(0, 8, 0, 6)
        };

        _btnAdd = UiHelper.CreateButton("Добавить поставщика", UiHelper.SuccessGreen, Color.White, 165);
        _btnAdd.Location = new Point(0, 7);
        _btnAdd.Visible = _canManage;
        _btnAdd.Click += (_, _) => AddSupplier();

        _btnEdit = UiHelper.CreateButton("Редактировать", UiHelper.PrimaryBlue, Color.White, 125);
        _btnEdit.Location = new Point(173, 7);
        _btnEdit.Visible = _canManage;
        _btnEdit.Click += (_, _) => EditSelectedSupplier();

        _btnDelete = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 100);
        _btnDelete.Location = new Point(306, 7);
        _btnDelete.Visible = _canManage;
        _btnDelete.Click += (_, _) => DeleteSelectedSupplier();

        _btnRefresh = UiHelper.CreateSecondaryButton("Обновить", 105);
        _btnRefresh.Location = new Point(_canManage ? 414 : 0, 7);
        _btnRefresh.Click += (_, _) => LoadSuppliers();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 340,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange([_btnAdd, _btnEdit, _btnDelete, _btnRefresh, _lblSummary]);

        _grid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_grid);
        UiHelper.AddColumn(_grid, nameof(Supplier.SupplierName), "Наименование", 230);
        UiHelper.AddColumn(_grid, nameof(Supplier.Inn), "ИНН", 115);
        UiHelper.AddColumn(_grid, nameof(Supplier.Rating), "Рейтинг", 85, DataGridViewContentAlignment.MiddleRight, "N2");
        UiHelper.AddColumn(_grid, nameof(Supplier.ContactPerson), "Контактное лицо", 170);
        UiHelper.AddColumn(_grid, nameof(Supplier.Phone), "Телефон", 130);
        UiHelper.AddColumn(_grid, nameof(Supplier.Email), "Email", 170);
        UiHelper.AddColumn(_grid, nameof(Supplier.Address), "Адрес", 220, fill: true);

        _grid.SelectionChanged += (_, _) => UpdateActionButtons();
        _grid.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0 && _canManage)
            {
                EditSelectedSupplier();
            }
        };

        Controls.Add(_grid);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        LoadSuppliers();
    }

    public void RefreshData() => LoadSuppliers();

    private void LoadSuppliers(int? selectId = null)
    {
        try
        {
            var selectedBefore = selectId ?? (_grid.CurrentRow?.DataBoundItem as Supplier)?.IdSupplier;
            decimal? minRating = _chkMinRating.Checked ? _numMinRating.Value : null;

            var list = _repo.GetAll(_txtSearch.Text, minRating);
            _grid.DataSource = new SortableBindingList<Supplier>(list);

            if (selectedBefore.HasValue)
            {
                foreach (DataGridViewRow row in _grid.Rows)
                {
                    if (row.DataBoundItem is Supplier item && item.IdSupplier == selectedBefore.Value)
                    {
                        row.Selected = true;
                        break;
                    }
                }
            }

            var avgRating = list.Count > 0 ? list.Average(s => s.Rating) : 0m;
            _lblSummary.Text = $"Поставщиков: {list.Count}  |  Средний рейтинг: {avgRating:N2}";
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки поставщиков");
        }
        finally
        {
            UpdateActionButtons();
        }
    }

    private void UpdateActionButtons()
    {
        var hasRow = _grid.CurrentRow?.DataBoundItem is Supplier;
        _btnEdit.Enabled = _canManage && hasRow;
        _btnDelete.Enabled = _canManage && hasRow;
    }

    private void AddSupplier()
    {
        using var form = new SupplierEditForm(_factory);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadSuppliers();
        }
    }

    private void EditSelectedSupplier()
    {
        if (_grid.CurrentRow?.DataBoundItem is not Supplier selected)
        {
            return;
        }

        using var form = new SupplierEditForm(_factory, selected);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadSuppliers(selected.IdSupplier);
        }
    }

    private void DeleteSelectedSupplier()
    {
        if (_grid.CurrentRow?.DataBoundItem is not Supplier selected)
        {
            return;
        }

        var confirm = MessageBox.Show(
            this,
            $"Удалить поставщика «{selected.SupplierName}» (ИНН {selected.Inn})?",
            "Подтверждение удаления",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            _repo.Delete(selected.IdSupplier);
            LoadSuppliers();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка удаления поставщика");
        }
    }
}
