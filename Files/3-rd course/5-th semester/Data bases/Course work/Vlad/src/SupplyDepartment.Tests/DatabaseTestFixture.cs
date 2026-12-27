using SupplyDepartment.App.Data;
using Xunit;

namespace SupplyDepartment.Tests;

/// <summary>
/// Общая фикстура подключения к реальной БД supply_department для интеграционных тестов.
/// </summary>
public sealed class DatabaseTestFixture
{
    public DbConnectionFactory Factory { get; }

    public DatabaseTestFixture()
    {
        var configPath = Path.Combine(AppContext.BaseDirectory, "appsettings.json");
        Factory = new DbConnectionFactory(configPath);

        if (!Factory.TestConnection(out var message))
        {
            throw new InvalidOperationException($"Нет подключения к тестовой БД supply_department: {message}");
        }
    }
}

[CollectionDefinition("Database")]
public sealed class DatabaseCollection : ICollectionFixture<DatabaseTestFixture>
{
}
