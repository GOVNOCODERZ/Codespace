using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Склад и номенклатура»: поиск, фильтрация, подсветка дефицита и CRUD материалов/категорий.
/// </summary>
public sealed class MaterialsControl : UserControl, ISectionView
{
    private readonly DbConnectionFactory _factory;
    private readonly MaterialRepository _repo;
    private readonly MaterialPhotoService _photoService;
    private readonly User _currentUser;
    private readonly bool _canManage;

    private readonly TextBox _txtSearch;
    private readonly ComboBox _cmbCategory;
    private readonly ComboBox _cmbUnit;
    private readonly CheckBox _chkOnlyDeficit;
    private readonly CheckBox _chkMinPrice;
    private readonly NumericUpDown _numMinPrice;
    private readonly CheckBox _chkMaxPrice;
    private readonly NumericUpDown _numMaxPrice;

    private readonly Button _btnAdd;
    private readonly Button _btnEdit;
    private readonly Button _btnDelete;
    private readonly Button _btnCategories;
    private readonly Button _btnImportPhotos;
    private readonly Button _btnRefresh;
    private readonly Label _lblSummary;
    private readonly SplitContainer _split;
    private readonly DataGridView _grid;
    private readonly MaterialCardPanel _card;
    private readonly System.Windows.Forms.Timer _cardDebounceTimer;

    private bool _isBinding;
    private bool _cardSizedOnce;

    public MaterialsControl(DbConnectionFactory factory, User currentUser)
    {
        _factory = factory;
        _repo = new MaterialRepository(factory);
        _photoService = new MaterialPhotoService(factory, PhotoStorageService.CreateDefault());
        _currentUser = currentUser;
        _canManage = RolePermissions.CanManageMaterials(currentUser.RoleCode);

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
            Width = 230,
            PlaceholderText = "Артикул, наименование, описание..."
        };
        _txtSearch.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                LoadMaterials();
            }
        };

        var lblCat = new Label { Text = "Категория:", Location = new Point(304, 14), AutoSize = true };
        _cmbCategory = new ComboBox
        {
            Location = new Point(378, 11),
            Width = 190,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbCategory.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadMaterials();
        };

        var lblUnit = new Label { Text = "Ед.:", Location = new Point(580, 14), AutoSize = true };
        _cmbUnit = new ComboBox
        {
            Location = new Point(612, 11),
            Width = 90,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbUnit.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadMaterials();
        };

        _chkOnlyDeficit = new CheckBox
        {
            Text = "Только дефицит",
            Location = new Point(718, 13),
            AutoSize = true,
            ForeColor = UiHelper.DeficitCriticalFore,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };
        _chkOnlyDeficit.CheckedChanged += (_, _) => LoadMaterials();

        _chkMinPrice = new CheckBox { Text = "Цена от:", Location = new Point(12, 47), AutoSize = true };
        _numMinPrice = new NumericUpDown
        {
            Location = new Point(92, 44),
            Width = 100,
            DecimalPlaces = 2,
            Minimum = 0m,
            Maximum = 999999999m,
            Enabled = false
        };
        _chkMinPrice.CheckedChanged += (_, _) => _numMinPrice.Enabled = _chkMinPrice.Checked;

        _chkMaxPrice = new CheckBox { Text = "до:", Location = new Point(204, 47), AutoSize = true };
        _numMaxPrice = new NumericUpDown
        {
            Location = new Point(248, 44),
            Width = 100,
            DecimalPlaces = 2,
            Minimum = 0m,
            Maximum = 999999999m,
            Value = 10000m,
            Enabled = false
        };
        _chkMaxPrice.CheckedChanged += (_, _) => _numMaxPrice.Enabled = _chkMaxPrice.Checked;

        var btnFind = UiHelper.CreateButton("Найти", UiHelper.PrimaryBlue, Color.White, 95, 28);
        btnFind.Location = new Point(365, 42);
        btnFind.Click += (_, _) => LoadMaterials();

        var btnReset = UiHelper.CreateSecondaryButton("Сбросить", 95, 28);
        btnReset.Location = new Point(468, 42);
        btnReset.Click += (_, _) => ResetFilters();

        var lblLegend = new Label
        {
            Text = "■ ниже мин. остатка   ■ на границе минимума",
            Location = new Point(580, 47),
            AutoSize = true,
            ForeColor = UiHelper.MutedText,
            Font = new Font("Segoe UI", 8.5f)
        };

        filterPanel.Controls.AddRange(
        [
            lblSearch, _txtSearch,
            lblCat, _cmbCategory,
            lblUnit, _cmbUnit,
            _chkOnlyDeficit,
            _chkMinPrice, _numMinPrice,
            _chkMaxPrice, _numMaxPrice,
            btnFind, btnReset, lblLegend
        ]);

        var actionPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 46,
            Padding = new Padding(0, 8, 0, 6)
        };

        _btnAdd = UiHelper.CreateButton("Добавить ТМЦ", UiHelper.SuccessGreen, Color.White, 130);
        _btnAdd.Location = new Point(0, 7);
        _btnAdd.Visible = _canManage;
        _btnAdd.Click += (_, _) => AddMaterial();

        _btnEdit = UiHelper.CreateButton("Редактировать", UiHelper.PrimaryBlue, Color.White, 125);
        _btnEdit.Location = new Point(138, 7);
        _btnEdit.Visible = _canManage;
        _btnEdit.Click += (_, _) => EditSelectedMaterial();

        _btnDelete = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 100);
        _btnDelete.Location = new Point(271, 7);
        _btnDelete.Visible = _canManage;
        _btnDelete.Click += (_, _) => DeleteSelectedMaterial();

        _btnCategories = UiHelper.CreateSecondaryButton("Категории...", 105);
        _btnCategories.Location = new Point(379, 7);
        _btnCategories.Visible = _canManage;
        _btnCategories.Click += (_, _) => OpenCategoriesDialog();

        _btnImportPhotos = UiHelper.CreateSecondaryButton("Импорт фото...", 115);
        _btnImportPhotos.Location = new Point(492, 7);
        _btnImportPhotos.Visible = _canManage;
        _btnImportPhotos.Click += (_, _) => ImportPhotosFromFolder();

        _btnRefresh = UiHelper.CreateSecondaryButton("Обновить", 105);
        _btnRefresh.Location = new Point(_canManage ? 615 : 0, 7);
        _btnRefresh.Click += (_, _) => RefreshData();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 340,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange(
        [
            _btnAdd, _btnEdit, _btnDelete, _btnCategories, _btnImportPhotos, _btnRefresh, _lblSummary
        ]);

        _cardDebounceTimer = new System.Windows.Forms.Timer { Interval = 150 };
        _cardDebounceTimer.Tick += (_, _) =>
        {
            _cardDebounceTimer.Stop();
            if (_split is not null && _card is not null && !_split.Panel2Collapsed &&
                _grid?.CurrentRow?.DataBoundItem is MaterialStockView current)
            {
                _card.ShowMaterial(current);
            }
        };

        _grid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_grid);
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.Sku), "Артикул", 105);
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.MaterialName), "Наименование", 230);
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.CategoryName), "Категория", 145);
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.Unit), "Ед.", 55, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.CurrentStock), "Остаток", 95, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.MinStock), "Мин. остаток", 105, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.DeficitQty), "Дефицит", 90, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.UnitPrice), "Цена, руб.", 100, DataGridViewContentAlignment.MiddleRight, "N2");
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.StockValue), "Стоимость, руб.", 115, DataGridViewContentAlignment.MiddleRight, "N2");
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.PhotosCount), "Фото", 60, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_grid, nameof(MaterialStockView.Description), "Описание / ГОСТ", 180, fill: true);

        _card = new MaterialCardPanel(_factory, _currentUser, _photoService) { Dock = DockStyle.Fill };
        _card.CloseRequested += (_, _) => _split!.Panel2Collapsed = true;
        _card.EditRequested += (_, _) => EditSelectedMaterial();
        _card.PhotosChanged += (_, _) => LoadMaterials(_card.CurrentMaterialId);

        _split = new SplitContainer
        {
            Dock = DockStyle.Fill,
            Orientation = Orientation.Vertical,
            FixedPanel = FixedPanel.Panel2,
            SplitterWidth = 6,
            BackColor = UiHelper.BorderColor,
            Panel2Collapsed = true
        };
        _split.Panel1.Controls.Add(_grid);
        _split.Panel2.Controls.Add(_card);

        _grid.CellFormatting += Grid_CellFormatting;
        _grid.CellClick += (_, e) =>
        {
            if (e.RowIndex >= 0 && _grid.Rows[e.RowIndex].DataBoundItem is MaterialStockView clicked)
            {
                OpenCardFor(clicked);
            }
        };
        _grid.SelectionChanged += (_, _) =>
        {
            UpdateActionButtons();
            if (!_isBinding && !_split.Panel2Collapsed)
            {
                _cardDebounceTimer.Stop();
                _cardDebounceTimer.Start();
            }
        };
        _grid.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0 && _canManage)
            {
                EditSelectedMaterial();
            }
        };

        Controls.Add(_split);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        Disposed += (_, _) => _cardDebounceTimer.Dispose();

        LoadFilterLookups();
        LoadMaterials();
    }

    public void RefreshData()
    {
        LoadFilterLookups();
        LoadMaterials();
    }

    private void LoadFilterLookups()
    {
        try
        {
            _isBinding = true;
            var prevCategoryId = (_cmbCategory.SelectedItem as ComboItem<int?>)?.Value;
            var prevUnit = (_cmbUnit.SelectedItem as ComboItem<string?>)?.Value;

            _cmbCategory.Items.Clear();
            _cmbCategory.Items.Add(new ComboItem<int?>(null, "Все категории"));
            foreach (var cat in _repo.GetCategories())
            {
                _cmbCategory.Items.Add(new ComboItem<int?>(cat.IdCategory, cat.CategoryName));
            }
            _cmbCategory.SelectedIndex = 0;
            if (prevCategoryId.HasValue)
            {
                for (var i = 0; i < _cmbCategory.Items.Count; i++)
                {
                    if (((ComboItem<int?>)_cmbCategory.Items[i]!).Value == prevCategoryId)
                    {
                        _cmbCategory.SelectedIndex = i;
                        break;
                    }
                }
            }

            _cmbUnit.Items.Clear();
            _cmbUnit.Items.Add(new ComboItem<string?>(null, "Все"));
            foreach (var unit in _repo.GetDistinctUnits())
            {
                _cmbUnit.Items.Add(new ComboItem<string?>(unit, unit));
            }
            _cmbUnit.SelectedIndex = 0;
            if (!string.IsNullOrEmpty(prevUnit))
            {
                for (var i = 0; i < _cmbUnit.Items.Count; i++)
                {
                    if (string.Equals(((ComboItem<string?>)_cmbUnit.Items[i]!).Value, prevUnit, StringComparison.OrdinalIgnoreCase))
                    {
                        _cmbUnit.SelectedIndex = i;
                        break;
                    }
                }
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки фильтров");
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
        _cmbCategory.SelectedIndex = 0;
        _cmbUnit.SelectedIndex = 0;
        _chkOnlyDeficit.Checked = false;
        _chkMinPrice.Checked = false;
        _chkMaxPrice.Checked = false;
        _isBinding = false;
        LoadMaterials();
    }

    private void LoadMaterials(int? selectId = null)
    {
        try
        {
            var selectedBefore = selectId ?? (_grid.CurrentRow?.DataBoundItem as MaterialStockView)?.IdMaterial;

            var idCategory = (_cmbCategory.SelectedItem as ComboItem<int?>)?.Value;
            var unit = (_cmbUnit.SelectedItem as ComboItem<string?>)?.Value;
            decimal? minPrice = _chkMinPrice.Checked ? _numMinPrice.Value : null;
            decimal? maxPrice = _chkMaxPrice.Checked ? _numMaxPrice.Value : null;

            var list = _repo.GetAllStock(
                _txtSearch.Text,
                idCategory,
                unit,
                _chkOnlyDeficit.Checked,
                minPrice,
                maxPrice);

            _isBinding = true;
            _grid.DataSource = new SortableBindingList<MaterialStockView>(list);

            if (selectedBefore.HasValue)
            {
                foreach (DataGridViewRow row in _grid.Rows)
                {
                    if (row.DataBoundItem is MaterialStockView item && item.IdMaterial == selectedBefore.Value)
                    {
                        row.Selected = true;
                        break;
                    }
                }
            }

            var deficitCount = list.Count(m => m.IsDeficit);
            var totalValue = list.Sum(m => m.StockValue);
            _lblSummary.Text = $"Позиций: {list.Count}  |  Дефицит: {deficitCount}  |  Итого: {totalValue:N2} руб.";
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки номенклатуры");
        }
        finally
        {
            _isBinding = false;
            UpdateActionButtons();
            if (!_split.Panel2Collapsed)
            {
                if (_grid.CurrentRow?.DataBoundItem is MaterialStockView current)
                {
                    _card.ShowMaterial(current);
                }
                else
                {
                    _card.Clear();
                    _split.Panel2Collapsed = true;
                }
            }
        }
    }

    private void OpenCardFor(MaterialStockView item)
    {
        if (_split.Panel2Collapsed)
        {
            _split.Panel2Collapsed = false;
            if (!_cardSizedOnce && _split.Width > 0)
            {
                const int targetMin2 = 330;
                if (_split.Width > _split.Panel1MinSize + targetMin2 + _split.SplitterWidth)
                {
                    var desired = _split.Width - 380 - _split.SplitterWidth;
                    var min = _split.Panel1MinSize;
                    var max = _split.Width - targetMin2 - _split.SplitterWidth;
                    _split.SplitterDistance = Math.Clamp(desired, min, max);
                    _split.Panel2MinSize = targetMin2;
                    _cardSizedOnce = true;
                }
            }
        }

        _cardDebounceTimer.Stop();
        _card.ShowMaterial(item);
    }

    private void Grid_CellFormatting(object? sender, DataGridViewCellFormattingEventArgs e)
    {
        if (e.RowIndex < 0 || _grid.Rows[e.RowIndex].DataBoundItem is not MaterialStockView item || e.CellStyle is null)
        {
            return;
        }

        if (item.CurrentStock < item.MinStock)
        {
            e.CellStyle.BackColor = UiHelper.DeficitCriticalBack;
            e.CellStyle.ForeColor = UiHelper.DeficitCriticalFore;
        }
        else if (item.IsDeficit)
        {
            e.CellStyle.BackColor = UiHelper.DeficitWarningBack;
            e.CellStyle.ForeColor = UiHelper.DeficitWarningFore;
        }

        if (_grid.Columns[e.ColumnIndex].DataPropertyName == nameof(MaterialStockView.PhotosCount) &&
            item.PhotosCount == 0)
        {
            e.Value = "—";
            e.FormattingApplied = true;
        }
    }

    private void UpdateActionButtons()
    {
        var hasRow = _grid.CurrentRow?.DataBoundItem is MaterialStockView;
        _btnEdit.Enabled = _canManage && hasRow;
        _btnDelete.Enabled = _canManage && hasRow;
    }

    private void AddMaterial()
    {
        using var form = new MaterialEditForm(_factory);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            RefreshData();
        }
    }

    private void EditSelectedMaterial()
    {
        if (_grid.CurrentRow?.DataBoundItem is not MaterialStockView selected)
        {
            return;
        }

        try
        {
            var entity = _repo.GetById(selected.IdMaterial);
            if (entity is null)
            {
                MessageBox.Show(this, "Материал не найден в базе данных.", "Информация", MessageBoxButtons.OK, MessageBoxIcon.Information);
                LoadMaterials();
                return;
            }

            using var form = new MaterialEditForm(_factory, entity);
            if (form.ShowDialog(this) == DialogResult.OK)
            {
                LoadFilterLookups();
                LoadMaterials(entity.IdMaterial);
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка открытия материала");
        }
    }

    private void DeleteSelectedMaterial()
    {
        if (_grid.CurrentRow?.DataBoundItem is not MaterialStockView selected)
        {
            return;
        }

        var confirm = MessageBox.Show(
            this,
            $"Удалить материал «{selected.MaterialName}» (арт. {selected.Sku})?",
            "Подтверждение удаления",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            var photoPaths = _photoService.GetByMaterial(selected.IdMaterial)
                .Select(p => p.FilePath)
                .ToList();

            _repo.DeleteMaterial(selected.IdMaterial);
            _photoService.DeleteAllFilesForMaterial(photoPaths);

            LoadFilterLookups();
            LoadMaterials();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка удаления материала");
        }
    }

    private void ImportPhotosFromFolder()
    {
        using var dlg = new FolderBrowserDialog
        {
            Description = "Папка с фото, имена файлов = артикул, например МЕТ-001.jpg, МЕТ-001_2.jpg",
            UseDescriptionForTitle = true
        };

        if (dlg.ShowDialog(this) != DialogResult.OK)
        {
            return;
        }

        try
        {
            var materials = _repo.GetAllStock();
            var result = _photoService.ImportFromFolder(dlg.SelectedPath, materials, _currentUser.IdUser);

            var message = $"Загружено: {result.Added}, пропущено: {result.Skipped.Count}";
            if (result.Skipped.Count > 0)
            {
                var preview = result.Skipped.Take(15).ToList();
                message += "\n\nПричины пропуска:\n" + string.Join("\n", preview);
                if (result.Skipped.Count > 15)
                {
                    message += $"\n...и ещё {result.Skipped.Count - 15}";
                }
            }

            MessageBox.Show(this, message, "Импорт фотографий", MessageBoxButtons.OK, MessageBoxIcon.Information);
            RefreshData();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка импорта фотографий");
        }
    }

    private void OpenCategoriesDialog()
    {
        using var form = new CategoriesForm(_factory);
        form.ShowDialog(this);
        RefreshData();
    }
}
