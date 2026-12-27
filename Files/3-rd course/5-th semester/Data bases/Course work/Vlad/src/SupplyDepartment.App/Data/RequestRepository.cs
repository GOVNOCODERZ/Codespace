using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий внутренних заявок подразделений на снабжение.
/// </summary>
public sealed class RequestRepository
{
    private readonly DbConnectionFactory _factory;

    public RequestRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<SupplyRequestFullView> GetAllFull(
        string? search = null,
        int? idDepartment = null,
        string? status = null,
        DateTime? dateFrom = null,
        DateTime? dateTo = null)
    {
        var sb = new StringBuilder("""
            SELECT id_request, request_number, id_department, dept_name, id_user, author_name,
                   request_date, needed_date, status, items_count, total_qty_requested,
                   total_qty_issued, fulfillment_percent, comment
            FROM v_supply_requests_full
            WHERE 1=1
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (!string.IsNullOrWhiteSpace(search))
        {
            sb.Append("""
                 AND (request_number LIKE @search
                      OR dept_name LIKE @search
                      OR author_name LIKE @search
                      OR COALESCE(comment, '') LIKE @search)
                """);
            cmd.Parameters.AddWithValue("@search", $"%{search.Trim()}%");
        }

        if (idDepartment.HasValue && idDepartment.Value > 0)
        {
            sb.Append(" AND id_department = @id_department");
            cmd.Parameters.AddWithValue("@id_department", idDepartment.Value);
        }

        if (!string.IsNullOrWhiteSpace(status))
        {
            sb.Append(" AND status = @status");
            cmd.Parameters.AddWithValue("@status", status.Trim());
        }

        if (dateFrom.HasValue)
        {
            sb.Append(" AND request_date >= @date_from");
            cmd.Parameters.AddWithValue("@date_from", dateFrom.Value.Date);
        }

        if (dateTo.HasValue)
        {
            sb.Append(" AND request_date <= @date_to");
            cmd.Parameters.AddWithValue("@date_to", dateTo.Value.Date);
        }

        sb.Append(" ORDER BY request_date DESC, id_request DESC;");
        cmd.CommandText = sb.ToString();

        var list = new List<SupplyRequestFullView>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(new SupplyRequestFullView
            {
                IdRequest = reader.GetInt(0),
                RequestNumber = reader.GetString(1),
                IdDepartment = reader.GetInt(2),
                DeptName = reader.GetString(3),
                IdUser = reader.GetInt(4),
                AuthorName = reader.GetString(5),
                RequestDate = reader.GetDateTime(6),
                NeededDate = reader.GetDateTime(7),
                Status = reader.GetString(8),
                ItemsCount = reader.GetInt(9),
                TotalQtyRequested = reader.GetDec(10),
                TotalQtyIssued = reader.GetDec(11),
                FulfillmentPercent = reader.GetDec(12),
                Comment = reader.GetNullableString(13)
            });
        }

        return list;
    }

    public SupplyRequest? GetById(int idRequest)
    {
        const string sql = """
            SELECT id_request, request_number, id_department, id_user,
                   request_date, needed_date, status, comment
            FROM supply_requests
            WHERE id_request = @id_request;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_request", idRequest);

        using var reader = cmd.ExecuteReader();
        if (!reader.Read())
        {
            return null;
        }

        return new SupplyRequest
        {
            IdRequest = reader.GetInt(0),
            RequestNumber = reader.GetString(1),
            IdDepartment = reader.GetInt(2),
            IdUser = reader.GetInt(3),
            RequestDate = reader.GetDateTime(4),
            NeededDate = reader.GetDateTime(5),
            Status = reader.GetString(6),
            Comment = reader.GetNullableString(7)
        };
    }

    public List<RequestItem> GetItems(int idRequest)
    {
        const string sql = """
            SELECT ri.id_request_item, ri.id_request, ri.id_material,
                   m.sku, m.material_name, m.unit, m.current_stock,
                   ri.qty_requested, ri.qty_issued
            FROM request_items ri
            INNER JOIN materials m ON m.id_material = ri.id_material
            WHERE ri.id_request = @id_request
            ORDER BY ri.id_request_item;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_request", idRequest);

        var list = new List<RequestItem>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(new RequestItem
            {
                IdRequestItem = reader.GetInt(0),
                IdRequest = reader.GetInt(1),
                IdMaterial = reader.GetInt(2),
                MaterialSku = reader.GetString(3),
                MaterialName = reader.GetString(4),
                Unit = reader.GetString(5),
                CurrentStock = reader.GetDec(6),
                QtyRequested = reader.GetDec(7),
                QtyIssued = reader.GetDec(8)
            });
        }

        return list;
    }

    public int CreateWithItems(SupplyRequest request, IEnumerable<RequestItem> items)
    {
        using var conn = _factory.OpenConnection();
        using var tx = conn.BeginTransaction();
        try
        {
            const string insertReqSql = """
                INSERT INTO supply_requests
                    (request_number, id_department, id_user, request_date, needed_date, status, comment)
                VALUES
                    (@request_number, @id_department, @id_user, @request_date, @needed_date, @status, @comment);
                SELECT LAST_INSERT_ID();
                """;

            using var cmd = new MySqlCommand(insertReqSql, conn, tx);
            cmd.Parameters.AddWithValue("@request_number", request.RequestNumber.Trim());
            cmd.Parameters.AddWithValue("@id_department", request.IdDepartment);
            cmd.Parameters.AddWithValue("@id_user", request.IdUser);
            cmd.Parameters.AddWithValue("@request_date", request.RequestDate.Date);
            cmd.Parameters.AddWithValue("@needed_date", request.NeededDate.Date);
            cmd.Parameters.AddWithValue("@status", request.Status);
            cmd.Parameters.AddWithValue("@comment", string.IsNullOrWhiteSpace(request.Comment) ? DBNull.Value : request.Comment.Trim());

            var idRequest = Convert.ToInt32(cmd.ExecuteScalar());

            const string insertItemSql = """
                INSERT INTO request_items (id_request, id_material, qty_requested, qty_issued)
                VALUES (@id_request, @id_material, @qty_requested, @qty_issued);
                """;

            foreach (var item in items)
            {
                using var itemCmd = new MySqlCommand(insertItemSql, conn, tx);
                itemCmd.Parameters.AddWithValue("@id_request", idRequest);
                itemCmd.Parameters.AddWithValue("@id_material", item.IdMaterial);
                itemCmd.Parameters.AddWithValue("@qty_requested", item.QtyRequested);
                itemCmd.Parameters.AddWithValue("@qty_issued", item.QtyIssued);
                itemCmd.ExecuteNonQuery();
            }

            tx.Commit();
            return idRequest;
        }
        catch
        {
            tx.Rollback();
            throw;
        }
    }

    public void UpdateRequest(SupplyRequest request)
    {
        const string sql = """
            UPDATE supply_requests
               SET request_number = @request_number,
                   id_department = @id_department,
                   request_date = @request_date,
                   needed_date = @needed_date,
                   status = @status,
                   comment = @comment
             WHERE id_request = @id_request;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_request", request.IdRequest);
        cmd.Parameters.AddWithValue("@request_number", request.RequestNumber.Trim());
        cmd.Parameters.AddWithValue("@id_department", request.IdDepartment);
        cmd.Parameters.AddWithValue("@request_date", request.RequestDate.Date);
        cmd.Parameters.AddWithValue("@needed_date", request.NeededDate.Date);
        cmd.Parameters.AddWithValue("@status", request.Status);
        cmd.Parameters.AddWithValue("@comment", string.IsNullOrWhiteSpace(request.Comment) ? DBNull.Value : request.Comment.Trim());
        cmd.ExecuteNonQuery();
    }

    public string GenerateNextRequestNumber()
    {
        const string sql = "SELECT COALESCE(MAX(id_request), 0) + 1 FROM supply_requests;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        var nextNum = Convert.ToInt32(cmd.ExecuteScalar());
        var year = DateTime.Today.Year;

        while (true)
        {
            var candidate = $"ЗВ-{year}-{nextNum:0000}";
            using var checkCmd = new MySqlCommand(
                "SELECT COUNT(*) FROM supply_requests WHERE request_number = @num;", conn);
            checkCmd.Parameters.AddWithValue("@num", candidate);
            if (Convert.ToInt32(checkCmd.ExecuteScalar()) == 0)
            {
                return candidate;
            }
            nextNum++;
        }
    }

    public void UpdateWithItems(SupplyRequest request, IEnumerable<RequestItem> items)
    {
        var desiredItems = items.ToList();
        using var conn = _factory.OpenConnection();
        using var tx = conn.BeginTransaction();
        try
        {
            const string updateReqSql = """
                UPDATE supply_requests
                   SET request_number = @request_number,
                       id_department = @id_department,
                       request_date = @request_date,
                       needed_date = @needed_date,
                       status = @status,
                       comment = @comment
                 WHERE id_request = @id_request;
                """;

            using (var cmd = new MySqlCommand(updateReqSql, conn, tx))
            {
                cmd.Parameters.AddWithValue("@id_request", request.IdRequest);
                cmd.Parameters.AddWithValue("@request_number", request.RequestNumber.Trim());
                cmd.Parameters.AddWithValue("@id_department", request.IdDepartment);
                cmd.Parameters.AddWithValue("@request_date", request.RequestDate.Date);
                cmd.Parameters.AddWithValue("@needed_date", request.NeededDate.Date);
                cmd.Parameters.AddWithValue("@status", request.Status);
                cmd.Parameters.AddWithValue("@comment", string.IsNullOrWhiteSpace(request.Comment) ? DBNull.Value : request.Comment.Trim());
                cmd.ExecuteNonQuery();
            }

            var existing = new Dictionary<int, (int IdRequestItem, decimal QtyIssued)>();
            const string selectExistingSql = """
                SELECT id_request_item, id_material, qty_issued
                FROM request_items
                WHERE id_request = @id_request;
                """;
            using (var selCmd = new MySqlCommand(selectExistingSql, conn, tx))
            {
                selCmd.Parameters.AddWithValue("@id_request", request.IdRequest);
                using var reader = selCmd.ExecuteReader();
                while (reader.Read())
                {
                    existing[reader.GetInt(1)] = (reader.GetInt(0), reader.GetDec(2));
                }
            }

            var desiredByMaterial = desiredItems.ToDictionary(i => i.IdMaterial);

            foreach (var (idMaterial, (idRequestItem, qtyIssued)) in existing)
            {
                if (!desiredByMaterial.ContainsKey(idMaterial))
                {
                    if (qtyIssued > 0)
                    {
                        throw new InvalidOperationException(
                            "Нельзя удалить позицию, по которой уже выполнена выдача со склада.");
                    }

                    using var delCmd = new MySqlCommand(
                        "DELETE FROM request_items WHERE id_request_item = @id;", conn, tx);
                    delCmd.Parameters.AddWithValue("@id", idRequestItem);
                    delCmd.ExecuteNonQuery();
                }
            }

            foreach (var item in desiredItems)
            {
                if (existing.TryGetValue(item.IdMaterial, out var ex))
                {
                    if (item.QtyRequested < ex.QtyIssued)
                    {
                        throw new InvalidOperationException(
                            $"Запрошенное количество по материалу «{item.MaterialName}» не может быть меньше уже выданного ({ex.QtyIssued:N3}).");
                    }

                    using var updCmd = new MySqlCommand("""
                        UPDATE request_items
                           SET qty_requested = @qty_requested
                         WHERE id_request_item = @id_request_item;
                        """, conn, tx);
                    updCmd.Parameters.AddWithValue("@qty_requested", item.QtyRequested);
                    updCmd.Parameters.AddWithValue("@id_request_item", ex.IdRequestItem);
                    updCmd.ExecuteNonQuery();
                }
                else
                {
                    using var insCmd = new MySqlCommand("""
                        INSERT INTO request_items (id_request, id_material, qty_requested, qty_issued)
                        VALUES (@id_request, @id_material, @qty_requested, 0);
                        """, conn, tx);
                    insCmd.Parameters.AddWithValue("@id_request", request.IdRequest);
                    insCmd.Parameters.AddWithValue("@id_material", item.IdMaterial);
                    insCmd.Parameters.AddWithValue("@qty_requested", item.QtyRequested);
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

    public void UpdateStatus(int idRequest, string status)
    {
        const string sql = "UPDATE supply_requests SET status = @status WHERE id_request = @id_request;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_request", idRequest);
        cmd.Parameters.AddWithValue("@status", status);
        cmd.ExecuteNonQuery();
    }

    public void Delete(int idRequest)
    {
        const string sql = "DELETE FROM supply_requests WHERE id_request = @id_request;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_request", idRequest);
        cmd.ExecuteNonQuery();
    }

    /// <summary>
    /// Вызывает хранимую процедуру sp_issue_material_for_request (транзакционная выдача ТМЦ по заявке).
    /// </summary>
    public void IssueMaterialForRequest(
        int idRequestItem,
        decimal qty,
        int idUser,
        string? docNumber = null,
        string? notes = null)
    {
        const string sql = "CALL sp_issue_material_for_request(@p_id_request_item, @p_qty, @p_id_user, @p_doc_number, @p_notes);";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@p_id_request_item", idRequestItem);
        cmd.Parameters.AddWithValue("@p_qty", qty);
        cmd.Parameters.AddWithValue("@p_id_user", idUser);
        cmd.Parameters.AddWithValue("@p_doc_number", docNumber ?? string.Empty);
        cmd.Parameters.AddWithValue("@p_notes", notes ?? string.Empty);
        cmd.ExecuteNonQuery();
    }
}
