namespace SupplyDepartment.App.Models;

/// <summary>
/// Учётная запись пользователя системы.
/// </summary>
public sealed class User
{
    public int IdUser { get; set; }
    public string Login { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public int IdRole { get; set; }
    public string RoleCode { get; set; } = string.Empty;
    public string RoleName { get; set; } = string.Empty;
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; }

    public string StatusText => IsActive ? "Активен" : "Заблокирован";

    public override string ToString() => $"{FullName} ({RoleName})";
}
