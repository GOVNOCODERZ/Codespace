using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий журнала движения ТМЦ на складе.
/// </summary>
public sealed class MovementRepository
{
    private readonly DbConnectionFactory _factory;

    public MovementRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<StockMovementFullView> GetAllFull(
        string? search = null,
        string? movementType = null,
        int? idMaterial = null,
        DateTime? dateFrom = null,
        DateTime? dateTo = null)
    {
        var sb = new StringBuilder("""
            SELECT id_movement, doc_number, movement_type, movement_date, id_material,
                   sku, material_name, category_name, unit, quantity, unit_price, line_amount,
                   id_order, order_number, supplier_name, id_department, dept_name,
                   id_request, request_number, counterparty_name, id_user, user_name, notes
            FROM v_stock_movements_full
            WHERE 1=1
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (!string.IsNullOrWhiteSpace(search))
        {
            sb.Append("""
                 AND (doc_number LIKE @search
                      OR sku LIKE @search
                      OR material_name LIKE @search
                      OR counterparty_name LIKE @search
                      OR COALESCE(notes, '') LIKE @search)
                """);
            cmd.Parameters.AddWithValue("@search", $"%{search.Trim()}%");
        }

        if (!string.IsNullOrWhiteSpace(movementType))
        {
            sb.Append(" AND movement_type = @movement_type");
            cmd.Parameters.AddWithValue("@movement_type", movementType.Trim());
        }

        if (idMaterial.HasValue && idMaterial.Value > 0)
        {
            sb.Append(" AND id_material = @id_material");
            cmd.Parameters.AddWithValue("@id_material", idMaterial.Value);
        }

        if (dateFrom.HasValue)
        {
            sb.Append(" AND movement_date >= @date_from");
            cmd.Parameters.AddWithValue("@date_from", dateFrom.Value.Date);
        }

        if (dateTo.HasValue)
        {
            sb.Append(" AND movement_date < @date_to_excl");
            cmd.Parameters.AddWithValue("@date_to_excl", dateTo.Value.Date.AddDays(1));
        }

        sb.Append(" ORDER BY movement_date DESC, id_movement DESC;");
        cmd.CommandText = sb.ToString();

        var list = new List<StockMovementFullView>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(ReadFull(reader));
        }

        return list;
    }

    public List<StockMovementFullView> GetRecentByMaterial(int idMaterial, int limit = 5)
    {
        const string sql = """
            SELECT id_movement, doc_number, movement_type, movement_date, id_material,
                   sku, material_name, category_name, unit, quantity, unit_price, line_amount,
                   id_order, order_number, supplier_name, id_department, dept_name,
                   id_request, request_number, counterparty_name, id_user, user_name, notes
            FROM v_stock_movements_full
            WHERE id_material = @id_material
            ORDER BY movement_date DESC, id_movement DESC
            LIMIT @limit;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_material", idMaterial);
        cmd.Parameters.AddWithValue("@limit", Math.Max(1, limit));

        var list = new List<StockMovementFullView>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(ReadFull(reader));
        }

        return list;
    }

    public List<InvoiceLine> GetInvoiceLines(string docNumber, string movementType)
    {
        const string sql = """
            SELECT id_movement, doc_number, movement_type, movement_date, id_material,
                   sku, material_name, unit, quantity, unit_price, line_amount,
                   id_order, order_number, order_date,
                   supplier_name, supplier_inn, supplier_address, supplier_phone,
                   id_department, dept_name, dept_head_name,
                   id_request, request_number, request_date,
                   id_user, user_name, notes
            FROM v_movement_invoice_lines
            WHERE doc_number = @doc_number
              AND movement_type = @movement_type
            ORDER BY movement_date ASC, id_movement ASC;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@doc_number", docNumber.Trim());
        cmd.Parameters.AddWithValue("@movement_type", movementType.Trim());

        var list = new List<InvoiceLine>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(new InvoiceLine
            {
                IdMovement = reader.GetInt(0),
                DocNumber = reader.GetString(1),
                MovementType = reader.GetString(2),
                MovementDate = reader.GetDateTime(3),
                IdMaterial = reader.GetInt(4),
                Sku = reader.GetString(5),
                MaterialName = reader.GetString(6),
                Unit = reader.GetString(7),
                Quantity = reader.GetDec(8),
                UnitPrice = reader.GetDec(9),
                LineAmount = reader.GetDec(10),
                IdOrder = reader.GetNullableInt32(11),
                OrderNumber = reader.GetNullableString(12),
                OrderDate = reader.IsDBNull(13) ? null : reader.GetDateTime(13),
                SupplierName = reader.GetNullableString(14),
                SupplierInn = reader.GetNullableString(15),
                SupplierAddress = reader.GetNullableString(16),
                SupplierPhone = reader.GetNullableString(17),
                IdDepartment = reader.GetNullableInt32(18),
                DeptName = reader.GetNullableString(19),
                DeptHeadName = reader.GetNullableString(20),
                IdRequest = reader.GetNullableInt32(21),
                RequestNumber = reader.GetNullableString(22),
                RequestDate = reader.IsDBNull(23) ? null : reader.GetDateTime(23),
                IdUser = reader.GetInt(24),
                UserName = reader.GetString(25),
                Notes = reader.GetNullableString(26)
            });
        }

        return list;
    }

    public string? GetLastDocNumberByUser(int idUser, string movementType)
    {
        const string sql = """
            SELECT doc_number
            FROM stock_movements
            WHERE id_user = @id_user
              AND movement_type = @movement_type
            ORDER BY id_movement DESC
            LIMIT 1;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_user", idUser);
        cmd.Parameters.AddWithValue("@movement_type", movementType);
        var result = cmd.ExecuteScalar();
        return result is null or DBNull ? null : Convert.ToString(result);
    }

    private static StockMovementFullView ReadFull(MySqlDataReader reader) => new()
    {
        IdMovement = reader.GetInt(0),
        DocNumber = reader.GetString(1),
        MovementType = reader.GetString(2),
        MovementDate = reader.GetDateTime(3),
        IdMaterial = reader.GetInt(4),
        Sku = reader.GetString(5),
        MaterialName = reader.GetString(6),
        CategoryName = reader.GetString(7),
        Unit = reader.GetString(8),
        Quantity = reader.GetDec(9),
        UnitPrice = reader.GetDec(10),
        LineAmount = reader.GetDec(11),
        IdOrder = reader.GetNullableInt32(12),
        OrderNumber = reader.GetNullableString(13),
        SupplierName = reader.GetNullableString(14),
        IdDepartment = reader.GetNullableInt32(15),
        DeptName = reader.GetNullableString(16),
        IdRequest = reader.GetNullableInt32(17),
        RequestNumber = reader.GetNullableString(18),
        CounterpartyName = reader.GetString(19),
        IdUser = reader.GetInt(20),
        UserName = reader.GetString(21),
        Notes = reader.GetNullableString(22)
    };

    public int Create(StockMovement movement)
    {
        const string sql = """
            INSERT INTO stock_movements (
                doc_number, movement_type, movement_date, id_material,
                quantity, unit_price, id_order, id_department, id_request, id_user, notes
            ) VALUES (
                @doc_number, @movement_type, @movement_date, @id_material,
                @quantity, @unit_price, @id_order, @id_department, @id_request, @id_user, @notes
            );
            SELECT LAST_INSERT_ID();
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@doc_number", movement.DocNumber.Trim());
        cmd.Parameters.AddWithValue("@movement_type", movement.MovementType);
        cmd.Parameters.AddWithValue("@movement_date", movement.MovementDate);
        cmd.Parameters.AddWithValue("@id_material", movement.IdMaterial);
        cmd.Parameters.AddWithValue("@quantity", movement.Quantity);
        cmd.Parameters.AddWithValue("@unit_price", movement.UnitPrice);
        cmd.Parameters.AddWithValue("@id_order", (object?)movement.IdOrder ?? DBNull.Value);
        cmd.Parameters.AddWithValue("@id_department", (object?)movement.IdDepartment ?? DBNull.Value);
        cmd.Parameters.AddWithValue("@id_request", (object?)movement.IdRequest ?? DBNull.Value);
        cmd.Parameters.AddWithValue("@id_user", movement.IdUser);
        cmd.Parameters.AddWithValue("@notes", string.IsNullOrWhiteSpace(movement.Notes) ? DBNull.Value : movement.Notes.Trim());
        return Convert.ToInt32(cmd.ExecuteScalar());
    }

    public string GenerateNextDocNumber(string movementType)
    {
        var prefix = movementType == "Расход" ? "РН" : "ПН";
        const string sql = "SELECT COALESCE(MAX(id_movement), 0) + 1 FROM stock_movements;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        var nextNum = Convert.ToInt32(cmd.ExecuteScalar());
        return $"{prefix}-{DateTime.Today.Year}-{nextNum:0000}";
    }

    public void Delete(int idMovement)
    {
        const string sql = "DELETE FROM stock_movements WHERE id_movement = @id_movement;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_movement", idMovement);
        cmd.ExecuteNonQuery();
    }
}
