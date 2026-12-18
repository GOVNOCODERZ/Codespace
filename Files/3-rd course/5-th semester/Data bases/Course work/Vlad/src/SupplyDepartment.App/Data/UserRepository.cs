using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий пользователей и ролей системы.
/// </summary>
public sealed class UserRepository
{
    private readonly DbConnectionFactory _factory;

    public UserRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<User> GetAll(string? search = null, int? idRole = null, bool? isActive = null)
    {
        var sb = new StringBuilder("""
            SELECT u.id_user, u.login, u.password_hash, u.full_name,
                   u.id_role, r.role_code, r.role_name, u.is_active, u.created_at
            FROM users u
            INNER JOIN roles r ON r.id_role = u.id_role
            WHERE 1=1
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (!string.IsNullOrWhiteSpace(search))
        {
            sb.Append(" AND (u.login LIKE @search OR u.full_name LIKE @search)");
            cmd.Parameters.AddWithValue("@search", $"%{search.Trim()}%");
        }

        if (idRole.HasValue && idRole.Value > 0)
        {
            sb.Append(" AND u.id_role = @id_role");
            cmd.Parameters.AddWithValue("@id_role", idRole.Value);
        }

        if (isActive.HasValue)
        {
            sb.Append(" AND u.is_active = @is_active");
            cmd.Parameters.AddWithValue("@is_active", isActive.Value ? 1 : 0);
        }

        sb.Append(" ORDER BY u.id_user;");
        cmd.CommandText = sb.ToString();

        using var reader = cmd.ExecuteReader();

        var list = new List<User>();
        while (reader.Read())
        {
            list.Add(ReadUser(reader));
        }

        return list;
    }

    public int CountActiveAdmins(int? excludeUserId = null)
    {
        var sql = """
            SELECT COUNT(*)
            FROM users u
            INNER JOIN roles r ON r.id_role = u.id_role
            WHERE r.role_code = 'admin'
              AND u.is_active = 1
            """;

        if (excludeUserId.HasValue)
        {
            sql += " AND u.id_user <> @exclude_id";
        }

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        if (excludeUserId.HasValue)
        {
            cmd.Parameters.AddWithValue("@exclude_id", excludeUserId.Value);
        }

        return Convert.ToInt32(cmd.ExecuteScalar());
    }

    public User? GetById(int idUser)
    {
        const string sql = """
            SELECT u.id_user, u.login, u.password_hash, u.full_name,
                   u.id_role, r.role_code, r.role_name, u.is_active, u.created_at
            FROM users u
            INNER JOIN roles r ON r.id_role = u.id_role
            WHERE u.id_user = @id_user;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_user", idUser);
        using var reader = cmd.ExecuteReader();
        return reader.Read() ? ReadUser(reader) : null;
    }

    public List<Role> GetAllRoles()
    {
        const string sql = "SELECT id_role, role_code, role_name, description FROM roles ORDER BY id_role;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        using var reader = cmd.ExecuteReader();

        var list = new List<Role>();
        while (reader.Read())
        {
            list.Add(new Role
            {
                IdRole = reader.GetInt(0),
                RoleCode = reader.GetString(1),
                RoleName = reader.GetString(2),
                Description = reader.GetNullableString(3)
            });
        }

        return list;
    }

    public int Create(User user, string plainPassword)
    {
        const string sql = """
            INSERT INTO users (login, password_hash, full_name, id_role, is_active, created_at)
            VALUES (@login, @password_hash, @full_name, @id_role, @is_active, NOW());
            SELECT LAST_INSERT_ID();
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@login", user.Login.Trim());
        cmd.Parameters.AddWithValue("@password_hash", PasswordHelper.HashWithSalt(plainPassword));
        cmd.Parameters.AddWithValue("@full_name", user.FullName.Trim());
        cmd.Parameters.AddWithValue("@id_role", user.IdRole);
        cmd.Parameters.AddWithValue("@is_active", user.IsActive ? 1 : 0);
        return Convert.ToInt32(cmd.ExecuteScalar());
    }

    public void Update(User user)
    {
        const string sql = """
            UPDATE users
               SET login = @login,
                   full_name = @full_name,
                   id_role = @id_role,
                   is_active = @is_active
             WHERE id_user = @id_user;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_user", user.IdUser);
        cmd.Parameters.AddWithValue("@login", user.Login.Trim());
        cmd.Parameters.AddWithValue("@full_name", user.FullName.Trim());
        cmd.Parameters.AddWithValue("@id_role", user.IdRole);
        cmd.Parameters.AddWithValue("@is_active", user.IsActive ? 1 : 0);
        cmd.ExecuteNonQuery();
    }

    public void UpdatePassword(int idUser, string newPlainPassword)
    {
        const string sql = "UPDATE users SET password_hash = @password_hash WHERE id_user = @id_user;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_user", idUser);
        cmd.Parameters.AddWithValue("@password_hash", PasswordHelper.HashWithSalt(newPlainPassword));
        cmd.ExecuteNonQuery();
    }

    public void SetActive(int idUser, bool isActive)
    {
        const string sql = "UPDATE users SET is_active = @is_active WHERE id_user = @id_user;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_user", idUser);
        cmd.Parameters.AddWithValue("@is_active", isActive ? 1 : 0);
        cmd.ExecuteNonQuery();
    }

    public void Delete(int idUser)
    {
        const string sql = "DELETE FROM users WHERE id_user = @id_user;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_user", idUser);
        cmd.ExecuteNonQuery();
    }

    private static User ReadUser(MySqlDataReader r) => new()
    {
        IdUser = r.GetInt(0),
        Login = r.GetString(1),
        PasswordHash = r.GetString(2),
        FullName = r.GetString(3),
        IdRole = r.GetInt(4),
        RoleCode = r.GetString(5),
        RoleName = r.GetString(6),
        IsActive = r.GetInt(7) == 1,
        CreatedAt = r.GetDateTime(8)
    };
}
