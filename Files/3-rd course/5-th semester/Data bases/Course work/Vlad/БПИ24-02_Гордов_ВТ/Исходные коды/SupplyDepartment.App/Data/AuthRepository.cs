using MySqlConnector;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий аутентификации пользователей.
/// </summary>
public sealed class AuthRepository
{
    private readonly DbConnectionFactory _factory;

    public AuthRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public User? GetByLogin(string login)
    {
        if (string.IsNullOrWhiteSpace(login))
        {
            return null;
        }

        const string sql = """
            SELECT u.id_user, u.login, u.password_hash, u.full_name,
                   u.id_role, r.role_code, r.role_name, u.is_active, u.created_at
            FROM users u
            INNER JOIN roles r ON r.id_role = u.id_role
            WHERE u.login = @login
            LIMIT 1;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@login", login.Trim());

        using var reader = cmd.ExecuteReader();
        if (!reader.Read())
        {
            return null;
        }

        return new User
        {
            IdUser = reader.GetInt(0),
            Login = reader.GetString(1),
            PasswordHash = reader.GetString(2),
            FullName = reader.GetString(3),
            IdRole = reader.GetInt(4),
            RoleCode = reader.GetString(5),
            RoleName = reader.GetString(6),
            IsActive = reader.GetInt(7) == 1,
            CreatedAt = reader.GetDateTime(8)
        };
    }

    public AuthResult AuthenticateDetailed(string login, string password)
    {
        var user = GetByLogin(login);
        if (user is null)
        {
            return new AuthResult(AuthStatus.UserNotFound, null, "Пользователь с таким логином не найден.");
        }

        if (!user.IsActive)
        {
            return new AuthResult(AuthStatus.UserInactive, null, "Учётная запись заблокирована администратором.");
        }

        if (!PasswordHelper.Verify(password, user.PasswordHash))
        {
            return new AuthResult(AuthStatus.WrongPassword, null, "Неверный пароль.");
        }

        return new AuthResult(AuthStatus.Success, user, "Вход выполнен успешно.");
    }

    public User? Authenticate(string login, string password)
    {
        var result = AuthenticateDetailed(login, password);
        return result.Status == AuthStatus.Success ? result.User : null;
    }
}
