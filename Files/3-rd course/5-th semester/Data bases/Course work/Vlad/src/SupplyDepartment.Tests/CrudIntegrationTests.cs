using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using Xunit;

namespace SupplyDepartment.Tests;

[Collection("Database")]
public sealed class CrudIntegrationTests
{
    private readonly DbConnectionFactory _factory;

    public CrudIntegrationTests(DatabaseTestFixture fixture)
    {
        _factory = fixture.Factory;
    }

    [Fact]
    public void CategoryAndMaterialCrud_PersistsDeficitStateAndCleansUp()
    {
        var repo = new MaterialRepository(_factory);
        var suffix = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        int? catId = null;
        int? matId = null;

        try
        {
            catId = repo.CreateCategory(new MaterialCategory
            {
                CategoryName = $"TEST_CAT_{suffix}",
                Description = "Тестовая категория"
            });

            matId = repo.CreateMaterial(new Material
            {
                Sku = $"TST-{suffix}",
                MaterialName = $"Тестовый материал {suffix}",
                IdCategory = catId.Value,
                Unit = "шт",
                MinStock = 20m,
                CurrentStock = 10m,
                UnitPrice = 150.50m,
                Description = "Автотест CRUD"
            });

            var stock = repo.GetStockById(matId.Value);
            Assert.NotNull(stock);
            Assert.True(stock!.IsDeficit);
            Assert.Equal(10m, stock.DeficitQty);

            var entity = repo.GetById(matId.Value)!;
            entity.CurrentStock = 25m;
            repo.UpdateMaterial(entity);

            var updatedStock = repo.GetStockById(matId.Value);
            Assert.NotNull(updatedStock);
            Assert.False(updatedStock!.IsDeficit);
        }
        finally
        {
            if (matId.HasValue) repo.DeleteMaterial(matId.Value);
            if (catId.HasValue) repo.DeleteCategory(catId.Value);
        }
    }

    [Fact]
    public void SupplierAndDepartmentCrud_SupportsFiltersAndCleansUp()
    {
        var supplierRepo = new SupplierRepository(_factory);
        var deptRepo = new DepartmentRepository(_factory);
        var suffix = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        var inn = $"99{Random.Shared.Next(10000000, 99999999)}";
        int? supplierId = null;
        int? deptId = null;

        try
        {
            supplierId = supplierRepo.Create(new Supplier
            {
                SupplierName = $"ООО ТестСнаб {suffix}",
                Inn = inn,
                Rating = 4.85m,
                Email = "test@snab.ru",
                ContactPerson = "Тестов Т.Т."
            });

            var filteredSuppliers = supplierRepo.GetAll(inn, 4.50m);
            Assert.Contains(filteredSuppliers, s => s.IdSupplier == supplierId.Value);

            deptId = deptRepo.Create(new Department
            {
                DeptName = $"Тестовый цех {suffix}",
                HeadName = "Иванов И.И.",
                Phone = "+7-391-000-00-00",
                MonthlyBudget = 123456.78m
            });

            var filteredDepts = deptRepo.GetAll(suffix, 100000m);
            Assert.Contains(filteredDepts, d => d.IdDepartment == deptId.Value);
        }
        finally
        {
            if (supplierId.HasValue) supplierRepo.Delete(supplierId.Value);
            if (deptId.HasValue) deptRepo.Delete(deptId.Value);
        }
    }

    [Fact]
    public void RequestUpdateWithItems_UpdatesHeaderAndItemsTransactionally()
    {
        var reqRepo = new RequestRepository(_factory);
        var suffix = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        int? reqId = null;

        try
        {
            var req = new SupplyRequest
            {
                RequestNumber = $"TST-SR-{suffix}",
                IdDepartment = 1,
                IdUser = 2,
                RequestDate = DateTime.Today,
                NeededDate = DateTime.Today.AddDays(4),
                Status = "Новая",
                Comment = "Начальный комментарий"
            };

            reqId = reqRepo.CreateWithItems(req,
            [
                new RequestItem { IdMaterial = 1, MaterialName = "M1", QtyRequested = 5m },
                new RequestItem { IdMaterial = 2, MaterialName = "M2", QtyRequested = 8m }
            ]);

            req.IdRequest = reqId.Value;
            req.Status = "Согласована";
            req.Comment = "Обновлённый комментарий";

            reqRepo.UpdateWithItems(req,
            [
                new RequestItem { IdMaterial = 1, MaterialName = "M1", QtyRequested = 12m },
                new RequestItem { IdMaterial = 3, MaterialName = "M3", QtyRequested = 4m }
            ]);

            var updated = reqRepo.GetById(reqId.Value);
            Assert.NotNull(updated);
            Assert.Equal("Согласована", updated!.Status);

            var items = reqRepo.GetItems(reqId.Value);
            Assert.Equal(2, items.Count);
            Assert.Contains(items, i => i.IdMaterial == 1 && i.QtyRequested == 12m);
            Assert.Contains(items, i => i.IdMaterial == 3 && i.QtyRequested == 4m);
            Assert.DoesNotContain(items, i => i.IdMaterial == 2);
        }
        finally
        {
            if (reqId.HasValue) reqRepo.Delete(reqId.Value);
        }
    }

    [Fact]
    public void OrderUpdateWithItems_RecalculatesTotalAmountViaTriggers()
    {
        var orderRepo = new OrderRepository(_factory);
        var suffix = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        int? orderId = null;

        try
        {
            var order = new PurchaseOrder
            {
                OrderNumber = $"TST-PO-{suffix}",
                IdSupplier = 1,
                IdUser = 2,
                OrderDate = DateTime.Today,
                ExpectedDate = DateTime.Today.AddDays(7),
                Status = "Черновик",
                Comment = "Тест обновления заказа"
            };

            orderId = orderRepo.CreateWithItems(order,
            [
                new OrderItem { IdMaterial = 1, MaterialName = "M1", QtyOrdered = 2m, UnitPrice = 100m },
                new OrderItem { IdMaterial = 2, MaterialName = "M2", QtyOrdered = 3m, UnitPrice = 50m }
            ]);

            Assert.Equal(350.00m, orderRepo.GetById(orderId.Value)!.TotalAmount);

            order.IdOrder = orderId.Value;
            order.Status = "Отправлен";
            orderRepo.UpdateWithItems(order,
            [
                new OrderItem { IdMaterial = 1, MaterialName = "M1", QtyOrdered = 5m, UnitPrice = 120m },
                new OrderItem { IdMaterial = 3, MaterialName = "M3", QtyOrdered = 2m, UnitPrice = 200m }
            ]);

            var updated = orderRepo.GetById(orderId.Value);
            Assert.NotNull(updated);
            Assert.Equal("Отправлен", updated!.Status);
            Assert.Equal(1000.00m, updated.TotalAmount);
        }
        finally
        {
            if (orderId.HasValue) orderRepo.Delete(orderId.Value);
        }
    }

    [Theory]
    [InlineData("admin", "admin123")]
    [InlineData("manager", "manager123")]
    [InlineData("storekeeper", "store123")]
    public void MainForm_RendersAllAllowedStage3SectionsWithoutExceptions(string login, string password)
    {
        Exception? threadException = null;

        var thread = new Thread(() =>
        {
            try
            {
                var authRepo = new AuthRepository(_factory);
                var auth = authRepo.AuthenticateDetailed(login, password);
                Assert.Equal(AuthStatus.Success, auth.Status);

                using var form = new MainForm(_factory, auth.User!);
                var sections = new[]
                {
                    AppSection.Materials,
                    AppSection.Suppliers,
                    AppSection.Departments,
                    AppSection.SupplyRequests,
                    AppSection.PurchaseOrders,
                    AppSection.StockMovements
                };

                foreach (var section in sections)
                {
                    if (RolePermissions.CanAccessSection(auth.User!.RoleCode, section))
                    {
                        form.SelectSection(section);
                    }
                }
            }
            catch (Exception ex)
            {
                threadException = ex;
            }
        });

        thread.SetApartmentState(ApartmentState.STA);
        thread.Start();
        thread.Join();

        Assert.Null(threadException);
    }
}
