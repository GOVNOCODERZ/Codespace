using MySqlConnector;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using Xunit;

namespace SupplyDepartment.Tests;

[Collection("Database")]
public sealed class StockMovementTriggerTests
{
    private readonly DbConnectionFactory _factory;

    public StockMovementTriggerTests(DatabaseTestFixture fixture)
    {
        _factory = fixture.Factory;
    }

    [Fact]
    public void CreateOutgoingMovement_ExceedingCurrentStock_ThrowsSqlState45000AndPreservesStock()
    {
        var materialRepo = new MaterialRepository(_factory);
        var movementRepo = new MovementRepository(_factory);

        var materialBefore = materialRepo.GetById(1);
        Assert.NotNull(materialBefore);

        var excessiveMovement = new StockMovement
        {
            DocNumber = "TEST-CS-NEG-01",
            MovementType = "Расход",
            MovementDate = DateTime.Now,
            IdMaterial = 1,
            Quantity = materialBefore!.CurrentStock + 10000m,
            UnitPrice = materialBefore.UnitPrice,
            IdDepartment = 1,
            IdUser = 3,
            Notes = "Интеграционный тест запрета списания в минус"
        };

        var ex = Assert.Throws<MySqlException>(() => movementRepo.Create(excessiveMovement));
        Assert.Equal("45000", ex.SqlState);
        Assert.Contains("Недостаточно остатка на складе", ex.Message);

        var materialAfter = materialRepo.GetById(1);
        Assert.NotNull(materialAfter);
        Assert.Equal(materialBefore.CurrentStock, materialAfter!.CurrentStock);
    }
}
