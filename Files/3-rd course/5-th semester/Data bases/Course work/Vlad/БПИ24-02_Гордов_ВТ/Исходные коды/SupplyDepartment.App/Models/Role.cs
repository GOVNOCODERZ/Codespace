namespace SupplyDepartment.App.Models;

/// <summary>
/// Роль пользователя в системе (RBAC).
/// </summary>
public sealed class Role
{
    public int IdRole { get; set; }
    public string RoleCode { get; set; } = string.Empty;
    public string RoleName { get; set; } = string.Empty;
    public string? Description { get; set; }

    public override string ToString() => RoleName;
}
