using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий аналитических отчётов и данных для графиков.
/// </summary>
public sealed class ReportRepository
{
    private readonly DbConnectionFactory _factory;

    public ReportRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<SupplierProcurementReportRow> GetSupplierProcurement(
        DateTime? dateFrom = null,
        DateTime? dateTo = null,
        int? idSupplier = null)
    {
        var sb = new StringBuilder("""
            SELECT
                s.id_supplier,
                s.supplier_name,
                s.inn,
                s.rating,
                COUNT(po.id_order) AS orders_count,
                COALESCE(SUM(CASE WHEN po.status = 'Поставлен' THEN 1 ELSE 0 END), 0) AS completed_orders_count,
                COALESCE(SUM(po.total_amount), 0.00) AS total_procurement_amount,
                COALESCE(ROUND(AVG(po.total_amount), 2), 0.00) AS avg_order_amount,
                MAX(po.order_date) AS last_order_date
            FROM suppliers s
            LEFT JOIN purchase_orders po
                ON po.id_supplier = s.id_supplier
               AND po.status <> 'Отменён'
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (dateFrom.HasValue)
        {
            sb.Append(" AND po.order_date >= @date_from");
            cmd.Parameters.AddWithValue("@date_from", dateFrom.Value.Date);
        }

        if (dateTo.HasValue)
        {
            sb.Append(" AND po.order_date <= @date_to");
            cmd.Parameters.AddWithValue("@date_to", dateTo.Value.Date);
        }

        sb.Append(" WHERE 1=1");

        if (idSupplier.HasValue && idSupplier.Value > 0)
        {
            sb.Append(" AND s.id_supplier = @id_supplier");
            cmd.Parameters.AddWithValue("@id_supplier", idSupplier.Value);
        }

        sb.Append("""
            
            GROUP BY s.id_supplier, s.supplier_name, s.inn, s.rating
            ORDER BY total_procurement_amount DESC, s.supplier_name;
            """);

        cmd.CommandText = sb.ToString();

        var list = new List<SupplierProcurementReportRow>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(new SupplierProcurementReportRow
            {
                IdSupplier = reader.GetInt(0),
                SupplierName = reader.GetString(1),
                Inn = reader.GetString(2),
                Rating = reader.GetDec(3),
                OrdersCount = reader.GetInt(4),
                CompletedOrdersCount = reader.GetInt(5),
                TotalProcurementAmount = reader.GetDec(6),
                AvgOrderAmount = reader.GetDec(7),
                LastOrderDate = reader.GetNullableDateTime(8)
            });
        }

        return list;
    }

    public List<MonthlySpendReportRow> GetMonthlySpend(
        DateTime? dateFrom = null,
        DateTime? dateTo = null)
    {
        var sb = new StringBuilder("""
            SELECT
                DATE_FORMAT(po.order_date, '%Y-%m') AS month_key,
                YEAR(po.order_date) AS order_year,
                MONTH(po.order_date) AS order_month,
                COUNT(po.id_order) AS orders_count,
                COUNT(DISTINCT po.id_supplier) AS suppliers_count,
                COALESCE(SUM(po.total_amount), 0.00) AS total_spend,
                COALESCE(ROUND(AVG(po.total_amount), 2), 0.00) AS avg_order_amount
            FROM purchase_orders po
            WHERE po.status <> 'Отменён'
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (dateFrom.HasValue)
        {
            sb.Append(" AND po.order_date >= @date_from");
            cmd.Parameters.AddWithValue("@date_from", dateFrom.Value.Date);
        }

        if (dateTo.HasValue)
        {
            sb.Append(" AND po.order_date <= @date_to");
            cmd.Parameters.AddWithValue("@date_to", dateTo.Value.Date);
        }

        sb.Append("""
            
            GROUP BY DATE_FORMAT(po.order_date, '%Y-%m'), YEAR(po.order_date), MONTH(po.order_date)
            ORDER BY order_year, order_month;
            """);

        cmd.CommandText = sb.ToString();

        var list = new List<MonthlySpendReportRow>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(new MonthlySpendReportRow
            {
                MonthKey = reader.GetString(0),
                OrderYear = reader.GetInt(1),
                OrderMonth = reader.GetInt(2),
                OrdersCount = reader.GetInt(3),
                SuppliersCount = reader.GetInt(4),
                TotalSpend = reader.GetDec(5),
                AvgOrderAmount = reader.GetDec(6)
            });
        }

        return list;
    }

    public List<CategoryStockValueRow> GetStockValueByCategory()
    {
        const string sql = """
            SELECT
                mc.id_category,
                mc.category_name,
                COUNT(m.id_material) AS materials_count,
                COALESCE(SUM(CASE WHEN m.current_stock <= m.min_stock THEN 1 ELSE 0 END), 0) AS deficit_count,
                COALESCE(ROUND(SUM(m.current_stock * m.unit_price), 2), 0.00) AS total_stock_value
            FROM material_categories mc
            LEFT JOIN materials m ON m.id_category = mc.id_category
            GROUP BY mc.id_category, mc.category_name
            ORDER BY total_stock_value DESC, mc.category_name;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        using var reader = cmd.ExecuteReader();

        var list = new List<CategoryStockValueRow>();
        while (reader.Read())
        {
            list.Add(new CategoryStockValueRow
            {
                IdCategory = reader.GetInt(0),
                CategoryName = reader.GetString(1),
                MaterialsCount = reader.GetInt(2),
                DeficitCount = reader.GetInt(3),
                TotalStockValue = reader.GetDec(4)
            });
        }

        return list;
    }

    public List<MaterialStockView> GetStockAndDeficitReport(int? idCategory = null, bool onlyDeficit = false)
    {
        var materialRepo = new MaterialRepository(_factory);
        return materialRepo.GetAllStock(idCategory: idCategory, onlyDeficit: onlyDeficit);
    }

    public List<SupplyRequestFullView> GetRequestExecutionReport(
        DateTime? dateFrom = null,
        DateTime? dateTo = null,
        int? idDepartment = null,
        string? status = null)
    {
        var requestRepo = new RequestRepository(_factory);
        return requestRepo.GetAllFull(
            idDepartment: idDepartment,
            status: status,
            dateFrom: dateFrom,
            dateTo: dateTo);
    }

    public List<TurnoverReportRow> GetMaterialTurnoverReport(
        DateTime? dateFrom = null,
        DateTime? dateTo = null,
        int? idCategory = null)
    {
        var sb = new StringBuilder("""
            SELECT
                m.id_material,
                m.sku,
                m.material_name,
                mc.category_name,
                m.unit,
                COALESCE(SUM(CASE WHEN sm.movement_type = 'Приход' THEN sm.quantity ELSE 0 END), 0.000) AS incoming_qty,
                COALESCE(ROUND(SUM(CASE WHEN sm.movement_type = 'Приход' THEN sm.quantity * sm.unit_price ELSE 0 END), 2), 0.00) AS incoming_amount,
                COALESCE(SUM(CASE WHEN sm.movement_type = 'Расход' THEN sm.quantity ELSE 0 END), 0.000) AS outgoing_qty,
                COALESCE(ROUND(SUM(CASE WHEN sm.movement_type = 'Расход' THEN sm.quantity * sm.unit_price ELSE 0 END), 2), 0.00) AS outgoing_amount,
                m.current_stock,
                ROUND(m.current_stock * m.unit_price, 2) AS current_stock_value
            FROM materials m
            INNER JOIN material_categories mc ON mc.id_category = m.id_category
            LEFT JOIN stock_movements sm ON sm.id_material = m.id_material
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (dateFrom.HasValue)
        {
            sb.Append(" AND sm.movement_date >= @date_from");
            cmd.Parameters.AddWithValue("@date_from", dateFrom.Value.Date);
        }

        if (dateTo.HasValue)
        {
            sb.Append(" AND sm.movement_date < @date_to_excl");
            cmd.Parameters.AddWithValue("@date_to_excl", dateTo.Value.Date.AddDays(1));
        }

        sb.Append(" WHERE 1=1");

        if (idCategory.HasValue && idCategory.Value > 0)
        {
            sb.Append(" AND m.id_category = @id_category");
            cmd.Parameters.AddWithValue("@id_category", idCategory.Value);
        }

        sb.Append("""
            
            GROUP BY m.id_material, m.sku, m.material_name, mc.category_name, m.unit, m.current_stock, m.unit_price
            ORDER BY mc.category_name, m.material_name;
            """);

        cmd.CommandText = sb.ToString();

        var list = new List<TurnoverReportRow>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(new TurnoverReportRow
            {
                IdMaterial = reader.GetInt(0),
                Sku = reader.GetString(1),
                MaterialName = reader.GetString(2),
                CategoryName = reader.GetString(3),
                Unit = reader.GetString(4),
                IncomingQty = reader.GetDec(5),
                IncomingAmount = reader.GetDec(6),
                OutgoingQty = reader.GetDec(7),
                OutgoingAmount = reader.GetDec(8),
                CurrentStock = reader.GetDec(9),
                CurrentStockValue = reader.GetDec(10)
            });
        }

        return list;
    }
}
