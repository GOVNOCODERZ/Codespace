using System.Diagnostics;
using System.Globalization;
using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Data;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Результат создания резервной копии базы данных (.sql).
/// </summary>
public sealed record DatabaseBackupResult(
    string FilePath,
    long FileSizeBytes,
    bool UsedMysqldump,
    string MethodDescription);

/// <summary>
/// Сервис резервного копирования БД MySQL 5.7 через mysqldump.exe с резервным SQL-генератором на C#.
/// </summary>
public sealed class DatabaseBackupService
{
    private readonly DbConnectionFactory _factory;

    private static readonly string[] KnownMysqldumpPaths =
    [
        @"E:\MySQL_5_7\mysql-5.7\bin\mysqldump.exe",
        @"C:\Program Files\MySQL\MySQL Server 5.7\bin\mysqldump.exe",
        @"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe",
        @"C:\xampp\mysql\bin\mysqldump.exe"
    ];

    public DatabaseBackupService(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public static string? FindMysqldumpExecutable(string? explicitPath = null)
    {
        if (!string.IsNullOrWhiteSpace(explicitPath) && File.Exists(explicitPath))
        {
            return explicitPath;
        }

        foreach (var candidate in KnownMysqldumpPaths)
        {
            if (File.Exists(candidate))
            {
                return candidate;
            }
        }

        var pathEnv = Environment.GetEnvironmentVariable("PATH");
        if (!string.IsNullOrWhiteSpace(pathEnv))
        {
            foreach (var dir in pathEnv.Split(Path.PathSeparator, StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
            {
                var candidate = Path.Combine(dir, "mysqldump.exe");
                if (File.Exists(candidate))
                {
                    return candidate;
                }
            }
        }

        return null;
    }

    public DatabaseBackupResult CreateBackup(string outputFilePath, string? mysqldumpPath = null)
    {
        if (string.IsNullOrWhiteSpace(outputFilePath))
        {
            throw new ArgumentException("Укажите путь для сохранения файла резервной копии.", nameof(outputFilePath));
        }

        EnsureParentDirectory(outputFilePath);

        var exePath = FindMysqldumpExecutable(mysqldumpPath);
        if (!string.IsNullOrWhiteSpace(exePath))
        {
            var settings = _factory.GetSettings();
            var psi = new ProcessStartInfo
            {
                FileName = exePath,
                UseShellExecute = false,
                CreateNoWindow = true,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                StandardOutputEncoding = Encoding.UTF8,
                StandardErrorEncoding = Encoding.UTF8
            };

            psi.ArgumentList.Add($"--host={settings.Server}");
            psi.ArgumentList.Add($"--port={settings.Port}");
            psi.ArgumentList.Add($"--user={settings.UserId}");
            psi.ArgumentList.Add("--default-character-set=utf8mb4");
            psi.ArgumentList.Add("--single-transaction");
            psi.ArgumentList.Add("--routines");
            psi.ArgumentList.Add("--triggers");
            psi.ArgumentList.Add($"--result-file={outputFilePath}");
            psi.ArgumentList.Add(settings.Database);

            if (!string.IsNullOrEmpty(settings.Password))
            {
                psi.Environment["MYSQL_PWD"] = settings.Password;
            }

            using var proc = Process.Start(psi)
                ?? throw new InvalidOperationException($"Не удалось запустить процесс {exePath}.");

            var stderr = proc.StandardError.ReadToEnd();
            _ = proc.StandardOutput.ReadToEnd();
            proc.WaitForExit();

            if (proc.ExitCode != 0)
            {
                throw new InvalidOperationException(
                    $"mysqldump.exe завершился с кодом {proc.ExitCode}: {stderr.Trim()}");
            }

            var info = new FileInfo(outputFilePath);
            if (!info.Exists || info.Length == 0)
            {
                throw new InvalidOperationException("Файл резервной копии не создан или пуст.");
            }

            return new DatabaseBackupResult(
                outputFilePath,
                info.Length,
                UsedMysqldump: true,
                MethodDescription: $"mysqldump.exe ({exePath})");
        }

        return CreateSqlDumpFallback(outputFilePath);
    }

    public DatabaseBackupResult CreateSqlDumpFallback(string outputFilePath)
    {
        if (string.IsNullOrWhiteSpace(outputFilePath))
        {
            throw new ArgumentException("Укажите путь для сохранения файла резервной копии.", nameof(outputFilePath));
        }

        EnsureParentDirectory(outputFilePath);

        var settings = _factory.GetSettings();
        using var conn = _factory.OpenConnection();

        var sb = new StringBuilder();
        sb.AppendLine($"-- Резервная копия БД `{settings.Database}` (встроенный SQL-генератор C#)");
        sb.AppendLine($"-- Дата создания: {DateTime.Now:yyyy-MM-dd HH:mm:ss}");
        sb.AppendLine();
        sb.AppendLine("SET NAMES utf8mb4;");
        sb.AppendLine("SET FOREIGN_KEY_CHECKS=0;");
        sb.AppendLine();

        var tables = GetObjectsByType(conn, "BASE TABLE");
        foreach (var table in tables)
        {
            sb.AppendLine($"DROP TABLE IF EXISTS `{EscapeIdentifier(table)}`;");
            var createTableSql = GetShowCreateStatement(conn, $"SHOW CREATE TABLE `{EscapeIdentifier(table)}`", 1);
            sb.AppendLine(createTableSql + ";");
            sb.AppendLine();

            AppendTableInserts(conn, table, sb);
        }

        var triggers = GetTriggerNames(conn);
        if (triggers.Count > 0)
        {
            sb.AppendLine("DELIMITER ;;");
            foreach (var trigger in triggers)
            {
                var createTriggerSql = GetShowCreateStatement(conn, $"SHOW CREATE TRIGGER `{EscapeIdentifier(trigger)}`", 2);
                if (!string.IsNullOrWhiteSpace(createTriggerSql))
                {
                    sb.AppendLine($"DROP TRIGGER IF EXISTS `{EscapeIdentifier(trigger)}`;;");
                    sb.AppendLine(createTriggerSql + ";;");
                    sb.AppendLine();
                }
            }
            sb.AppendLine("DELIMITER ;");
            sb.AppendLine();
        }

        var procedures = GetProcedureNames(conn, settings.Database);
        if (procedures.Count > 0)
        {
            sb.AppendLine("DELIMITER ;;");
            foreach (var procName in procedures)
            {
                var createProcSql = GetShowCreateStatement(conn, $"SHOW CREATE PROCEDURE `{EscapeIdentifier(procName)}`", 2);
                if (!string.IsNullOrWhiteSpace(createProcSql))
                {
                    sb.AppendLine($"DROP PROCEDURE IF EXISTS `{EscapeIdentifier(procName)}`;;");
                    sb.AppendLine(createProcSql + ";;");
                    sb.AppendLine();
                }
            }
            sb.AppendLine("DELIMITER ;");
            sb.AppendLine();
        }

        var views = GetObjectsByType(conn, "VIEW");
        foreach (var view in views)
        {
            sb.AppendLine($"DROP VIEW IF EXISTS `{EscapeIdentifier(view)}`;");
            var createViewSql = GetShowCreateStatement(conn, $"SHOW CREATE VIEW `{EscapeIdentifier(view)}`", 1);
            sb.AppendLine(createViewSql + ";");
            sb.AppendLine();
        }

        sb.AppendLine("SET FOREIGN_KEY_CHECKS=1;");

        File.WriteAllText(outputFilePath, sb.ToString(), new UTF8Encoding(encoderShouldEmitUTF8Identifier: false));

        var info = new FileInfo(outputFilePath);
        return new DatabaseBackupResult(
            outputFilePath,
            info.Length,
            UsedMysqldump: false,
            MethodDescription: "Встроенный SQL-генератор (без mysqldump.exe)");
    }

    private static List<string> GetObjectsByType(MySqlConnection conn, string tableType)
    {
        var list = new List<string>();
        using var cmd = new MySqlCommand("SHOW FULL TABLES WHERE Table_type = @type;", conn);
        cmd.Parameters.AddWithValue("@type", tableType);
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(reader.GetString(0));
        }

        return list;
    }

    private static List<string> GetTriggerNames(MySqlConnection conn)
    {
        var list = new List<string>();
        using var cmd = new MySqlCommand("SHOW TRIGGERS;", conn);
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(reader.GetString(0));
        }

        return list;
    }

    private static List<string> GetProcedureNames(MySqlConnection conn, string database)
    {
        var list = new List<string>();
        using var cmd = new MySqlCommand("SHOW PROCEDURE STATUS WHERE Db = @db;", conn);
        cmd.Parameters.AddWithValue("@db", database);
        using var reader = cmd.ExecuteReader();
        var nameOrdinal = reader.GetOrdinal("Name");
        while (reader.Read())
        {
            list.Add(reader.GetString(nameOrdinal));
        }

        return list;
    }

    private static string GetShowCreateStatement(MySqlConnection conn, string sql, int columnIndex)
    {
        using var cmd = new MySqlCommand(sql, conn);
        using var reader = cmd.ExecuteReader();
        if (reader.Read() && !reader.IsDBNull(columnIndex))
        {
            return reader.GetString(columnIndex);
        }

        return string.Empty;
    }

    private static void AppendTableInserts(MySqlConnection conn, string table, StringBuilder sb)
    {
        using var cmd = new MySqlCommand($"SELECT * FROM `{EscapeIdentifier(table)}`;", conn);
        using var reader = cmd.ExecuteReader();
        if (!reader.HasRows)
        {
            return;
        }

        var colNames = new string[reader.FieldCount];
        for (var i = 0; i < reader.FieldCount; i++)
        {
            colNames[i] = $"`{EscapeIdentifier(reader.GetName(i))}`";
        }

        var prefix = $"INSERT INTO `{EscapeIdentifier(table)}` ({string.Join(", ", colNames)}) VALUES ";
        while (reader.Read())
        {
            var values = new string[reader.FieldCount];
            for (var i = 0; i < reader.FieldCount; i++)
            {
                values[i] = FormatSqlValue(reader.GetValue(i));
            }

            sb.Append(prefix);
            sb.Append('(');
            sb.Append(string.Join(", ", values));
            sb.AppendLine(");");
        }

        sb.AppendLine();
    }

    private static string FormatSqlValue(object? value)
    {
        if (value is null or DBNull)
        {
            return "NULL";
        }

        return value switch
        {
            bool b => b ? "1" : "0",
            byte or sbyte or short or ushort or int or uint or long or ulong =>
                Convert.ToString(value, CultureInfo.InvariantCulture) ?? "0",
            float f => f.ToString(CultureInfo.InvariantCulture),
            double d => d.ToString(CultureInfo.InvariantCulture),
            decimal dec => dec.ToString(CultureInfo.InvariantCulture),
            DateTime dt => $"'{dt:yyyy-MM-dd HH:mm:ss}'",
            byte[] bytes => $"0x{Convert.ToHexString(bytes)}",
            _ => $"'{EscapeSqlString(Convert.ToString(value, CultureInfo.InvariantCulture) ?? string.Empty)}'"
        };
    }

    private static string EscapeSqlString(string s) =>
        s.Replace("\\", "\\\\")
            .Replace("'", "\\'")
            .Replace("\r", "\\r")
            .Replace("\n", "\\n")
            .Replace("\0", "\\0");

    private static string EscapeIdentifier(string identifier) =>
        identifier.Replace("`", "``");

    private static void EnsureParentDirectory(string filePath)
    {
        var dir = Path.GetDirectoryName(filePath);
        if (!string.IsNullOrWhiteSpace(dir))
        {
            Directory.CreateDirectory(dir);
        }
    }
}
