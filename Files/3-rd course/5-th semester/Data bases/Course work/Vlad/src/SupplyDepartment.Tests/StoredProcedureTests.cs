using MySqlConnector;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using Xunit;

namespace SupplyDepartment.Tests;

[Collection("Database")]
public sealed class StoredProcedureTests
{
    private readonly DbConnectionFactory _factory;

    public StoredProcedureTests(DatabaseTestFixture fixture)
    {
        _factory = fixture.Factory;
    }

    [Fact]
    public void ReceiveOrderItem_UpdatesOrderStatusAndStock_AndCleansUp()
    {
        var materialRepo = new MaterialRepository(_factory);
        var orderRepo = new OrderRepository(_factory);

        var stockBefore = materialRepo.GetById(1)!.CurrentStock;
        var suffix = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        var doc1 = $"TEST-CS-IN1-{suffix}";
        var doc2 = $"TEST-CS-IN2-{suffix}";

        int? createdOrderId = null;

        try
        {
            var order = new PurchaseOrder
            {
                OrderNumber = $"TEST-CS-PO-{suffix}",
                IdSupplier = 1,
                IdUser = 2,
                OrderDate = DateTime.Today,
                ExpectedDate = DateTime.Today.AddDays(5),
                Status = "Отправлен",
                Comment = "Автотест sp_receive_order_item"
            };

            createdOrderId = orderRepo.CreateWithItems(order,
            [
                new OrderItem
                {
                    IdMaterial = 1,
                    QtyOrdered = 10m,
                    QtyReceived = 0m,
                    UnitPrice = 100m
                }
            ]);

            var persistedOrder = orderRepo.GetById(createdOrderId.Value);
            Assert.NotNull(persistedOrder);
            Assert.Equal(1000.00m, persistedOrder!.TotalAmount);

            var items = orderRepo.GetItems(createdOrderId.Value);
            var itemId = Assert.Single(items).IdOrderItem;

            // Частичная приёмка (4 из 10)
            orderRepo.ReceiveOrderItem(itemId, 4m, 3, doc1, "Частичная приёмка");
            Assert.Equal("Частично поставлен", orderRepo.GetById(createdOrderId.Value)!.Status);
            Assert.Equal(stockBefore + 4m, materialRepo.GetById(1)!.CurrentStock);

            // Полная приёмка (оставшиеся 6 из 10)
            orderRepo.ReceiveOrderItem(itemId, 6m, 3, doc2, "Окончательная приёмка");
            Assert.Equal("Поставлен", orderRepo.GetById(createdOrderId.Value)!.Status);
            Assert.Equal(stockBefore + 10m, materialRepo.GetById(1)!.CurrentStock);

            // Попытка принять сверх заказанного должна быть заблокирована процедурой
            var ex = Assert.Throws<MySqlException>(() =>
                orderRepo.ReceiveOrderItem(itemId, 1m, 3, $"TEST-CS-ERR-{suffix}", "Лишняя приёмка"));
            Assert.Equal("45000", ex.SqlState);
        }
        finally
        {
            CleanupOrderTestArtifacts(createdOrderId, 1, stockBefore, doc1, doc2);
        }
    }

    [Fact]
    public void IssueMaterialForRequest_UpdatesRequestStatusAndStock_AndCleansUp()
    {
        var materialRepo = new MaterialRepository(_factory);
        var requestRepo = new RequestRepository(_factory);

        var stockBefore = materialRepo.GetById(1)!.CurrentStock;
        Assert.True(stockBefore >= 5m, "Для теста выдачи нужен остаток материала #1 >= 5.");

        var suffix = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        var docOut = $"TEST-CS-OUT-{suffix}";
        int? createdRequestId = null;

        try
        {
            var request = new SupplyRequest
            {
                RequestNumber = $"TEST-CS-SR-{suffix}",
                IdDepartment = 1,
                IdUser = 2,
                RequestDate = DateTime.Today,
                NeededDate = DateTime.Today.AddDays(3),
                Status = "Согласована",
                Comment = "Автотест sp_issue_material_for_request"
            };

            createdRequestId = requestRepo.CreateWithItems(request,
            [
                new RequestItem
                {
                    IdMaterial = 1,
                    QtyRequested = 3m,
                    QtyIssued = 0m
                }
            ]);

            var itemId = Assert.Single(requestRepo.GetItems(createdRequestId.Value)).IdRequestItem;

            requestRepo.IssueMaterialForRequest(itemId, 3m, 3, docOut, "Выдача по автотесту");

            Assert.Equal("Выполнена", requestRepo.GetById(createdRequestId.Value)!.Status);
            Assert.Equal(stockBefore - 3m, materialRepo.GetById(1)!.CurrentStock);
        }
        finally
        {
            CleanupRequestTestArtifacts(createdRequestId, 1, stockBefore, docOut);
        }
    }

    private void CleanupOrderTestArtifacts(int? idOrder, int idMaterial, decimal originalStock, params string[] docNumbers)
    {
        using var conn = _factory.OpenConnection();
        foreach (var doc in docNumbers)
        {
            using var delMv = new MySqlCommand("DELETE FROM stock_movements WHERE doc_number = @doc;", conn);
            delMv.Parameters.AddWithValue("@doc", doc);
            delMv.ExecuteNonQuery();
        }

        using (var restore = new MySqlCommand("UPDATE materials SET current_stock = @stock WHERE id_material = @id;", conn))
        {
            restore.Parameters.AddWithValue("@stock", originalStock);
            restore.Parameters.AddWithValue("@id", idMaterial);
            restore.ExecuteNonQuery();
        }

        if (idOrder.HasValue)
        {
            using var delOrder = new MySqlCommand("DELETE FROM purchase_orders WHERE id_order = @id;", conn);
            delOrder.Parameters.AddWithValue("@id", idOrder.Value);
            delOrder.ExecuteNonQuery();
        }
    }

    private void CleanupRequestTestArtifacts(int? idRequest, int idMaterial, decimal originalStock, params string[] docNumbers)
    {
        using var conn = _factory.OpenConnection();
        foreach (var doc in docNumbers)
        {
            using var delMv = new MySqlCommand("DELETE FROM stock_movements WHERE doc_number = @doc;", conn);
            delMv.Parameters.AddWithValue("@doc", doc);
            delMv.ExecuteNonQuery();
        }

        using (var restore = new MySqlCommand("UPDATE materials SET current_stock = @stock WHERE id_material = @id;", conn))
        {
            restore.Parameters.AddWithValue("@stock", originalStock);
            restore.Parameters.AddWithValue("@id", idMaterial);
            restore.ExecuteNonQuery();
        }

        if (idRequest.HasValue)
        {
            using var delReq = new MySqlCommand("DELETE FROM supply_requests WHERE id_request = @id;", conn);
            delReq.Parameters.AddWithValue("@id", idRequest.Value);
            delReq.ExecuteNonQuery();
        }
    }
}
