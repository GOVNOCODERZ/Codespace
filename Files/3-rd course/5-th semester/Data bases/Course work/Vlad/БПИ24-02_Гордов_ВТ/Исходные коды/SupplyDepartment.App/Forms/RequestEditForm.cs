using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог создания и редактирования заявки подразделения с позициями.
/// </summary>
public sealed class RequestEditForm : Form
{
    private readonly RequestRepository _requestRepo;
    private readonly DepartmentRepository _deptRepo;
    private readonly MaterialRepository _materialRepo;
    private readonly SupplyRequest _request;
    private readonly bool _isEditMode;

    private readonly TextBox _txtNumber;
    private readonly ComboBox _cmbDepartment;
    private readonly DateTimePicker _dtpRequestDate;
    private readonly DateTimePicker _dtpNeededDate;
    private readonly ComboBox _cmbStatus;
    private readonly TextBox _txtComment;

    private readonly ComboBox _cmbMaterial;
    private readonly NumericUpDown _numQty;
    private readonly Button _btnAddOrUpdateItem;
    private readonly Button _btnRemoveItem;
    private readonly DataGridView _itemsGrid;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    private readonly List<RequestItem> _items = [];
    private Dictionary<int, MaterialStockView> _materialsById = [];

    public RequestEditForm(
        DbConnectionFactory factory,
        User currentUser,
        SupplyRequest? existing = null,
        IEnumerable<RequestItem>? existingItems = null)
    {
        _requestRepo = new RequestRepository(factory);
        _deptRepo = new DepartmentRepository(factory);
        _materialRepo = new MaterialRepository(factory);
        _isEditMode = existing is not null;

        _request = existing is null
            ? new SupplyRequest
            {
                IdUser = currentUser.IdUser,
                RequestDate = DateTime.Today,
                NeededDate = DateTime.Today.AddDays(7),
                Status = "Новая"
            }
            : new SupplyRequest
            {
                IdRequest = existing.IdRequest,
                RequestNumber = existing.RequestNumber,
                IdDepartment = existing.IdDepartment,
                IdUser = existing.IdUser,
                RequestDate = existing.RequestDate,
                NeededDate = existing.NeededDate,
                Status = existing.Status,
                Comment = existing.Comment
            };

        if (existingItems is not null)
        {
            foreach (var item in existingItems)
            {
                _items.Add(new RequestItem
                {
                    IdRequestItem = item.IdRequestItem,
                    IdRequest = item.IdRequest,
                    IdMaterial = item.IdMaterial,
                    MaterialSku = item.MaterialSku,
                    MaterialName = item.MaterialName,
                    Unit = item.Unit,
                    CurrentStock = item.CurrentStock,
                    QtyRequested = item.QtyRequested,
                    QtyIssued = item.QtyIssued
                });
            }
        }

        Text = _isEditMode ? $"Редактирование заявки {_request.RequestNumber}" : "Новая заявка подразделения";
        Size = new Size(820, 620);
        MinimumSize = new Size(760, 560);
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.Sizable;
        Font = new Font("Segoe UI", 9.5f);
        BackColor = Color.White;

        var headerPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 158,
            Padding = new Padding(16, 12, 16, 8),
            BackColor = UiHelper.CanvasBg
        };

        var lblNumber = new Label { Text = "Номер заявки *:", Location = new Point(16, 15), Size = new Size(125, 22) };
        _txtNumber = new TextBox { Location = new Point(145, 12), Width = 175, MaxLength = 30 };

        var lblDept = new Label { Text = "Подразделение *:", Location = new Point(340, 15), Size = new Size(130, 22) };
        _cmbDepartment = new ComboBox
        {
            Location = new Point(475, 12),
            Width = 305,
            DropDownStyle = ComboBoxStyle.DropDownList,
            Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
        };

        var lblReqDate = new Label { Text = "Дата заявки *:", Location = new Point(16, 51), Size = new Size(125, 22) };
        _dtpRequestDate = new DateTimePicker
        {
            Location = new Point(145, 48),
            Width = 175,
            Format = DateTimePickerFormat.Short,
            Value = _request.RequestDate
        };

        var lblNeededDate = new Label { Text = "Требуемая дата *:", Location = new Point(340, 51), Size = new Size(130, 22) };
        _dtpNeededDate = new DateTimePicker
        {
            Location = new Point(475, 48),
            Width = 140,
            Format = DateTimePickerFormat.Short,
            Value = _request.NeededDate
        };

        var lblStatus = new Label { Text = "Статус:", Location = new Point(628, 51), Size = new Size(55, 22) };
        _cmbStatus = new ComboBox
        {
            Location = new Point(685, 48),
            Width = 95,
            DropDownStyle = ComboBoxStyle.DropDownList,
            Anchor = AnchorStyles.Top | AnchorStyles.Right
        };
        _cmbStatus.Items.AddRange(["Новая", "Согласована", "В закупке", "Выполнена", "Отклонена"]);
        _cmbStatus.SelectedItem = _request.Status;
        if (_cmbStatus.SelectedIndex < 0) _cmbStatus.SelectedIndex = 0;

        var lblComment = new Label { Text = "Комментарий:", Location = new Point(16, 87), Size = new Size(125, 22) };
        _txtComment = new TextBox
        {
            Location = new Point(145, 84),
            Size = new Size(635, 56),
            Multiline = true,
            MaxLength = 255,
            Text = _request.Comment ?? string.Empty,
            Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
        };

        headerPanel.Controls.AddRange(
        [
            lblNumber, _txtNumber,
            lblDept, _cmbDepartment,
            lblReqDate, _dtpRequestDate,
            lblNeededDate, _dtpNeededDate,
            lblStatus, _cmbStatus,
            lblComment, _txtComment
        ]);

        var itemEntryPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 56,
            Padding = new Padding(16, 10, 16, 8),
            BackColor = Color.White
        };

        var lblMat = new Label { Text = "Материал:", Location = new Point(16, 16), AutoSize = true };
        _cmbMaterial = new ComboBox
        {
            Location = new Point(92, 13),
            Width = 345,
            DropDownStyle = ComboBoxStyle.DropDownList,
            Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
        };

        var lblQty = new Label { Text = "Кол-во:", Location = new Point(448, 16), AutoSize = true, Anchor = AnchorStyles.Top | AnchorStyles.Right };
        _numQty = new NumericUpDown
        {
            Location = new Point(506, 13),
            Width = 95,
            DecimalPlaces = 3,
            Minimum = 0.001m,
            Maximum = 999999999m,
            Value = 1m,
            Anchor = AnchorStyles.Top | AnchorStyles.Right
        };

        _btnAddOrUpdateItem = UiHelper.CreateButton("Добавить / Обн.", UiHelper.SuccessGreen, Color.White, 120, 29);
        _btnAddOrUpdateItem.Location = new Point(609, 12);
        _btnAddOrUpdateItem.Anchor = AnchorStyles.Top | AnchorStyles.Right;
        _btnAddOrUpdateItem.Click += BtnAddOrUpdateItem_Click;

        _btnRemoveItem = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 80, 29);
        _btnRemoveItem.Location = new Point(734, 12);
        _btnRemoveItem.Anchor = AnchorStyles.Top | AnchorStyles.Right;
        _btnRemoveItem.Click += BtnRemoveItem_Click;

        itemEntryPanel.Controls.AddRange([lblMat, _cmbMaterial, lblQty, _numQty, _btnAddOrUpdateItem, _btnRemoveItem]);

        _itemsGrid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_itemsGrid);
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.MaterialSku), "Артикул", 105);
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.MaterialName), "Материал", 250, fill: true);
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.Unit), "Ед.", 55, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.CurrentStock), "Остаток", 95, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.QtyRequested), "Запрошено", 100, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.QtyIssued), "Выдано", 95, DataGridViewContentAlignment.MiddleRight, "N3");
        _itemsGrid.SelectionChanged += ItemsGrid_SelectionChanged;

        var buttonsPanel = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 52,
            FlowDirection = FlowDirection.RightToLeft,
            Padding = new Padding(16, 8, 16, 10),
            BackColor = UiHelper.CanvasBg
        };

        _btnCancel = UiHelper.CreateSecondaryButton("Отмена", 110);
        _btnCancel.DialogResult = DialogResult.Cancel;

        _btnSave = UiHelper.CreateButton("Сохранить заявку", UiHelper.PrimaryBlue, Color.White, 150);
        _btnSave.Click += BtnSave_Click;

        buttonsPanel.Controls.Add(_btnCancel);
        buttonsPanel.Controls.Add(_btnSave);

        Controls.Add(_itemsGrid);
        Controls.Add(itemEntryPanel);
        Controls.Add(headerPanel);
        Controls.Add(buttonsPanel);

        AcceptButton = _btnSave;
        CancelButton = _btnCancel;

        LoadLookups();
        BindItemsGrid();
    }

    private void LoadLookups()
    {
        _txtNumber.Text = _isEditMode
            ? _request.RequestNumber
            : _requestRepo.GenerateNextRequestNumber();

        var depts = _deptRepo.GetAll();
        _cmbDepartment.Items.Clear();
        foreach (var d in depts)
        {
            _cmbDepartment.Items.Add(new ComboItem<int>(d.IdDepartment, d.DeptName));
        }

        if (_cmbDepartment.Items.Count > 0)
        {
            var idx = depts.FindIndex(d => d.IdDepartment == _request.IdDepartment);
            _cmbDepartment.SelectedIndex = idx >= 0 ? idx : 0;
        }

        var materials = _materialRepo.GetAllStock();
        _materialsById = materials.ToDictionary(m => m.IdMaterial);
        _cmbMaterial.Items.Clear();
        foreach (var m in materials)
        {
            _cmbMaterial.Items.Add(new ComboItem<int>(
                m.IdMaterial,
                $"{m.Sku} — {m.MaterialName} ({m.Unit}, ост. {m.CurrentStock:N2})"));
        }

        if (_cmbMaterial.Items.Count > 0)
        {
            _cmbMaterial.SelectedIndex = 0;
        }
    }

    private void BindItemsGrid(int? selectMaterialId = null)
    {
        _itemsGrid.DataSource = null;
        _itemsGrid.DataSource = new SortableBindingList<RequestItem>(_items);

        if (selectMaterialId.HasValue)
        {
            foreach (DataGridViewRow row in _itemsGrid.Rows)
            {
                if (row.DataBoundItem is RequestItem item && item.IdMaterial == selectMaterialId.Value)
                {
                    row.Selected = true;
                    break;
                }
            }
        }
    }

    private void ItemsGrid_SelectionChanged(object? sender, EventArgs e)
    {
        if (_itemsGrid.CurrentRow?.DataBoundItem is not RequestItem item)
        {
            return;
        }

        for (var i = 0; i < _cmbMaterial.Items.Count; i++)
        {
            if (_cmbMaterial.Items[i] is ComboItem<int> ci && ci.Value == item.IdMaterial)
            {
                _cmbMaterial.SelectedIndex = i;
                break;
            }
        }

        UiHelper.SetNumericValue(_numQty, item.QtyRequested);
    }

    private void BtnAddOrUpdateItem_Click(object? sender, EventArgs e)
    {
        if (_cmbMaterial.SelectedItem is not ComboItem<int> selectedMat)
        {
            MessageBox.Show(this, "Выберите материал.", "Позиции заявки", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        var qty = _numQty.Value;
        if (qty <= 0)
        {
            MessageBox.Show(this, "Количество должно быть больше нуля.", "Позиции заявки", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        var mat = _materialsById[selectedMat.Value];
        var existing = _items.FirstOrDefault(i => i.IdMaterial == mat.IdMaterial);

        if (existing is not null)
        {
            if (qty < existing.QtyIssued)
            {
                MessageBox.Show(
                    this,
                    $"Количество не может быть меньше уже выданного ({existing.QtyIssued:N3}).",
                    "Позиции заявки",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Warning);
                return;
            }

            existing.QtyRequested = qty;
        }
        else
        {
            _items.Add(new RequestItem
            {
                IdMaterial = mat.IdMaterial,
                MaterialSku = mat.Sku,
                MaterialName = mat.MaterialName,
                Unit = mat.Unit,
                CurrentStock = mat.CurrentStock,
                QtyRequested = qty,
                QtyIssued = 0m
            });
        }

        BindItemsGrid(mat.IdMaterial);
    }

    private void BtnRemoveItem_Click(object? sender, EventArgs e)
    {
        if (_itemsGrid.CurrentRow?.DataBoundItem is not RequestItem selected)
        {
            return;
        }

        if (selected.QtyIssued > 0)
        {
            MessageBox.Show(
                this,
                "Нельзя удалить позицию, по которой уже выполнена выдача со склада.",
                "Ограничение",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
            return;
        }

        _items.Remove(selected);
        BindItemsGrid();
    }

    private void BtnSave_Click(object? sender, EventArgs e)
    {
        var selectedDept = _cmbDepartment.SelectedItem as ComboItem<int>;
        _request.RequestNumber = _txtNumber.Text.Trim();
        _request.IdDepartment = selectedDept?.Value ?? 0;
        _request.RequestDate = _dtpRequestDate.Value.Date;
        _request.NeededDate = _dtpNeededDate.Value.Date;
        _request.Status = _cmbStatus.SelectedItem?.ToString() ?? "Новая";
        _request.Comment = InputValidator.NullIfWhiteSpace(_txtComment.Text);

        var validation = InputValidator.ValidateRequest(_request, _items);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            if (_isEditMode)
            {
                _requestRepo.UpdateWithItems(_request, _items);
            }
            else
            {
                _request.IdRequest = _requestRepo.CreateWithItems(_request, _items);
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка сохранения заявки");
        }
    }
}
