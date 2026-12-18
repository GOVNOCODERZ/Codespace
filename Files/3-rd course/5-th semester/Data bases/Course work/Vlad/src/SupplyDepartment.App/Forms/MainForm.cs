using SupplyDepartment.App.Controls;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Главное окно приложения с ролевой навигацией (RBAC) и строкой состояния.
/// </summary>
public sealed class MainForm : Form
{
    private readonly DbConnectionFactory _factory;
    private readonly User _currentUser;

    private readonly Panel _sidebarPanel;
    private readonly Panel _headerPanel;
    private readonly Panel _contentHostPanel;
    private readonly Label _lblSectionTitle;
    private readonly Label _lblUserBadge;
    private readonly Button _btnSwitchUserHeader;
    private readonly StatusStrip _statusStrip;
    private readonly ToolStripStatusLabel _statusUserLabel;
    private readonly ToolStripStatusLabel _statusRoleLabel;
    private readonly ToolStripStatusLabel _statusDbLabel;
    private readonly ToolStripButton _statusSwitchUserButton;

    private readonly Dictionary<AppSection, Button> _navButtons = [];
    private readonly Dictionary<AppSection, Control> _sectionControls = [];
    private AppSection _activeSection;

    public bool SwitchUserRequested { get; private set; }

    public MainForm(DbConnectionFactory factory, User currentUser)
    {
        _factory = factory;
        _currentUser = currentUser;

        Text = $"Отдел снабжения — {_currentUser.FullName} ({_currentUser.RoleName})";
        Size = new Size(1340, 800);
        MinimumSize = new Size(1060, 660);
        StartPosition = FormStartPosition.CenterScreen;
        Font = new Font("Segoe UI", 9.5f);

        _statusStrip = new StatusStrip();
        _statusUserLabel = new ToolStripStatusLabel($"Пользователь: {_currentUser.FullName}");
        _statusRoleLabel = new ToolStripStatusLabel($"Роль: {_currentUser.RoleName}");
        _statusDbLabel = new ToolStripStatusLabel("БД: проверка...") { Spring = true, TextAlign = ContentAlignment.MiddleLeft };
        _statusSwitchUserButton = new ToolStripButton("Сменить пользователя")
        {
            Alignment = ToolStripItemAlignment.Right
        };
        _statusSwitchUserButton.Click += (_, _) => RequestSwitchUser();

        _statusStrip.Items.AddRange(
        [
            _statusUserLabel,
            new ToolStripSeparator(),
            _statusRoleLabel,
            new ToolStripSeparator(),
            _statusDbLabel,
            _statusSwitchUserButton
        ]);

        _sidebarPanel = new Panel
        {
            Dock = DockStyle.Left,
            Width = 240,
            BackColor = Color.FromArgb(30, 41, 59),
            Padding = new Padding(10, 12, 10, 12)
        };

        var lblAppBrand = new Label
        {
            Text = "ОТДЕЛ СНАБЖЕНИЯ",
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 11f, FontStyle.Bold),
            Dock = DockStyle.Top,
            Height = 42,
            TextAlign = ContentAlignment.MiddleLeft,
            Padding = new Padding(6, 0, 0, 0)
        };
        _sidebarPanel.Controls.Add(lblAppBrand);

        _headerPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 56,
            BackColor = Color.White,
            Padding = new Padding(18, 10, 18, 10)
        };

        _lblSectionTitle = new Label
        {
            Text = string.Empty,
            Font = new Font("Segoe UI", 13f, FontStyle.Bold),
            ForeColor = Color.FromArgb(30, 41, 59),
            Dock = DockStyle.Left,
            AutoSize = true,
            TextAlign = ContentAlignment.MiddleLeft
        };

        _btnSwitchUserHeader = new Button
        {
            Text = "Сменить пользователя",
            Dock = DockStyle.Right,
            Width = 170,
            FlatStyle = FlatStyle.Flat,
            BackColor = Color.FromArgb(241, 245, 249),
            ForeColor = Color.FromArgb(30, 41, 59)
        };
        _btnSwitchUserHeader.Click += (_, _) => RequestSwitchUser();

        _lblUserBadge = new Label
        {
            Text = $"{_currentUser.FullName}  |  {_currentUser.RoleName}",
            Dock = DockStyle.Right,
            AutoSize = true,
            Padding = new Padding(0, 8, 16, 0),
            ForeColor = Color.DimGray
        };

        _headerPanel.Controls.Add(_lblSectionTitle);
        _headerPanel.Controls.Add(_lblUserBadge);
        _headerPanel.Controls.Add(_btnSwitchUserHeader);

        _contentHostPanel = new Panel
        {
            Dock = DockStyle.Fill,
            BackColor = Color.FromArgb(248, 250, 252),
            Padding = new Padding(12)
        };

        var mainBodyPanel = new Panel { Dock = DockStyle.Fill };
        mainBodyPanel.Controls.Add(_contentHostPanel);
        mainBodyPanel.Controls.Add(_headerPanel);

        Controls.Add(mainBodyPanel);
        Controls.Add(_sidebarPanel);
        Controls.Add(_statusStrip);

        BuildNavigationMenu();
        RefreshConnectionStatus();

        FormClosed += (_, _) =>
        {
            foreach (var ctrl in _sectionControls.Values)
            {
                ctrl.Dispose();
            }
            _sectionControls.Clear();
        };

        var allowed = RolePermissions.GetAllowedSections(_currentUser.RoleCode);
        if (allowed.Count > 0)
        {
            SelectSection(allowed[0]);
        }
    }

    private void BuildNavigationMenu()
    {
        var allowedSections = RolePermissions.GetAllowedSections(_currentUser.RoleCode);
        // Добавляем кнопки в обратном порядке при Dock = Top, чтобы порядок сверху вниз совпадал с enum.
        foreach (var section in allowedSections.Reverse())
        {
            var btn = new Button
            {
                Text = "  " + RolePermissions.GetSectionTitle(section),
                Dock = DockStyle.Top,
                Height = 40,
                FlatStyle = FlatStyle.Flat,
                TextAlign = ContentAlignment.MiddleLeft,
                ForeColor = Color.FromArgb(226, 232, 240),
                BackColor = Color.FromArgb(30, 41, 59),
                Margin = new Padding(0, 2, 0, 2),
                Tag = section,
                Cursor = Cursors.Hand
            };
            btn.FlatAppearance.BorderSize = 0;
            btn.FlatAppearance.MouseOverBackColor = Color.FromArgb(51, 65, 85);
            btn.Click += (_, _) => SelectSection(section);

            _navButtons[section] = btn;
            _sidebarPanel.Controls.Add(btn);
        }
    }

    public void SelectSection(AppSection section)
    {
        if (!RolePermissions.CanAccessSection(_currentUser.RoleCode, section))
        {
            return;
        }

        _activeSection = section;
        _lblSectionTitle.Text = RolePermissions.GetSectionTitle(section);

        foreach (var (sec, btn) in _navButtons)
        {
            var isSelected = sec == section;
            btn.BackColor = isSelected
                ? Color.FromArgb(37, 99, 235)
                : Color.FromArgb(30, 41, 59);
            btn.Font = new Font(Font, isSelected ? FontStyle.Bold : FontStyle.Regular);
        }

        RenderSectionContent(section);
    }

    private void RenderSectionContent(AppSection section)
    {
        _contentHostPanel.Controls.Clear();

        if (!_sectionControls.TryGetValue(section, out var control))
        {
            control = CreateSectionControl(section);
            _sectionControls[section] = control;
        }
        else if (control is ISectionView sectionView)
        {
            sectionView.RefreshData();
        }

        control.Dock = DockStyle.Fill;
        _contentHostPanel.Controls.Add(control);
    }

    private Control CreateSectionControl(AppSection section) => section switch
    {
        AppSection.Materials => new MaterialsControl(_factory, _currentUser),
        AppSection.Suppliers => new SuppliersControl(_factory, _currentUser),
        AppSection.Departments => new DepartmentsControl(_factory, _currentUser),
        AppSection.SupplyRequests => new RequestsControl(_factory, _currentUser),
        AppSection.PurchaseOrders => new OrdersControl(_factory, _currentUser),
        AppSection.StockMovements => new MovementsControl(_factory, _currentUser),
        AppSection.Reports => new ReportsControl(_factory, _currentUser),
        AppSection.Charts => new ChartsControl(_factory, _currentUser),
        AppSection.Users => new UsersControl(_factory, _currentUser),
        _ => CreateSectionPlaceholder(section)
    };

    private Panel CreateSectionPlaceholder(AppSection section)
    {
        var host = new Panel { Dock = DockStyle.Fill, BackColor = UiHelper.CanvasBg };

        var card = new Panel
        {
            Dock = DockStyle.Top,
            Height = 220,
            BackColor = Color.White,
            Padding = new Padding(24),
            BorderStyle = BorderStyle.FixedSingle
        };

        var title = new Label
        {
            Text = RolePermissions.GetSectionTitle(section),
            Font = new Font("Segoe UI", 14f, FontStyle.Bold),
            ForeColor = Color.FromArgb(30, 41, 59),
            Dock = DockStyle.Top,
            Height = 36
        };

        var summary = new Label
        {
            Text = BuildSectionSummaryText(section),
            Font = new Font("Segoe UI", 10f),
            ForeColor = Color.FromArgb(71, 85, 105),
            Dock = DockStyle.Fill,
            Padding = new Padding(0, 8, 0, 0)
        };

        card.Controls.Add(summary);
        card.Controls.Add(title);
        host.Controls.Add(card);
        return host;
    }

    private string BuildSectionSummaryText(AppSection section)
    {
        try
        {
            return section switch
            {
                AppSection.Materials => BuildMaterialsSummary(),
                AppSection.Suppliers => $"Поставщиков в базе: {new SupplierRepository(_factory).GetAll().Count}",
                AppSection.Departments => $"Подразделений в базе: {new DepartmentRepository(_factory).GetAll().Count}",
                AppSection.SupplyRequests => $"Заявок подразделений: {new RequestRepository(_factory).GetAllFull().Count}",
                AppSection.PurchaseOrders => $"Заказов поставщикам: {new OrderRepository(_factory).GetAllFull().Count}",
                AppSection.StockMovements => $"Операций в журнале движения ТМЦ: {new MovementRepository(_factory).GetAllFull().Count}",
                AppSection.Reports => "Доступны 4 аналитических отчёта (закупки, остатки и дефицит, исполнение заявок, оборотная ведомость).",
                AppSection.Charts => "Доступны 3 графика ScottPlot (закупки по поставщикам, динамика по месяцам, стоимость запасов по категориям).",
                AppSection.Users => $"Пользователей в системе: {new UserRepository(_factory).GetAll().Count}",
                _ => string.Empty
            };
        }
        catch (Exception ex)
        {
            return $"Не удалось загрузить сводку раздела: {ex.Message}";
        }
    }

    private string BuildMaterialsSummary()
    {
        var repo = new MaterialRepository(_factory);
        var all = repo.GetAllStock();
        var deficit = all.Count(m => m.IsDeficit);
        return $"Позиций номенклатуры: {all.Count}   |   Дефицитных позиций: {deficit}";
    }

    private void RefreshConnectionStatus()
    {
        var ok = _factory.TestConnection(out var message);
        _statusDbLabel.Text = ok ? message : "БД: нет подключения";
        _statusDbLabel.ForeColor = ok ? Color.ForestGreen : Color.Firebrick;
    }

    private void RequestSwitchUser()
    {
        SwitchUserRequested = true;
        Close();
    }
}
