using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Заказы поставщикам» (master-detail, заказ по дефициту, смена статуса и приёмка поставки).
/// </summary>
public sealed class OrdersControl : UserControl, ISectionView
{
    private readonly DbConnectionFactory _factory;
    private readonly OrderRepository _repo;
    private readonly SupplierRepository _supplierRepo;
    private readonly MaterialRepository _materialRepo;
    private readonly User _currentUser;
    private readonly bool _canManage;
    private readonly bool _canReceive;

    private readonly TextBox _txtSearch;
    private readonly ComboBox _cmbSupplier;
    private readonly ComboBox _cmbStatus;
    private readonly CheckBox _chkDateFrom;
    private readonly DateTimePicker _dtpFrom;
    private readonly CheckBox _chkDateTo;
    private readonly DateTimePicker _dtpTo;

    private readonly Button _btnCreate;
    private readonly Button _btnDeficitOrder;
    private readonly Button _btnEdit;
    private readonly Button _btnDelete;
    private readonly Button _btnSend;
    private readonly Button _btnCancelOrder;
    private readonly Button _btnRefresh;
    private readonly Button _btnReceiveItem;
    private readonly Label _lblSummary;
    private readonly Label _lblDetailsTitle;

    private readonly SplitContainer _split;
    private readonly DataGridView _ordersGrid;
    private readonly DataGridView _itemsGrid;

    private bool _isBinding;

    public OrdersControl(DbConnectionFactory factory, User currentUser)
    {
        _factory = factory;
        _repo = new OrderRepository(factory);
        _supplierRepo = new SupplierRepository(factory);
        _materialRepo = new MaterialRepository(factory);
        _currentUser = currentUser;
        _canManage = RolePermissions.CanManageOrders(currentUser.RoleCode);
        _canReceive = RolePermissions.CanReceiveOrders(currentUser.RoleCode);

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
            Width = 240,
            PlaceholderText = "Номер, поставщик, ИНН, комментарий..."
        };
        _txtSearch.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                LoadOrders();
            }
        };

        var lblSupplier = new Label { Text = "Поставщик:", Location = new Point(314, 14), AutoSize = true };
        _cmbSupplier = new ComboBox
        {
            Location = new Point(396, 11),
            Width = 235,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbSupplier.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadOrders();
        };

        var lblStatus = new Label { Text = "Статус:", Location = new Point(645, 14), AutoSize = true };
        _cmbStatus = new ComboBox
        {
            Location = new Point(698, 11),
            Width = 165,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbStatus.Items.AddRange(["Все", "Черновик", "Отправлен", "Частично поставлен", "Поставлен", "Отменён"]);
        _cmbStatus.SelectedIndex = 0;
        _cmbStatus.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadOrders();
        };

        _chkDateFrom = new CheckBox { Text = "С:", Location = new Point(12, 47), AutoSize = true };
        _dtpFrom = new DateTimePicker
        {
            Location = new Point(52, 44),
            Width = 120,
            Format = DateTimePickerFormat.Short,
            Value = new DateTime(DateTime.Today.Year, 1, 1),
            Enabled = false
        };
        _chkDateFrom.CheckedChanged += (_, _) => _dtpFrom.Enabled = _chkDateFrom.Checked;

        _chkDateTo = new CheckBox { Text = "По:", Location = new Point(185, 47), AutoSize = true };
        _dtpTo = new DateTimePicker
        {
            Location = new Point(232, 44),
            Width = 120,
            Format = DateTimePickerFormat.Short,
            Value = DateTime.Today,
            Enabled = false
        };
        _chkDateTo.CheckedChanged += (_, _) => _dtpTo.Enabled = _chkDateTo.Checked;

        var btnFind = UiHelper.CreateButton("Найти", UiHelper.PrimaryBlue, Color.White, 95, 28);
        btnFind.Location = new Point(368, 42);
        btnFind.Click += (_, _) => LoadOrders();

        var btnReset = UiHelper.CreateSecondaryButton("Сбросить", 95, 28);
        btnReset.Location = new Point(471, 42);
        btnReset.Click += (_, _) => ResetFilters();

        filterPanel.Controls.AddRange(
        [
            lblSearch, _txtSearch,
            lblSupplier, _cmbSupplier,
            lblStatus, _cmbStatus,
            _chkDateFrom, _dtpFrom,
            _chkDateTo, _dtpTo,
            btnFind, btnReset
        ]);

        var actionPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 46,
            Padding = new Padding(0, 8, 0, 6)
        };

        var x = 0;
        _btnCreate = UiHelper.CreateButton("Создать заказ", UiHelper.SuccessGreen, Color.White, 120);
        _btnCreate.Location = new Point(x, 7);
        _btnCreate.Visible = _canManage;
        _btnCreate.Click += (_, _) => CreateOrder();
        if (_canManage) x += 128;

        _btnDeficitOrder = UiHelper.CreateButton("Заказ по дефициту", UiHelper.WarningAmber, Color.White, 150);
        _btnDeficitOrder.Location = new Point(x, 7);
        _btnDeficitOrder.Visible = _canManage;
        _btnDeficitOrder.Click += (_, _) => CreateOrderFromDeficit();
        if (_canManage) x += 158;

        _btnEdit = UiHelper.CreateButton("Редактировать", UiHelper.PrimaryBlue, Color.White, 118);
        _btnEdit.Location = new Point(x, 7);
        _btnEdit.Visible = _canManage;
        _btnEdit.Click += (_, _) => EditSelectedOrder();
        if (_canManage) x += 126;

        _btnDelete = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 85);
        _btnDelete.Location = new Point(x, 7);
        _btnDelete.Visible = _canManage;
        _btnDelete.Click += (_, _) => DeleteSelectedOrder();
        if (_canManage) x += 93;

        _btnSend = UiHelper.CreateButton("Отправить", UiHelper.PrimaryBlue, Color.White, 95);
        _btnSend.Location = new Point(x, 7);
        _btnSend.Visible = _canManage;
        _btnSend.Click += (_, _) => ChangeStatus("Отправлен");
        if (_canManage) x += 103;

        _btnCancelOrder = UiHelper.CreateButton("Отменить", UiHelper.DangerRed, Color.White, 90);
        _btnCancelOrder.Location = new Point(x, 7);
        _btnCancelOrder.Visible = _canManage;
        _btnCancelOrder.Click += (_, _) => ChangeStatus("Отменён");
        if (_canManage) x += 98;

        _btnRefresh = UiHelper.CreateSecondaryButton("Обновить", 95);
        _btnRefresh.Location = new Point(x, 7);
        _btnRefresh.Click += (_, _) => RefreshData();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 240,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange(
        [
            _btnCreate, _btnDeficitOrder, _btnEdit, _btnDelete,
            _btnSend, _btnCancelOrder, _btnRefresh, _lblSummary
        ]);

        _split = new SplitContainer
        {
            Dock = DockStyle.Fill,
            Orientation = Orientation.Horizontal,
            SplitterWidth = 6,
            BackColor = UiHelper.BorderColor
        };
        _split.SizeChanged += (_, _) => AdjustSplitterDistance();

        _ordersGrid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_ordersGrid);
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.OrderNumber), "Номер", 115);
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.SupplierName), "Поставщик", 200);
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.ManagerName), "Менеджер", 150);
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.OrderDate), "Дата", 90, DataGridViewContentAlignment.MiddleCenter, "dd.MM.yyyy");
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.ExpectedDate), "План", 90, DataGridViewContentAlignment.MiddleCenter, "dd.MM.yyyy");
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.Status), "Статус", 135, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.TotalAmount), "Сумма, руб.", 115, DataGridViewContentAlignment.MiddleRight, "N2");
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.ItemsCount), "Поз.", 50, DataGridViewContentAlignment.MiddleRight);
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.DeliveryPercent), "Поставка, %", 95, DataGridViewContentAlignment.MiddleRight, "N1");
        UiHelper.AddColumn(_ordersGrid, nameof(PurchaseOrderFullView.Comment), "Комментарий", 180, fill: true);

        _ordersGrid.CellFormatting += OrdersGrid_CellFormatting;
        _ordersGrid.SelectionChanged += (_, _) =>
        {
            if (!_isBinding)
            {
                LoadSelectedOrderItems();
                UpdateActionButtons();
            }
        };
        _ordersGrid.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0 && _canManage)
            {
                EditSelectedOrder();
            }
        };

        var detailsHeaderPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 42,
            BackColor = Color.White,
            Padding = new Padding(10, 6, 10, 6)
        };

        _lblDetailsTitle = new Label
        {
            Text = "Позиции выбранного заказа",
            Dock = DockStyle.Left,
            Width = 540,
            TextAlign = ContentAlignment.MiddleLeft,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
            ForeColor = UiHelper.DarkSlate
        };

        _btnReceiveItem = UiHelper.CreateButton("Принять поставку...", UiHelper.SuccessGreen, Color.White, 165, 30);
        _btnReceiveItem.Dock = DockStyle.Right;
        _btnReceiveItem.Visible = _canReceive;
        _btnReceiveItem.Click += (_, _) => ReceiveSelectedItem();

        detailsHeaderPanel.Controls.Add(_lblDetailsTitle);
        detailsHeaderPanel.Controls.Add(_btnReceiveItem);

        _itemsGrid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_itemsGrid);
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.MaterialSku), "Артикул", 110);
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.MaterialName), "Материал", 260, fill: true);
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.Unit), "Ед.", 60, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.QtyOrdered), "Заказано", 105, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.QtyReceived), "Принято", 105, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.QtyRemaining), "Осталось", 105, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.UnitPrice), "Цена, руб.", 105, DataGridViewContentAlignment.MiddleRight, "N2");
        UiHelper.AddColumn(_itemsGrid, nameof(OrderItem.LineTotal), "Сумма, руб.", 115, DataGridViewContentAlignment.MiddleRight, "N2");

        _itemsGrid.SelectionChanged += (_, _) => UpdateActionButtons();

        _split.Panel1.Controls.Add(_ordersGrid);
        _split.Panel2.Controls.Add(_itemsGrid);
        _split.Panel2.Controls.Add(detailsHeaderPanel);

        Controls.Add(_split);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        LoadSuppliersFilter();
        LoadOrders();
    }

    public void RefreshData()
    {
        LoadSuppliersFilter();
        LoadOrders();
    }

    private void AdjustSplitterDistance()
    {
        if (_split.Height > 260)
        {
            var desired = (int)(_split.Height * 0.56);
            var min = 120;
            var max = _split.Height - 120;
            if (max > min)
            {
                _split.SplitterDistance = Math.Clamp(desired, min, max);
            }
        }
    }

    private void LoadSuppliersFilter()
    {
        try
        {
            _isBinding = true;
            var prevId = (_cmbSupplier.SelectedItem as ComboItem<int?>)?.Value;
            _cmbSupplier.Items.Clear();
            _cmbSupplier.Items.Add(new ComboItem<int?>(null, "Все поставщики"));
            foreach (var s in _supplierRepo.GetAll())
            {
                _cmbSupplier.Items.Add(new ComboItem<int?>(s.IdSupplier, s.SupplierName));
            }
            _cmbSupplier.SelectedIndex = 0;

            if (prevId.HasValue)
            {
                for (var i = 0; i < _cmbSupplier.Items.Count; i++)
                {
                    if (((ComboItem<int?>)_cmbSupplier.Items[i]!).Value == prevId)
                    {
                        _cmbSupplier.SelectedIndex = i;
                        break;
                    }
                }
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки поставщиков");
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
        _cmbSupplier.SelectedIndex = 0;
        _cmbStatus.SelectedIndex = 0;
        _chkDateFrom.Checked = false;
        _chkDateTo.Checked = false;
        _isBinding = false;
        LoadOrders();
    }

    private void LoadOrders(int? selectOrderId = null)
    {
        try
        {
            var selectedBefore = selectOrderId ?? (_ordersGrid.CurrentRow?.DataBoundItem as PurchaseOrderFullView)?.IdOrder;
            var idSupplier = (_cmbSupplier.SelectedItem as ComboItem<int?>)?.Value;
            var status = _cmbStatus.SelectedIndex > 0 ? _cmbStatus.SelectedItem?.ToString() : null;
            DateTime? dateFrom = _chkDateFrom.Checked ? _dtpFrom.Value.Date : null;
            DateTime? dateTo = _chkDateTo.Checked ? _dtpTo.Value.Date : null;

            var list = _repo.GetAllFull(_txtSearch.Text, idSupplier, status, dateFrom, dateTo);

            _isBinding = true;
            _ordersGrid.DataSource = new SortableBindingList<PurchaseOrderFullView>(list);

            if (selectedBefore.HasValue)
            {
                foreach (DataGridViewRow row in _ordersGrid.Rows)
                {
                    if (row.DataBoundItem is PurchaseOrderFullView order && order.IdOrder == selectedBefore.Value)
                    {
                        row.Selected = true;
                        break;
                    }
                }
            }

            var activeSum = list.Where(o => o.Status != "Отменён").Sum(o => o.TotalAmount);
            _lblSummary.Text = $"Заказов: {list.Count}  |  {activeSum:N2} руб.";
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки заказов");
        }
        finally
        {
            _isBinding = false;
            LoadSelectedOrderItems();
            UpdateActionButtons();
        }
    }

    private void LoadSelectedOrderItems()
    {
        if (_ordersGrid.CurrentRow?.DataBoundItem is not PurchaseOrderFullView order)
        {
            _lblDetailsTitle.Text = "Позиции выбранного заказа";
            _itemsGrid.DataSource = null;
            return;
        }

        try
        {
            _lblDetailsTitle.Text = $"Позиции заказа {order.OrderNumber} — {order.SupplierName} (итого: {order.TotalAmount:N2} руб.)";
            var items = _repo.GetItems(order.IdOrder);
            _itemsGrid.DataSource = new SortableBindingList<OrderItem>(items);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки позиций заказа");
        }
    }

    private void OrdersGrid_CellFormatting(object? sender, DataGridViewCellFormattingEventArgs e)
    {
        if (e.RowIndex < 0 || e.CellStyle is null)
        {
            return;
        }

        if (_ordersGrid.Columns[e.ColumnIndex].DataPropertyName == nameof(PurchaseOrderFullView.Status) &&
            _ordersGrid.Rows[e.RowIndex].DataBoundItem is PurchaseOrderFullView order)
        {
            UiHelper.ApplyStatusCellStyle(e.CellStyle, order.Status);
        }
    }

    private void UpdateActionButtons()
    {
        var order = _ordersGrid.CurrentRow?.DataBoundItem as PurchaseOrderFullView;
        var item = _itemsGrid.CurrentRow?.DataBoundItem as OrderItem;
        var hasOrder = order is not null;

        _btnEdit.Enabled = _canManage && hasOrder;
        _btnDelete.Enabled = _canManage && hasOrder && order!.TotalQtyReceived == 0m;
        _btnSend.Enabled = _canManage && hasOrder && order!.Status == "Черновик";
        _btnCancelOrder.Enabled = _canManage && hasOrder && order!.Status is not ("Поставлен" or "Отменён");

        _btnReceiveItem.Enabled = _canReceive &&
                                  order is not null &&
                                  item is not null &&
                                  item.QtyRemaining > 0m &&
                                  order.Status is not ("Поставлен" or "Отменён");
    }

    private void CreateOrder()
    {
        using var form = new OrderEditForm(_factory, _currentUser);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadOrders();
        }
    }

    private void CreateOrderFromDeficit()
    {
        try
        {
            var deficitMaterials = _materialRepo.GetDeficitMaterials();
            if (deficitMaterials.Count == 0)
            {
                MessageBox.Show(
                    this,
                    "Дефицитных позиций на складе сейчас нет.",
                    "Заказ по дефициту",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Information);
                return;
            }

            var deficitItems = OrderRepository.BuildDeficitOrderItems(deficitMaterials);
            using var form = new OrderEditForm(
                _factory,
                _currentUser,
                initialItems: deficitItems,
                defaultComment: $"Пополнение дефицита ТМЦ ({deficitItems.Count} поз.) от {DateTime.Today:dd.MM.yyyy}");

            if (form.ShowDialog(this) == DialogResult.OK)
            {
                LoadOrders();
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка формирования заказа по дефициту");
        }
    }

    private void EditSelectedOrder()
    {
        if (_ordersGrid.CurrentRow?.DataBoundItem is not PurchaseOrderFullView selected)
        {
            return;
        }

        try
        {
            var order = _repo.GetById(selected.IdOrder);
            if (order is null)
            {
                LoadOrders();
                return;
            }

            var items = _repo.GetItems(order.IdOrder);
            using var form = new OrderEditForm(_factory, _currentUser, order, items);
            if (form.ShowDialog(this) == DialogResult.OK)
            {
                LoadOrders(order.IdOrder);
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка открытия заказа");
        }
    }

    private void DeleteSelectedOrder()
    {
        if (_ordersGrid.CurrentRow?.DataBoundItem is not PurchaseOrderFullView selected)
        {
            return;
        }

        var confirm = MessageBox.Show(
            this,
            $"Удалить заказ {selected.OrderNumber}?",
            "Подтверждение удаления",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            _repo.Delete(selected.IdOrder);
            LoadOrders();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка удаления заказа");
        }
    }

    private void ChangeStatus(string newStatus)
    {
        if (_ordersGrid.CurrentRow?.DataBoundItem is not PurchaseOrderFullView selected)
        {
            return;
        }

        try
        {
            _repo.UpdateStatus(selected.IdOrder, newStatus);
            LoadOrders(selected.IdOrder);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка изменения статуса заказа");
        }
    }

    private void ReceiveSelectedItem()
    {
        if (_ordersGrid.CurrentRow?.DataBoundItem is not PurchaseOrderFullView order ||
            _itemsGrid.CurrentRow?.DataBoundItem is not OrderItem item)
        {
            return;
        }

        using var form = new ReceiveOrderItemForm(_factory, order, item, _currentUser.IdUser);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadOrders(order.IdOrder);
        }
    }
}
