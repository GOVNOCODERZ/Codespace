using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог создания и редактирования заказа поставщику с позициями.
/// Поддерживает режим формирования заказа по дефициту ТМЦ.
/// </summary>
public sealed class OrderEditForm : Form
{
    private readonly OrderRepository _orderRepo;
    private readonly SupplierRepository _supplierRepo;
    private readonly MaterialRepository _materialRepo;
    private readonly PurchaseOrder _order;
    private readonly bool _isEditMode;

    private readonly TextBox _txtNumber;
    private readonly ComboBox _cmbSupplier;
    private readonly DateTimePicker _dtpOrderDate;
    private readonly DateTimePicker _dtpExpectedDate;
    private readonly ComboBox _cmbStatus;
    private readonly Label _lblTotalAmount;
    private readonly TextBox _txtComment;

    private readonly ComboBox _cmbMaterial;
    private readonly NumericUpDown _numQty;
    private readonly NumericUpDown _numPrice;
    private readonly Button _btnAddOrUpdateItem;
    private readonly Button _btnRemoveItem;
    private readonly DataGridView _itemsGrid;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    private readonly List<OrderItem> _items = [];
    private Dictionary<int, MaterialStockView> _materialsById = [];
    private bool _isLoadingLookups;

    public OrderEditForm(
        DbConnectionFactory factory,
        User currentUser,
        PurchaseOrder? existing = null,
        IEnumerable<OrderItem>? initialItems = null,
        string? defaultComment = null)
    {
        _orderRepo = new OrderRepository(factory);
        _supplierRepo = new SupplierRepository(factory);
        _materialRepo = new MaterialRepository(factory);
        _isEditMode = existing is not null;

        _order = existing is null
            ? new PurchaseOrder
            {
                IdUser = currentUser.IdUser,
                OrderDate = DateTime.Today,
                ExpectedDate = DateTime.Today.AddDays(7),
                Status = "Черновик",
                Comment = defaultComment
            }
            : new PurchaseOrder
            {
                IdOrder = existing.IdOrder,
                OrderNumber = existing.OrderNumber,
                IdSupplier = existing.IdSupplier,
                IdUser = existing.IdUser,
                OrderDate = existing.OrderDate,
                ExpectedDate = existing.ExpectedDate,
                Status = existing.Status,
                TotalAmount = existing.TotalAmount,
                Comment = existing.Comment
            };

        if (initialItems is not null)
        {
            foreach (var item in initialItems)
            {
                _items.Add(new OrderItem
                {
                    IdOrderItem = item.IdOrderItem,
                    IdOrder = item.IdOrder,
                    IdMaterial = item.IdMaterial,
                    MaterialSku = item.MaterialSku,
                    MaterialName = item.MaterialName,
                    Unit = item.Unit,
                    QtyOrdered = item.QtyOrdered,
                    QtyReceived = item.QtyReceived,
                    UnitPrice = item.UnitPrice
                });
            }
        }

        Text = _isEditMode
            ? $"Редактирование заказа {_order.OrderNumber}"
            : initialItems is not null
                ? "Новый заказ по дефициту ТМЦ"
                : "Новый заказ поставщику";
        Size = new Size(880, 640);
        MinimumSize = new Size(800, 580);
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.Sizable;
        Font = new Font("Segoe UI", 9.5f);
        BackColor = Color.White;

        var headerPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 162,
            Padding = new Padding(16, 12, 16, 8),
            BackColor = UiHelper.CanvasBg
        };

        var lblNumber = new Label { Text = "Номер заказа *:", Location = new Point(16, 15), Size = new Size(120, 22) };
        _txtNumber = new TextBox { Location = new Point(140, 12), Width = 170, MaxLength = 30 };

        var lblSupplier = new Label { Text = "Поставщик *:", Location = new Point(330, 15), Size = new Size(100, 22) };
        _cmbSupplier = new ComboBox
        {
            Location = new Point(435, 12),
            Width = 405,
            DropDownStyle = ComboBoxStyle.DropDownList,
            Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
        };

        var lblOrderDate = new Label { Text = "Дата заказа *:", Location = new Point(16, 51), Size = new Size(120, 22) };
        _dtpOrderDate = new DateTimePicker
        {
            Location = new Point(140, 48),
            Width = 170,
            Format = DateTimePickerFormat.Short,
            Value = _order.OrderDate
        };

        var lblExpectedDate = new Label { Text = "План поставки *:", Location = new Point(330, 51), Size = new Size(115, 22) };
        _dtpExpectedDate = new DateTimePicker
        {
            Location = new Point(450, 48),
            Width = 135,
            Format = DateTimePickerFormat.Short,
            Value = _order.ExpectedDate
        };

        var lblStatus = new Label { Text = "Статус:", Location = new Point(600, 51), Size = new Size(55, 22) };
        _cmbStatus = new ComboBox
        {
            Location = new Point(660, 48),
            Width = 180,
            DropDownStyle = ComboBoxStyle.DropDownList,
            Anchor = AnchorStyles.Top | AnchorStyles.Right
        };
        _cmbStatus.Items.AddRange(["Черновик", "Отправлен", "Частично поставлен", "Поставлен", "Отменён"]);
        _cmbStatus.SelectedItem = _order.Status;
        if (_cmbStatus.SelectedIndex < 0) _cmbStatus.SelectedIndex = 0;

        var lblComment = new Label { Text = "Комментарий:", Location = new Point(16, 87), Size = new Size(120, 22) };
        _txtComment = new TextBox
        {
            Location = new Point(140, 84),
            Size = new Size(460, 58),
            Multiline = true,
            MaxLength = 255,
            Text = _order.Comment ?? string.Empty,
            Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
        };

        _lblTotalAmount = new Label
        {
            Location = new Point(615, 88),
            Size = new Size(225, 50),
            Anchor = AnchorStyles.Top | AnchorStyles.Right,
            TextAlign = ContentAlignment.MiddleRight,
            Font = new Font("Segoe UI", 11f, FontStyle.Bold),
            ForeColor = UiHelper.PrimaryBlue
        };

        headerPanel.Controls.AddRange(
        [
            lblNumber, _txtNumber,
            lblSupplier, _cmbSupplier,
            lblOrderDate, _dtpOrderDate,
            lblExpectedDate, _dtpExpectedDate,
            lblStatus, _cmbStatus,
            lblComment, _txtComment, _lblTotalAmount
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
            Width = 280,
            DropDownStyle = ComboBoxStyle.DropDownList,
            Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
        };
        _cmbMaterial.SelectedIndexChanged += CmbMaterial_SelectedIndexChanged;

        var lblQty = new Label { Text = "Кол-во:", Location = new Point(382, 16), AutoSize = true, Anchor = AnchorStyles.Top | AnchorStyles.Right };
        _numQty = new NumericUpDown
        {
            Location = new Point(438, 13),
            Width = 85,
            DecimalPlaces = 3,
            Minimum = 0.001m,
            Maximum = 999999999m,
            Value = 1m,
            Anchor = AnchorStyles.Top | AnchorStyles.Right
        };

        var lblPrice = new Label { Text = "Цена:", Location = new Point(530, 16), AutoSize = true, Anchor = AnchorStyles.Top | AnchorStyles.Right };
        _numPrice = new NumericUpDown
        {
            Location = new Point(574, 13),
            Width = 90,
            DecimalPlaces = 2,
            Minimum = 0.01m,
            Maximum = 999999999m,
            Value = 1m,
            Anchor = AnchorStyles.Top | AnchorStyles.Right
        };

        _btnAddOrUpdateItem = UiHelper.CreateButton("Добавить / Обн.", UiHelper.SuccessGreen, Color.White, 118, 29);
        _btnAddOrUpdateItem.Location = new Point(672, 12);
        _btnAddOrUpdateItem.Anchor = AnchorStyles.Top | AnchorStyles.Right;
        _btnAddOrUpdateItem.Click += BtnAddOrUpdateItem_Click;

        _btnRemoveItem = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 75, 29);
        _btnRemoveItem.Location = new Point(794, 12);
        _btnRemoveItem.Anchor = AnchorStyles.Top | AnchorStyles.Right;
        _btnRemoveItem.Click += BtnRemoveItem_Click;

        itemEntryPanel.Controls.AddRange(
        [
            lblMat, _cmbMaterial,
            lblQty, _numQty,
            lblPrice, _numPrice,
            _btnAddOrUpdateItem, _btnRemoveItem
        ]);

        _itemsGrid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_itemsGrid);
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.MaterialSku), "Артикул", 105);
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.MaterialName), "Материал", 250, fill: true);
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.Unit), "Ед.", 55, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.QtyOrdered), "Заказано", 95, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.QtyReceived), "Принято", 95, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.UnitPrice), "Цена, руб.", 100, DataGridViewContentAlignment.MiddleRight, "N2");
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.LineTotal), "Сумма, руб.", 115, DataGridViewContentAlignment.MiddleRight, "N2");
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

        _btnSave = UiHelper.CreateButton("Сохранить заказ", UiHelper.PrimaryBlue, Color.White, 150);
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
        _isLoadingLookups = true;
        try
        {
            _txtNumber.Text = _isEditMode
                ? _order.OrderNumber
                : _orderRepo.GenerateNextOrderNumber();

            var suppliers = _supplierRepo.GetAll();
            _cmbSupplier.Items.Clear();
            foreach (var s in suppliers)
            {
                _cmbSupplier.Items.Add(new ComboItem<int>(s.IdSupplier, $"{s.SupplierName} (рейтинг {s.Rating:N2})"));
            }

            if (_cmbSupplier.Items.Count > 0)
            {
                var idx = suppliers.FindIndex(s => s.IdSupplier == _order.IdSupplier);
                _cmbSupplier.SelectedIndex = idx >= 0 ? idx : 0;
            }

            var materials = _materialRepo.GetAllStock();
            _materialsById = materials.ToDictionary(m => m.IdMaterial);
            _cmbMaterial.Items.Clear();
            foreach (var m in materials)
            {
                _cmbMaterial.Items.Add(new ComboItem<int>(
                    m.IdMaterial,
                    $"{m.Sku} — {m.MaterialName} ({m.Unit})"));
            }

            if (_cmbMaterial.Items.Count > 0)
            {
                _cmbMaterial.SelectedIndex = 0;
            }
        }
        finally
        {
            _isLoadingLookups = false;
        }

        UpdatePriceFromSelectedMaterial();
    }

    private void CmbMaterial_SelectedIndexChanged(object? sender, EventArgs e)
    {
        if (!_isLoadingLookups)
        {
            UpdatePriceFromSelectedMaterial();
        }
    }

    private void UpdatePriceFromSelectedMaterial()
    {
        if (_cmbMaterial.SelectedItem is ComboItem<int> selectedMat &&
            _materialsById.TryGetValue(selectedMat.Value, out var mat))
        {
            UiHelper.SetNumericValue(_numPrice, mat.UnitPrice > 0 ? mat.UnitPrice : 1.00m);
        }
    }

    private void BindItemsGrid(int? selectMaterialId = null)
    {
        _itemsGrid.DataSource = null;
        _itemsGrid.DataSource = new SortableBindingList<OrderItem>(_items);

        var total = _items.Sum(i => i.LineTotal);
        _lblTotalAmount.Text = $"Итого по заказу:\n{total:N2} руб.";

        if (selectMaterialId.HasValue)
        {
            foreach (DataGridViewRow row in _itemsGrid.Rows)
            {
                if (row.DataBoundItem is OrderItem item && item.IdMaterial == selectMaterialId.Value)
                {
                    row.Selected = true;
                    break;
                }
            }
        }
    }

    private void ItemsGrid_SelectionChanged(object? sender, EventArgs e)
    {
        if (_itemsGrid.CurrentRow?.DataBoundItem is not OrderItem item)
        {
            return;
        }

        _isLoadingLookups = true;
        try
        {
            for (var i = 0; i < _cmbMaterial.Items.Count; i++)
            {
                if (_cmbMaterial.Items[i] is ComboItem<int> ci && ci.Value == item.IdMaterial)
                {
                    _cmbMaterial.SelectedIndex = i;
                    break;
                }
            }
        }
        finally
        {
            _isLoadingLookups = false;
        }

        UiHelper.SetNumericValue(_numQty, item.QtyOrdered);
        UiHelper.SetNumericValue(_numPrice, item.UnitPrice);
    }

    private void BtnAddOrUpdateItem_Click(object? sender, EventArgs e)
    {
        if (_cmbMaterial.SelectedItem is not ComboItem<int> selectedMat)
        {
            MessageBox.Show(this, "Выберите материал.", "Позиции заказа", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        var qty = _numQty.Value;
        var price = _numPrice.Value;
        if (qty <= 0 || price <= 0)
        {
            MessageBox.Show(this, "Количество и цена должны быть больше нуля.", "Позиции заказа", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        var mat = _materialsById[selectedMat.Value];
        var existing = _items.FirstOrDefault(i => i.IdMaterial == mat.IdMaterial);

        if (existing is not null)
        {
            if (qty < existing.QtyReceived)
            {
                MessageBox.Show(
                    this,
                    $"Заказанное количество не может быть меньше уже принятого ({existing.QtyReceived:N3}).",
                    "Позиции заказа",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Warning);
                return;
            }

            existing.QtyOrdered = qty;
            existing.UnitPrice = price;
        }
        else
        {
            _items.Add(new OrderItem
            {
                IdMaterial = mat.IdMaterial,
                MaterialSku = mat.Sku,
                MaterialName = mat.MaterialName,
                Unit = mat.Unit,
                QtyOrdered = qty,
                QtyReceived = 0m,
                UnitPrice = price
            });
        }

        BindItemsGrid(mat.IdMaterial);
    }

    private void BtnRemoveItem_Click(object? sender, EventArgs e)
    {
        if (_itemsGrid.CurrentRow?.DataBoundItem is not OrderItem selected)
        {
            return;
        }

        if (selected.QtyReceived > 0)
        {
            MessageBox.Show(
                this,
                "Нельзя удалить позицию, по которой уже принята поставка на склад.",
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
        var selectedSupplier = _cmbSupplier.SelectedItem as ComboItem<int>;
        _order.OrderNumber = _txtNumber.Text.Trim();
        _order.IdSupplier = selectedSupplier?.Value ?? 0;
        _order.OrderDate = _dtpOrderDate.Value.Date;
        _order.ExpectedDate = _dtpExpectedDate.Value.Date;
        _order.Status = _cmbStatus.SelectedItem?.ToString() ?? "Черновик";
        _order.Comment = InputValidator.NullIfWhiteSpace(_txtComment.Text);

        var validation = InputValidator.ValidateOrder(_order, _items);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            if (_isEditMode)
            {
                _orderRepo.UpdateWithItems(_order, _items);
            }
            else
            {
                _order.IdOrder = _orderRepo.CreateWithItems(_order, _items);
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка сохранения заказа");
        }
    }
}
