using SupplyDepartment.App.Data;
using Xunit;

namespace SupplyDepartment.Tests;

[Collection("Database")]
public sealed class CatalogAndDeficitTests
{
    private readonly DbConnectionFactory _factory;

    public CatalogAndDeficitTests(DatabaseTestFixture fixture)
    {
        _factory = fixture.Factory;
    }

    [Fact]
    public void MaterialRepository_ReadsCatalogAndDeficitPositions()
    {
        var repo = new MaterialRepository(_factory);

        var all = repo.GetAllStock();
        var deficit = repo.GetDeficitMaterials();
        var categories = repo.GetCategories();
        var units = repo.GetDistinctUnits();

        Assert.True(all.Count >= 30);
        Assert.True(categories.Count >= 6);
        Assert.NotEmpty(units);
        Assert.True(deficit.Count >= 5);
        Assert.All(deficit, item =>
        {
            Assert.True(item.IsDeficit);
            Assert.True(item.CurrentStock <= item.MinStock);
        });

        var filtered = repo.GetAllStock(search: "МЕТ-001");
        Assert.Single(filtered);
        Assert.Equal("МЕТ-001", filtered[0].Sku);
    }

    [Fact]
    public void AllRepositories_ReadSeededDataWithoutSqlErrors()
    {
        var suppliers = new SupplierRepository(_factory).GetAll();
        var departments = new DepartmentRepository(_factory).GetAll();
        var requests = new RequestRepository(_factory).GetAllFull();
        var orders = new OrderRepository(_factory).GetAllFull();
        var movements = new MovementRepository(_factory).GetAllFull();
        var users = new UserRepository(_factory).GetAll();
        var roles = new UserRepository(_factory).GetAllRoles();

        var reportRepo = new ReportRepository(_factory);
        var procBySupplier = reportRepo.GetSupplierProcurement();
        var monthlySpend = reportRepo.GetMonthlySpend();
        var stockByCat = reportRepo.GetStockValueByCategory();
        var turnover = reportRepo.GetMaterialTurnoverReport();

        Assert.True(suppliers.Count >= 10);
        Assert.True(departments.Count >= 6);
        Assert.True(requests.Count >= 20);
        Assert.True(orders.Count >= 20);
        Assert.True(movements.Count >= 60);
        Assert.True(users.Count >= 4);
        Assert.Equal(3, roles.Count);

        Assert.NotEmpty(procBySupplier);
        Assert.NotEmpty(monthlySpend);
        Assert.NotEmpty(stockByCat);
        Assert.NotEmpty(turnover);
    }
}
