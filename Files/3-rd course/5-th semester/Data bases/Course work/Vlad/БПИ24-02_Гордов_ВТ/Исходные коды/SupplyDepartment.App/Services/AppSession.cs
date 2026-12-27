using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Системные коды ролей (соответствуют таблице roles.role_code).
/// </summary>
public static class RoleCodes
{
    public const string Admin = "admin";
    public const string Manager = "manager";
    public const string Storekeeper = "storekeeper";
}

/// <summary>
/// Разделы главного окна приложения.
/// </summary>
public enum AppSection
{
    Materials,
    Suppliers,
    Departments,
    SupplyRequests,
    PurchaseOrders,
    StockMovements,
    Reports,
    Charts,
    Users
}

/// <summary>
/// Результат попытки авторизации.
/// </summary>
public enum AuthStatus
{
    Success,
    UserNotFound,
    UserInactive,
    WrongPassword
}

/// <summary>
/// Детализированный ответ сервиса аутентификации.
/// </summary>
public sealed record AuthResult(AuthStatus Status, User? User, string Message);

/// <summary>
/// Матрица прав доступа по ролям (RBAC).
/// </summary>
public static class RolePermissions
{
    private static readonly AppSection[] AllSectionsOrder =
    [
        AppSection.Materials,
        AppSection.Suppliers,
        AppSection.Departments,
        AppSection.SupplyRequests,
        AppSection.PurchaseOrders,
        AppSection.StockMovements,
        AppSection.Reports,
        AppSection.Charts,
        AppSection.Users
    ];

    public static bool CanAccessSection(string? roleCode, AppSection section)
    {
        return roleCode switch
        {
            RoleCodes.Admin => true,
            RoleCodes.Manager => section != AppSection.Users,
            RoleCodes.Storekeeper => section is AppSection.Materials
                or AppSection.SupplyRequests
                or AppSection.PurchaseOrders
                or AppSection.StockMovements
                or AppSection.Reports,
            _ => false
        };
    }

    public static IReadOnlyList<AppSection> GetAllowedSections(string? roleCode)
    {
        return AllSectionsOrder.Where(s => CanAccessSection(roleCode, s)).ToList();
    }

    public static string GetSectionTitle(AppSection section) => section switch
    {
        AppSection.Materials => "Склад и номенклатура",
        AppSection.Suppliers => "Поставщики",
        AppSection.Departments => "Подразделения",
        AppSection.SupplyRequests => "Заявки подразделений",
        AppSection.PurchaseOrders => "Заказы поставщикам",
        AppSection.StockMovements => "Движение ТМЦ",
        AppSection.Reports => "Отчёты",
        AppSection.Charts => "Аналитика и графики",
        AppSection.Users => "Пользователи и роли",
        _ => section.ToString()
    };

    public static bool CanManageMaterials(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Manager;

    public static bool CanManageSuppliers(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Manager;

    public static bool CanManageDepartments(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Manager;

    public static bool CanManageRequests(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Manager;

    public static bool CanApproveRequests(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Manager;

    public static bool CanIssueRequests(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Storekeeper;

    public static bool CanManageOrders(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Manager;

    public static bool CanReceiveOrders(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Storekeeper;

    public static bool CanRecordMovements(string? roleCode) =>
        roleCode is RoleCodes.Admin or RoleCodes.Storekeeper;

    public static bool CanManageUsers(string? roleCode) =>
        roleCode == RoleCodes.Admin;

    public static bool CanBackupDatabase(string? roleCode) =>
        roleCode == RoleCodes.Admin;
}

/// <summary>
/// Текущая сессия авторизованного пользователя.
/// </summary>
public static class AppSession
{
    public static User? CurrentUser { get; set; }
}
