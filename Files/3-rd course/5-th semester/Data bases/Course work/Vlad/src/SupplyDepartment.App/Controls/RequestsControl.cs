using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Controls;

/// <summary>
/// Экран «Заявки подразделений» (master-detail, фильтры, согласование/отклонение и выдача со склада).
/// </summary>
public sealed class RequestsControl : UserControl, ISectionView
{
    private readonly DbConnectionFactory _factory;
    private readonly RequestRepository _repo;
    private readonly DepartmentRepository _deptRepo;
    private readonly User _currentUser;
    private readonly bool _canManage;
    private readonly bool _canApprove;
    private readonly bool _canIssue;

    private readonly TextBox _txtSearch;
    private readonly ComboBox _cmbDepartment;
    private readonly ComboBox _cmbStatus;
    private readonly CheckBox _chkDateFrom;
    private readonly DateTimePicker _dtpFrom;
    private readonly CheckBox _chkDateTo;
    private readonly DateTimePicker _dtpTo;

    private readonly Button _btnCreate;
    private readonly Button _btnEdit;
    private readonly Button _btnDelete;
    private readonly Button _btnApprove;
    private readonly Button _btnToPurchase;
    private readonly Button _btnReject;
    private readonly Button _btnRefresh;
    private readonly Button _btnIssueItem;
    private readonly Label _lblSummary;
    private readonly Label _lblDetailsTitle;

    private readonly SplitContainer _split;
    private readonly DataGridView _requestsGrid;
    private readonly DataGridView _itemsGrid;

    private bool _isBinding;

    public RequestsControl(DbConnectionFactory factory, User currentUser)
    {
        _factory = factory;
        _repo = new RequestRepository(factory);
        _deptRepo = new DepartmentRepository(factory);
        _currentUser = currentUser;
        _canManage = RolePermissions.CanManageRequests(currentUser.RoleCode);
        _canApprove = RolePermissions.CanApproveRequests(currentUser.RoleCode);
        _canIssue = RolePermissions.CanIssueRequests(currentUser.RoleCode);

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
            PlaceholderText = "Номер, подразделение, комментарий..."
        };
        _txtSearch.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                LoadRequests();
            }
        };

        var lblDept = new Label { Text = "Подразделение:", Location = new Point(314, 14), AutoSize = true };
        _cmbDepartment = new ComboBox
        {
            Location = new Point(422, 11),
            Width = 210,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbDepartment.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadRequests();
        };

        var lblStatus = new Label { Text = "Статус:", Location = new Point(645, 14), AutoSize = true };
        _cmbStatus = new ComboBox
        {
            Location = new Point(698, 11),
            Width = 155,
            DropDownStyle = ComboBoxStyle.DropDownList
        };
        _cmbStatus.Items.AddRange(["Все", "Новая", "Согласована", "В закупке", "Выполнена", "Отклонена"]);
        _cmbStatus.SelectedIndex = 0;
        _cmbStatus.SelectedIndexChanged += (_, _) =>
        {
            if (!_isBinding) LoadRequests();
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
        btnFind.Click += (_, _) => LoadRequests();

        var btnReset = UiHelper.CreateSecondaryButton("Сбросить", 95, 28);
        btnReset.Location = new Point(471, 42);
        btnReset.Click += (_, _) => ResetFilters();

        filterPanel.Controls.AddRange(
        [
            lblSearch, _txtSearch,
            lblDept, _cmbDepartment,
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
        _btnCreate = UiHelper.CreateButton("Создать заявку", UiHelper.SuccessGreen, Color.White, 130);
        _btnCreate.Location = new Point(x, 7);
        _btnCreate.Visible = _canManage;
        _btnCreate.Click += (_, _) => CreateRequest();
        if (_canManage) x += 138;

        _btnEdit = UiHelper.CreateButton("Редактировать", UiHelper.PrimaryBlue, Color.White, 120);
        _btnEdit.Location = new Point(x, 7);
        _btnEdit.Visible = _canManage;
        _btnEdit.Click += (_, _) => EditSelectedRequest();
        if (_canManage) x += 128;

        _btnDelete = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 90);
        _btnDelete.Location = new Point(x, 7);
        _btnDelete.Visible = _canManage;
        _btnDelete.Click += (_, _) => DeleteSelectedRequest();
        if (_canManage) x += 98;

        _btnApprove = UiHelper.CreateButton("Согласовать", UiHelper.PrimaryBlue, Color.White, 110);
        _btnApprove.Location = new Point(x, 7);
        _btnApprove.Visible = _canApprove;
        _btnApprove.Click += (_, _) => ChangeStatus("Согласована");
        if (_canApprove) x += 118;

        _btnToPurchase = UiHelper.CreateButton("В закупку", UiHelper.WarningAmber, Color.White, 98);
        _btnToPurchase.Location = new Point(x, 7);
        _btnToPurchase.Visible = _canApprove;
        _btnToPurchase.Click += (_, _) => ChangeStatus("В закупке");
        if (_canApprove) x += 106;

        _btnReject = UiHelper.CreateButton("Отклонить", UiHelper.DangerRed, Color.White, 98);
        _btnReject.Location = new Point(x, 7);
        _btnReject.Visible = _canApprove;
        _btnReject.Click += (_, _) => ChangeStatus("Отклонена");
        if (_canApprove) x += 106;

        _btnRefresh = UiHelper.CreateSecondaryButton("Обновить", 95);
        _btnRefresh.Location = new Point(x, 7);
        _btnRefresh.Click += (_, _) => RefreshData();

        _lblSummary = new Label
        {
            Dock = DockStyle.Right,
            Width = 220,
            TextAlign = ContentAlignment.MiddleRight,
            ForeColor = UiHelper.DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold)
        };

        actionPanel.Controls.AddRange(
        [
            _btnCreate, _btnEdit, _btnDelete,
            _btnApprove, _btnToPurchase, _btnReject,
            _btnRefresh, _lblSummary
        ]);

        _split = new SplitContainer
        {
            Dock = DockStyle.Fill,
            Orientation = Orientation.Horizontal,
            SplitterWidth = 6,
            BackColor = UiHelper.BorderColor
        };
        _split.SizeChanged += (_, _) => AdjustSplitterDistance();

        _requestsGrid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_requestsGrid);
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.RequestNumber), "Номер", 115);
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.DeptName), "Подразделение", 180);
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.AuthorName), "Автор", 160);
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.RequestDate), "Дата", 95, DataGridViewContentAlignment.MiddleCenter, "dd.MM.yyyy");
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.NeededDate), "Срок", 95, DataGridViewContentAlignment.MiddleCenter, "dd.MM.yyyy");
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.Status), "Статус", 120, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.ItemsCount), "Поз.", 55, DataGridViewContentAlignment.MiddleRight);
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.FulfillmentPercent), "Выдано, %", 90, DataGridViewContentAlignment.MiddleRight, "N1");
        UiHelper.AddColumn(_requestsGrid, nameof(SupplyRequestFullView.Comment), "Комментарий", 200, fill: true);

        _requestsGrid.CellFormatting += RequestsGrid_CellFormatting;
        _requestsGrid.SelectionChanged += (_, _) =>
        {
            if (!_isBinding)
            {
                LoadSelectedRequestItems();
                UpdateActionButtons();
            }
        };
        _requestsGrid.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0 && _canManage)
            {
                EditSelectedRequest();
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
            Text = "Позиции выбранной заявки",
            Dock = DockStyle.Left,
            Width = 520,
            TextAlign = ContentAlignment.MiddleLeft,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
            ForeColor = UiHelper.DarkSlate
        };

        _btnIssueItem = UiHelper.CreateButton("Выдать со склада...", UiHelper.SuccessGreen, Color.White, 165, 30);
        _btnIssueItem.Dock = DockStyle.Right;
        _btnIssueItem.Visible = _canIssue;
        _btnIssueItem.Click += (_, _) => IssueSelectedItem();

        detailsHeaderPanel.Controls.Add(_lblDetailsTitle);
        detailsHeaderPanel.Controls.Add(_btnIssueItem);

        _itemsGrid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_itemsGrid);
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.MaterialSku), "Артикул", 110);
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.MaterialName), "Материал", 280, fill: true);
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.Unit), "Ед.", 60, DataGridViewContentAlignment.MiddleCenter);
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.CurrentStock), "Остаток на складе", 130, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.QtyRequested), "Запрошено", 110, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.QtyIssued), "Выдано", 110, DataGridViewContentAlignment.MiddleRight, "N3");
        UiHelper.AddColumn(_itemsGrid, nameof(RequestItem.QtyRemaining), "Осталось выдать", 125, DataGridViewContentAlignment.MiddleRight, "N3");

        _itemsGrid.CellFormatting += ItemsGrid_CellFormatting;
        _itemsGrid.SelectionChanged += (_, _) => UpdateActionButtons();

        _split.Panel1.Controls.Add(_requestsGrid);
        _split.Panel2.Controls.Add(_itemsGrid);
        _split.Panel2.Controls.Add(detailsHeaderPanel);

        Controls.Add(_split);
        Controls.Add(actionPanel);
        Controls.Add(filterPanel);

        LoadDepartmentsFilter();
        LoadRequests();
    }

    public void RefreshData()
    {
        LoadDepartmentsFilter();
        LoadRequests();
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

    private void LoadDepartmentsFilter()
    {
        try
        {
            _isBinding = true;
            var prevId = (_cmbDepartment.SelectedItem as ComboItem<int?>)?.Value;
            _cmbDepartment.Items.Clear();
            _cmbDepartment.Items.Add(new ComboItem<int?>(null, "Все подразделения"));
            foreach (var d in _deptRepo.GetAll())
            {
                _cmbDepartment.Items.Add(new ComboItem<int?>(d.IdDepartment, d.DeptName));
            }
            _cmbDepartment.SelectedIndex = 0;

            if (prevId.HasValue)
            {
                for (var i = 0; i < _cmbDepartment.Items.Count; i++)
                {
                    if (((ComboItem<int?>)_cmbDepartment.Items[i]!).Value == prevId)
                    {
                        _cmbDepartment.SelectedIndex = i;
                        break;
                    }
                }
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки подразделений");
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
        _cmbDepartment.SelectedIndex = 0;
        _cmbStatus.SelectedIndex = 0;
        _chkDateFrom.Checked = false;
        _chkDateTo.Checked = false;
        _isBinding = false;
        LoadRequests();
    }

    private void LoadRequests(int? selectRequestId = null)
    {
        try
        {
            var selectedBefore = selectRequestId ?? (_requestsGrid.CurrentRow?.DataBoundItem as SupplyRequestFullView)?.IdRequest;
            var idDept = (_cmbDepartment.SelectedItem as ComboItem<int?>)?.Value;
            var status = _cmbStatus.SelectedIndex > 0 ? _cmbStatus.SelectedItem?.ToString() : null;
            DateTime? dateFrom = _chkDateFrom.Checked ? _dtpFrom.Value.Date : null;
            DateTime? dateTo = _chkDateTo.Checked ? _dtpTo.Value.Date : null;

            var list = _repo.GetAllFull(_txtSearch.Text, idDept, status, dateFrom, dateTo);

            _isBinding = true;
            _requestsGrid.DataSource = new SortableBindingList<SupplyRequestFullView>(list);

            if (selectedBefore.HasValue)
            {
                foreach (DataGridViewRow row in _requestsGrid.Rows)
                {
                    if (row.DataBoundItem is SupplyRequestFullView req && req.IdRequest == selectedBefore.Value)
                    {
                        row.Selected = true;
                        break;
                    }
                }
            }

            _lblSummary.Text = $"Заявок: {list.Count}";
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки заявок");
        }
        finally
        {
            _isBinding = false;
            LoadSelectedRequestItems();
            UpdateActionButtons();
        }
    }

    private void LoadSelectedRequestItems()
    {
        if (_requestsGrid.CurrentRow?.DataBoundItem is not SupplyRequestFullView req)
        {
            _lblDetailsTitle.Text = "Позиции выбранной заявки";
            _itemsGrid.DataSource = null;
            return;
        }

        try
        {
            _lblDetailsTitle.Text = $"Позиции заявки {req.RequestNumber} — {req.DeptName} (статус: {req.Status})";
            var items = _repo.GetItems(req.IdRequest);
            _itemsGrid.DataSource = new SortableBindingList<RequestItem>(items);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки позиций заявки");
        }
    }

    private void RequestsGrid_CellFormatting(object? sender, DataGridViewCellFormattingEventArgs e)
    {
        if (e.RowIndex < 0 || e.CellStyle is null)
        {
            return;
        }

        if (_requestsGrid.Columns[e.ColumnIndex].DataPropertyName == nameof(SupplyRequestFullView.Status) &&
            _requestsGrid.Rows[e.RowIndex].DataBoundItem is SupplyRequestFullView req)
        {
            UiHelper.ApplyStatusCellStyle(e.CellStyle, req.Status);
        }
    }

    private void ItemsGrid_CellFormatting(object? sender, DataGridViewCellFormattingEventArgs e)
    {
        if (e.RowIndex < 0 || e.CellStyle is null)
        {
            return;
        }

        if (_itemsGrid.Rows[e.RowIndex].DataBoundItem is RequestItem item &&
            item.QtyRemaining > 0 &&
            item.CurrentStock < item.QtyRemaining)
        {
            e.CellStyle.BackColor = UiHelper.DeficitCriticalBack;
            e.CellStyle.ForeColor = UiHelper.DeficitCriticalFore;
        }
    }

    private void UpdateActionButtons()
    {
        var req = _requestsGrid.CurrentRow?.DataBoundItem as SupplyRequestFullView;
        var item = _itemsGrid.CurrentRow?.DataBoundItem as RequestItem;
        var hasReq = req is not null;

        _btnEdit.Enabled = _canManage && hasReq;
        _btnDelete.Enabled = _canManage && hasReq && req!.TotalQtyIssued == 0m;
        _btnApprove.Enabled = _canApprove && hasReq && req!.Status is "Новая" or "В закупке";
        _btnToPurchase.Enabled = _canApprove && hasReq && req!.Status is "Новая" or "Согласована";
        _btnReject.Enabled = _canApprove && hasReq && req!.Status is not ("Выполнена" or "Отклонена");

        _btnIssueItem.Enabled = _canIssue &&
                                req is not null &&
                                item is not null &&
                                item.QtyRemaining > 0m &&
                                req.Status is not ("Выполнена" or "Отклонена");
    }

    private void CreateRequest()
    {
        using var form = new RequestEditForm(_factory, _currentUser);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadRequests();
        }
    }

    private void EditSelectedRequest()
    {
        if (_requestsGrid.CurrentRow?.DataBoundItem is not SupplyRequestFullView selected)
        {
            return;
        }

        try
        {
            var req = _repo.GetById(selected.IdRequest);
            if (req is null)
            {
                LoadRequests();
                return;
            }

            var items = _repo.GetItems(req.IdRequest);
            using var form = new RequestEditForm(_factory, _currentUser, req, items);
            if (form.ShowDialog(this) == DialogResult.OK)
            {
                LoadRequests(req.IdRequest);
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка открытия заявки");
        }
    }

    private void DeleteSelectedRequest()
    {
        if (_requestsGrid.CurrentRow?.DataBoundItem is not SupplyRequestFullView selected)
        {
            return;
        }

        var confirm = MessageBox.Show(
            this,
            $"Удалить заявку {selected.RequestNumber}?",
            "Подтверждение удаления",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            _repo.Delete(selected.IdRequest);
            LoadRequests();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка удаления заявки");
        }
    }

    private void ChangeStatus(string newStatus)
    {
        if (_requestsGrid.CurrentRow?.DataBoundItem is not SupplyRequestFullView selected)
        {
            return;
        }

        try
        {
            _repo.UpdateStatus(selected.IdRequest, newStatus);
            LoadRequests(selected.IdRequest);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка изменения статуса заявки");
        }
    }

    private void IssueSelectedItem()
    {
        if (_requestsGrid.CurrentRow?.DataBoundItem is not SupplyRequestFullView req ||
            _itemsGrid.CurrentRow?.DataBoundItem is not RequestItem item)
        {
            return;
        }

        using var form = new IssueMaterialForm(_factory, req, item, _currentUser.IdUser);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            LoadRequests(req.IdRequest);
        }
    }
}
