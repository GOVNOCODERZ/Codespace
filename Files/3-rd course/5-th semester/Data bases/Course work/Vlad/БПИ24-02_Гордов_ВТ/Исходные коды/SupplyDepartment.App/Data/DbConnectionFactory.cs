using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Json.Nodes;
using MySqlConnector;
using SupplyDepartment.App.Services;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Фабрика подключений к MySQL 5.7 и менеджер конфигурации appsettings.json.
/// </summary>
public sealed class DbConnectionFactory
{
    private const string DefaultFallbackConnectionString =
        "Server=localhost;Port=3306;Database=supply_department;User ID=root;Password=;CharSet=utf8mb4;";

    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        WriteIndented = true,
        Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping
    };

    private string _connectionString;

    public string ConfigFilePath { get; }

    public DbConnectionFactory()
        : this(Path.Combine(AppContext.BaseDirectory, "appsettings.json"))
    {
    }

    public DbConnectionFactory(string configFilePath)
    {
        ConfigFilePath = configFilePath;
        _connectionString = LoadConnectionString(configFilePath);
    }

    private DbConnectionFactory(string configFilePath, string connectionString)
    {
        ConfigFilePath = configFilePath;
        _connectionString = NormalizeConnectionString(connectionString);
    }

    public static DbConnectionFactory FromConnectionString(string connectionString) =>
        new(Path.Combine(AppContext.BaseDirectory, "appsettings.json"), connectionString);

    public string ConnectionString => _connectionString;

    public DbConnectionSettings GetSettings() =>
        DbConnectionSettings.FromConnectionString(_connectionString);

    public void SaveSettings(DbConnectionSettings settings)
    {
        ArgumentNullException.ThrowIfNull(settings);
        SaveConnectionString(settings.ToConnectionString());
    }

    public void SaveConnectionString(string connectionString)
    {
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new ArgumentException("Строка подключения не может быть пустой.", nameof(connectionString));
        }

        _connectionString = NormalizeConnectionString(connectionString);

        JsonObject root;
        if (File.Exists(ConfigFilePath))
        {
            var existingJson = File.ReadAllText(ConfigFilePath);
            root = JsonNode.Parse(existingJson) as JsonObject ?? new JsonObject();
        }
        else
        {
            root = new JsonObject();
        }

        var connStrings = root["ConnectionStrings"] as JsonObject ?? new JsonObject();
        connStrings["DefaultConnection"] = _connectionString;
        root["ConnectionStrings"] = connStrings;

        var dir = Path.GetDirectoryName(ConfigFilePath);
        if (!string.IsNullOrWhiteSpace(dir))
        {
            Directory.CreateDirectory(dir);
        }

        File.WriteAllText(ConfigFilePath, root.ToJsonString(JsonOptions));
    }

    public MySqlConnection CreateConnection() => new(_connectionString);

    public MySqlConnection OpenConnection()
    {
        var conn = CreateConnection();
        conn.Open();
        return conn;
    }

    public bool TestConnection(out string message) =>
        TestConnection(_connectionString, out message);

    public static bool TestConnection(string connectionString, out string message)
    {
        try
        {
            using var conn = new MySqlConnection(NormalizeConnectionString(connectionString));
            conn.Open();
            using var cmd = new MySqlCommand("SELECT VERSION(), DATABASE();", conn);
            using var reader = cmd.ExecuteReader();
            if (reader.Read())
            {
                var version = reader.IsDBNull(0) ? "?" : reader.GetString(0);
                var db = reader.IsDBNull(1) ? "?" : reader.GetString(1);
                message = $"Подключение успешно (MySQL {version}, БД: {db}).";
                return true;
            }

            message = "Подключение установлено.";
            return true;
        }
        catch (Exception ex)
        {
            message = $"Ошибка подключения: {ex.Message}";
            return false;
        }
    }

    private static string LoadConnectionString(string configPath)
    {
        if (!File.Exists(configPath))
        {
            return NormalizeConnectionString(DefaultFallbackConnectionString);
        }

        try
        {
            using var doc = JsonDocument.Parse(File.ReadAllText(configPath));
            if (doc.RootElement.TryGetProperty("ConnectionStrings", out var csObj) &&
                csObj.TryGetProperty("DefaultConnection", out var connElem))
            {
                var raw = connElem.GetString();
                if (!string.IsNullOrWhiteSpace(raw))
                {
                    return NormalizeConnectionString(raw);
                }
            }
        }
        catch
        {
            // При повреждённом JSON используем строку подключения по умолчанию.
        }

        return NormalizeConnectionString(DefaultFallbackConnectionString);
    }

    private static string NormalizeConnectionString(string raw)
    {
        return DbConnectionSettings.FromConnectionString(raw).ToConnectionString();
    }
}

internal static class DbReaderExtensions
{
    public static string? GetNullableString(this MySqlDataReader r, int ordinal) =>
        r.IsDBNull(ordinal) ? null : r.GetString(ordinal);

    public static int? GetNullableInt32(this MySqlDataReader r, int ordinal) =>
        r.IsDBNull(ordinal) ? null : Convert.ToInt32(r.GetValue(ordinal));

    public static DateTime? GetNullableDateTime(this MySqlDataReader r, int ordinal) =>
        r.IsDBNull(ordinal) ? null : r.GetDateTime(ordinal);

    public static int GetInt(this MySqlDataReader r, int ordinal) =>
        Convert.ToInt32(r.GetValue(ordinal));

    public static decimal GetDec(this MySqlDataReader r, int ordinal) =>
        r.IsDBNull(ordinal) ? 0m : Convert.ToDecimal(r.GetValue(ordinal));
}
