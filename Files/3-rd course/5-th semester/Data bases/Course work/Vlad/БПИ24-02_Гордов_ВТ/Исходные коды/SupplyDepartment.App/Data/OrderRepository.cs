using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий заказов на закупку поставщикам.
/// </summary>
public sealed class OrderRepository
{
    private readonly DbConnectionFactory _factory;

    public OrderRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<PurchaseOrderFullView> GetAllFull(
        string? search = null,
        int? idSupplier = null,
        string? status = null,
        DateTime? dateFrom = null,
        DateTime? dateTo = null)
    {
        var sb = new StringBuilder("""
            SELECT id_order, order_number, id_supplier, supplier_name, supplier_inn,
                   id_user, manager_name, order_date, expected_date, status,
                   total_amount, items_count, total_qty_ordered, total_qty_received,
                   delivery_percent, comment
            FROM v_purchase_orders_full
            WHERE 1=1
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (!string.IsNullOrWhiteSpace(search))
        {
            sb.Append("""
                 AND (order_number LIKE @search
                      OR supplier_name LIKE @search
                      OR supplier_inn LIKE @search
                      OR manager_name LIKE @search
                      OR COALESCE(comment, '') LIKE @search)
                """);
            cmd.Parameters.AddWithValue("@search", $"%{search.Trim()}%");
        }

        if (idSupplier.HasValue && idSupplier.Value > 0)
        {
            sb.Append(" AND id_supplier = @id_supplier");
            cmd.Parameters.AddWithValue("@id_supplier", idSupplier.Value);
        }

        if (!string.IsNullOrWhiteSpace(status))
        {
            sb.Append(" AND status = @status");
            cmd.Parameters.AddWithValue("@status", status.Trim());
        }

        if (dateFrom.HasValue)
        {
            sb.Append(" AND order_date >= @date_from");
            cmd.Parameters.AddWithValue("@date_from", dateFrom.Value.Date);
        }

        if (dateTo.HasValue)
        {
            sb.Append(" AND order_date <= @date_to");
            cmd.Parameters.AddWithValue("@date_to", dateTo.Value.Date);
        }

        sb.Append(" ORDER BY order_date DESC, id_order DESC;");
        cmd.CommandText = sb.ToString();

        var list = new List<PurchaseOrderFullView>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(new PurchaseOrderFullView
            {
                IdOrder = reader.GetInt(0),
                OrderNumber = reader.GetString(1),
                IdSupplier = reader.GetInt(2),
                SupplierName = reader.GetString(3),
                SupplierInn = reader.GetString(4),
                IdUser = reader.GetInt(5),
                ManagerName = reader.GetString(6),
                OrderDate = reader.GetDateTime(7),
                ExpectedDate = reader.GetDateTime(8),
                Status = reader.GetString(9),
                TotalAmount = reader.GetDec(10),
                ItemsCount = reader.GetInt(11),
                TotalQtyOrdered = reader.GetDec(12),
                TotalQtyReceived = reader.GetDec(13),
                DeliveryPercent = reader.GetDec(14),
                Comment = reader.GetNullableString(15)
            });
        }

        return list;
    }

    public PurchaseOrder? GetById(int idOrder)
    {
        const string sql = """
            SELECT id_order, order_number, id_supplier, id_user,
                   order_date, expected_date, status, total_amount, comment
            FROM purchase_orders
            WHERE id_order = @id_order;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_order", idOrder);

        using var reader = cmd.ExecuteReader();
        if (!reader.Read())
        {
            return null;
        }

        return new PurchaseOrder
        {
            IdOrder = reader.GetInt(0),
            OrderNumber = reader.GetString(1),
            IdSupplier = reader.GetInt(2),
            IdUser = reader.GetInt(3),
            OrderDate = reader.GetDateTime(4),
            ExpectedDate = reader.GetDateTime(5),
            Status = reader.GetString(6),
            TotalAmount = reader.GetDec(7),
            Comment = reader.GetNullableString(8)
        };
    }

    public List<OrderItem> GetItems(int idOrder)
    {
        const string sql = """
            SELECT oi.id_order_item, oi.id_order, oi.id_material,
                   m.sku, m.material_name, m.unit,
                   oi.qty_ordered, oi.qty_received, oi.unit_price
            FROM order_items oi
            INNER JOIN materials m ON m.id_material = oi.id_material
            WHERE oi.id_order = @id_order
            ORDER BY oi.id_order_item;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_order", idOrder);

        var list = new List<OrderItem>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(new OrderItem
            {
                IdOrderItem = reader.GetInt(0),
                IdOrder = reader.GetInt(1),
                IdMaterial = reader.GetInt(2),
                MaterialSku = reader.GetString(3),
                MaterialName = reader.GetString(4),
                Unit = reader.GetString(5),
                QtyOrdered = reader.GetDec(6),
                QtyReceived = reader.GetDec(7),
                UnitPrice = reader.GetDec(8)
            });
        }

        return list;
    }

    public int CreateWithItems(PurchaseOrder order, IEnumerable<OrderItem> items)
    {
        using var conn = _factory.OpenConnection();
        using var tx = conn.BeginTransaction();
        try
        {
            const string insertOrderSql = """
                INSERT INTO purchase_orders
                    (order_number, id_supplier, id_user, order_date, expected_date, status, total_amount, comment)
                VALUES
                    (@order_number, @id_supplier, @id_user, @order_date, @expected_date, @status, 0.00, @comment);
                SELECT LAST_INSERT_ID();
                """;

            using var cmd = new MySqlCommand(insertOrderSql, conn, tx);
            cmd.Parameters.AddWithValue("@order_number", order.OrderNumber.Trim());
            cmd.Parameters.AddWithValue("@id_supplier", order.IdSupplier);
            cmd.Parameters.AddWithValue("@id_user", order.IdUser);
            cmd.Parameters.AddWithValue("@order_date", order.OrderDate.Date);
            cmd.Parameters.AddWithValue("@expected_date", order.ExpectedDate.Date);
            cmd.Parameters.AddWithValue("@status", order.Status);
            cmd.Parameters.AddWithValue("@comment", string.IsNullOrWhiteSpace(order.Comment) ? DBNull.Value : order.Comment.Trim());

            var idOrder = Convert.ToInt32(cmd.ExecuteScalar());

            const string insertItemSql = """
                INSERT INTO order_items (id_order, id_material, qty_ordered, qty_received, unit_price)
                VALUES (@id_order, @id_material, @qty_ordered, @qty_received, @unit_price);
                """;

            foreach (var item in items)
            {
                using var itemCmd = new MySqlCommand(insertItemSql, conn, tx);
                itemCmd.Parameters.AddWithValue("@id_order", idOrder);
                itemCmd.Parameters.AddWithValue("@id_material", item.IdMaterial);
                itemCmd.Parameters.AddWithValue("@qty_ordered", item.QtyOrdered);
                itemCmd.Parameters.AddWithValue("@qty_received", item.QtyReceived);
                itemCmd.Parameters.AddWithValue("@unit_price", item.UnitPrice);
                itemCmd.ExecuteNonQuery();
            }

            tx.Commit();
            return idOrder;
        }
        catch
        {
            tx.Rollback();
            throw;
        }
    }

    public void UpdateOrder(PurchaseOrder order)
    {
        const string sql = """
            UPDATE purchase_orders
               SET order_number = @order_number,
                   id_supplier = @id_supplier,
                   order_date = @order_date,
                   expected_date = @expected_date,
                   status = @status,
                   comment = @comment
             WHERE id_order = @id_order;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_order", order.IdOrder);
        cmd.Parameters.AddWithValue("@order_number", order.OrderNumber.Trim());
        cmd.Parameters.AddWithValue("@id_supplier", order.IdSupplier);
        cmd.Parameters.AddWithValue("@order_date", order.OrderDate.Date);
        cmd.Parameters.AddWithValue("@expected_date", order.ExpectedDate.Date);
        cmd.Parameters.AddWithValue("@status", order.Status);
        cmd.Parameters.AddWithValue("@comment", string.IsNullOrWhiteSpace(order.Comment) ? DBNull.Value : order.Comment.Trim());
        cmd.ExecuteNonQuery();
    }

    public string GenerateNextOrderNumber()
    {
        const string sql = "SELECT COALESCE(MAX(id_order), 0) + 1 FROM purchase_orders;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        var nextNum = Convert.ToInt32(cmd.ExecuteScalar());
        var year = DateTime.Today.Year;

        while (true)
        {
            var candidate = $"ЗК-{year}-{nextNum:0000}";
            using var checkCmd = new MySqlCommand(
                "SELECT COUNT(*) FROM purchase_orders WHERE order_number = @num;", conn);
            checkCmd.Parameters.AddWithValue("@num", candidate);
            if (Convert.ToInt32(checkCmd.ExecuteScalar()) == 0)
            {
                return candidate;
            }
            nextNum++;
        }
    }

    public void UpdateWithItems(PurchaseOrder order, IEnumerable<OrderItem> items)
    {
        var desiredItems = items.ToList();
        using var conn = _factory.OpenConnection();
        using var tx = conn.BeginTransaction();
        try
        {
            const string updateOrderSql = """
                UPDATE purchase_orders
                   SET order_number = @order_number,
                       id_supplier = @id_supplier,
                       order_date = @order_date,
                       expected_date = @expected_date,
                       status = @status,
                       comment = @comment
                 WHERE id_order = @id_order;
                """;

            using (var cmd = new MySqlCommand(updateOrderSql, conn, tx))
            {
                cmd.Parameters.AddWithValue("@id_order", order.IdOrder);
                cmd.Parameters.AddWithValue("@order_number", order.OrderNumber.Trim());
                cmd.Parameters.AddWithValue("@id_supplier", order.IdSupplier);
                cmd.Parameters.AddWithValue("@order_date", order.OrderDate.Date);
                cmd.Parameters.AddWithValue("@expected_date", order.ExpectedDate.Date);
                cmd.Parameters.AddWithValue("@status", order.Status);
                cmd.Parameters.AddWithValue("@comment", string.IsNullOrWhiteSpace(order.Comment) ? DBNull.Value : order.Comment.Trim());
                cmd.ExecuteNonQuery();
            }

            var existing = new Dictionary<int, (int IdOrderItem, decimal QtyReceived)>();
            const string selectExistingSql = """
                SELECT id_order_item, id_material, qty_received
                FROM order_items
                WHERE id_order = @id_order;
                """;
            using (var selCmd = new MySqlCommand(selectExistingSql, conn, tx))
            {
                selCmd.Parameters.AddWithValue("@id_order", order.IdOrder);
                using var reader = selCmd.ExecuteReader();
                while (reader.Read())
                {
                    existing[reader.GetInt(1)] = (reader.GetInt(0), reader.GetDec(2));
                }
            }

            var desiredByMaterial = desiredItems.ToDictionary(i => i.IdMaterial);

            foreach (var (idMaterial, (idOrderItem, qtyReceived)) in existing)
            {
                if (!desiredByMaterial.ContainsKey(idMaterial))
                {
                    if (qtyReceived > 0)
                    {
                        throw new InvalidOperationException(
                            "Нельзя удалить позицию, по которой уже принята поставка на склад.");
                    }

                    using var delCmd = new MySqlCommand(
                        "DELETE FROM order_items WHERE id_order_item = @id;", conn, tx);
                    delCmd.Parameters.AddWithValue("@id", idOrderItem);
                    delCmd.ExecuteNonQuery();
                }
            }

            foreach (var item in desiredItems)
            {
                if (existing.TryGetValue(item.IdMaterial, out var ex))
                {
                    if (item.QtyOrdered < ex.QtyReceived)
                    {
                        throw new InvalidOperationException(
                            $"Заказанное количество по материалу «{item.MaterialName}» не может быть меньше уже принятого ({ex.QtyReceived:N3}).");
                    }

                    using var updCmd = new MySqlCommand("""
                        UPDATE order_items
                           SET qty_ordered = @qty_ordered,
                               unit_price = @unit_price
                         WHERE id_order_item = @id_order_item;
                        """, conn, tx);
                    updCmd.Parameters.AddWithValue("@qty_ordered", item.QtyOrdered);
                    updCmd.Parameters.AddWithValue("@unit_price", item.UnitPrice);
                    updCmd.Parameters.AddWithValue("@id_order_item", ex.IdOrderItem);
                    updCmd.ExecuteNonQuery();
                }
                else
                {
                    using var insCmd = new MySqlCommand("""
                        INSERT INTO order_items (id_order, id_material, qty_ordered, qty_received, unit_price)
                        VALUES (@id_order, @id_material, @qty_ordered, 0, @unit_price);
                        """, conn, tx);
                    insCmd.Parameters.AddWithValue("@id_order", order.IdOrder);
                    insCmd.Parameters.AddWithValue("@id_material", item.IdMaterial);
                    insCmd.Parameters.AddWithValue("@qty_ordered", item.QtyOrdered);
                    insCmd.Parameters.AddWithValue("@unit_price", item.UnitPrice);
                    insCmd.ExecuteNonQuery();
                }
            }

            tx.Commit();
        }
        catch
        {
            tx.Rollback();
            throw;
        }
    }

    /// <summary>
    /// Формирует список позиций заказа для ликвидации дефицита ТМЦ (до 150% от min_stock, но не менее 1).
    /// </summary>
    public static List<OrderItem> BuildDeficitOrderItems(IEnumerable<MaterialStockView> deficitMaterials)
    {
        return deficitMaterials
            .Where(m => m.IsDeficit || m.CurrentStock <= m.MinStock)
            .Select(m =>
            {
                var targetStock = m.MinStock * 1.5m;
                var recommendedQty = Math.Max(1m, Math.Ceiling(targetStock - m.CurrentStock));
                return new OrderItem
                {
                    IdMaterial = m.IdMaterial,
                    MaterialSku = m.Sku,
                    MaterialName = m.MaterialName,
                    Unit = m.Unit,
                    QtyOrdered = recommendedQty,
                    QtyReceived = 0m,
                    UnitPrice = m.UnitPrice > 0m ? m.UnitPrice : 1.00m
                };
            })
            .ToList();
    }

    public void UpdateStatus(int idOrder, string status)
    {
        const string sql = "UPDATE purchase_orders SET status = @status WHERE id_order = @id_order;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_order", idOrder);
        cmd.Parameters.AddWithValue("@status", status);
        cmd.ExecuteNonQuery();
    }

    public void Delete(int idOrder)
    {
        const string sql = "DELETE FROM purchase_orders WHERE id_order = @id_order;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_order", idOrder);
        cmd.ExecuteNonQuery();
    }

    /// <summary>
    /// Вызывает хранимую процедуру sp_receive_order_item (транзакционная приёмка партии по заказу).
    /// </summary>
    public void ReceiveOrderItem(
        int idOrderItem,
        decimal qty,
        int idUser,
        string? docNumber = null,
        string? notes = null)
    {
        const string sql = "CALL sp_receive_order_item(@p_id_order_item, @p_qty, @p_id_user, @p_doc_number, @p_notes);";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@p_id_order_item", idOrderItem);
        cmd.Parameters.AddWithValue("@p_qty", qty);
        cmd.Parameters.AddWithValue("@p_id_user", idUser);
        cmd.Parameters.AddWithValue("@p_doc_number", docNumber ?? string.Empty);
        cmd.Parameters.AddWithValue("@p_notes", notes ?? string.Empty);
        cmd.ExecuteNonQuery();
    }
}
