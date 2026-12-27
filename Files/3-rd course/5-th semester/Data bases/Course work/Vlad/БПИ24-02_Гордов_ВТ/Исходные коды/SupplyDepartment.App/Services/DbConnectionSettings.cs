using MySqlConnector;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Параметры подключения к серверу MySQL 5.7.
/// </summary>
public sealed class DbConnectionSettings
{
    public string Server { get; set; } = "localhost";
    public uint Port { get; set; } = 3306;
    public string Database { get; set; } = "supply_department";
    public string UserId { get; set; } = "root";
    public string Password { get; set; } = string.Empty;
    public string CharSet { get; set; } = "utf8mb4";

    /// <summary>
    /// Формирует строку подключения MySqlConnector.
    /// </summary>
    public string ToConnectionString()
    {
        var builder = new MySqlConnectionStringBuilder
        {
            Server = Server.Trim(),
            Port = Port,
            Database = Database.Trim(),
            UserID = UserId.Trim(),
            Password = Password,
            CharacterSet = string.IsNullOrWhiteSpace(CharSet) ? "utf8mb4" : CharSet.Trim(),
            SslMode = MySqlSslMode.Preferred,
            AllowUserVariables = true
        };
        return builder.ConnectionString;
    }

    /// <summary>
    /// Разбирает строку подключения в структурированный объект настроек.
    /// </summary>
    public static DbConnectionSettings FromConnectionString(string connectionString)
    {
        var builder = new MySqlConnectionStringBuilder(connectionString);
        return new DbConnectionSettings
        {
            Server = string.IsNullOrWhiteSpace(builder.Server) ? "localhost" : builder.Server,
            Port = builder.Port == 0 ? 3306u : builder.Port,
            Database = string.IsNullOrWhiteSpace(builder.Database) ? "supply_department" : builder.Database,
            UserId = string.IsNullOrWhiteSpace(builder.UserID) ? "root" : builder.UserID,
            Password = builder.Password ?? string.Empty,
            CharSet = string.IsNullOrWhiteSpace(builder.CharacterSet) ? "utf8mb4" : builder.CharacterSet
        };
    }
}
