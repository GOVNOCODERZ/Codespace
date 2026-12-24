using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий номенклатуры ТМЦ, категорий и складских остатков.
/// </summary>
public sealed class MaterialRepository
{
    private readonly DbConnectionFactory _factory;

    public MaterialRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<MaterialStockView> GetAllStock(
        string? search = null,
        int? idCategory = null,
        string? unit = null,
        bool onlyDeficit = false,
        decimal? minPrice = null,
        decimal? maxPrice = null)
    {
        var sb = new StringBuilder("""
            SELECT id_material, sku, material_name, id_category, category_name,
                   unit, min_stock, current_stock, unit_price, stock_value,
                   is_deficit, deficit_qty, description, photos_count, primary_photo_path
            FROM v_materials_stock
            WHERE 1=1
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (!string.IsNullOrWhiteSpace(search))
        {
            sb.Append(" AND (sku LIKE @search OR material_name LIKE @search OR COALESCE(description, '') LIKE @search)");
            cmd.Parameters.AddWithValue("@search", $"%{search.Trim()}%");
        }

        if (idCategory.HasValue && idCategory.Value > 0)
        {
            sb.Append(" AND id_category = @id_category");
            cmd.Parameters.AddWithValue("@id_category", idCategory.Value);
        }

        if (!string.IsNullOrWhiteSpace(unit))
        {
            sb.Append(" AND unit = @unit");
            cmd.Parameters.AddWithValue("@unit", unit.Trim());
        }

        if (onlyDeficit)
        {
            sb.Append(" AND is_deficit = 1");
        }

        if (minPrice.HasValue)
        {
            sb.Append(" AND unit_price >= @min_price");
            cmd.Parameters.AddWithValue("@min_price", minPrice.Value);
        }

        if (maxPrice.HasValue)
        {
            sb.Append(" AND unit_price <= @max_price");
            cmd.Parameters.AddWithValue("@max_price", maxPrice.Value);
        }

        sb.Append(" ORDER BY material_name;");
        cmd.CommandText = sb.ToString();

        var list = new List<MaterialStockView>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(ReadMaterialStock(reader));
        }

        return list;
    }

    public List<MaterialStockView> GetDeficitMaterials() =>
        GetAllStock(onlyDeficit: true);

    public Material? GetById(int idMaterial)
    {
        const string sql = """
            SELECT id_material, sku, material_name, id_category, unit,
                   min_stock, current_stock, unit_price, description
            FROM materials
            WHERE id_material = @id_material;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_material", idMaterial);

        using var reader = cmd.ExecuteReader();
        if (!reader.Read())
        {
            return null;
        }

        return new Material
        {
            IdMaterial = reader.GetInt(0),
            Sku = reader.GetString(1),
            MaterialName = reader.GetString(2),
            IdCategory = reader.GetInt(3),
            Unit = reader.GetString(4),
            MinStock = reader.GetDec(5),
            CurrentStock = reader.GetDec(6),
            UnitPrice = reader.GetDec(7),
            Description = reader.GetNullableString(8)
        };
    }

    public MaterialStockView? GetStockById(int idMaterial)
    {
        const string sql = """
            SELECT id_material, sku, material_name, id_category, category_name,
                   unit, min_stock, current_stock, unit_price, stock_value,
                   is_deficit, deficit_qty, description, photos_count, primary_photo_path
            FROM v_materials_stock
            WHERE id_material = @id_material;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_material", idMaterial);

        using var reader = cmd.ExecuteReader();
        return reader.Read() ? ReadMaterialStock(reader) : null;
    }

    public List<string> GetDistinctUnits()
    {
        const string sql = "SELECT DISTINCT unit FROM materials ORDER BY unit;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        using var reader = cmd.ExecuteReader();
        var units = new List<string>();
        while (reader.Read())
        {
            units.Add(reader.GetString(0));
        }

        return units;
    }

    public int CreateMaterial(Material material)
    {
        const string sql = """
            INSERT INTO materials (sku, material_name, id_category, unit, min_stock, current_stock, unit_price, description)
            VALUES (@sku, @material_name, @id_category, @unit, @min_stock, @current_stock, @unit_price, @description);
            SELECT LAST_INSERT_ID();
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        AddMaterialParameters(cmd, material);
        return Convert.ToInt32(cmd.ExecuteScalar());
    }

    public void UpdateMaterial(Material material)
    {
        const string sql = """
            UPDATE materials
               SET sku = @sku,
                   material_name = @material_name,
                   id_category = @id_category,
                   unit = @unit,
                   min_stock = @min_stock,
                   current_stock = @current_stock,
                   unit_price = @unit_price,
                   description = @description
             WHERE id_material = @id_material;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_material", material.IdMaterial);
        AddMaterialParameters(cmd, material);
        cmd.ExecuteNonQuery();
    }

    public void DeleteMaterial(int idMaterial)
    {
        const string sql = "DELETE FROM materials WHERE id_material = @id_material;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_material", idMaterial);
        cmd.ExecuteNonQuery();
    }

    public List<MaterialCategory> GetCategories()
    {
        const string sql = "SELECT id_category, category_name, description FROM material_categories ORDER BY category_name;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        using var reader = cmd.ExecuteReader();

        var list = new List<MaterialCategory>();
        while (reader.Read())
        {
            list.Add(new MaterialCategory
            {
                IdCategory = reader.GetInt(0),
                CategoryName = reader.GetString(1),
                Description = reader.GetNullableString(2)
            });
        }

        return list;
    }

    public int CreateCategory(MaterialCategory category)
    {
        const string sql = """
            INSERT INTO material_categories (category_name, description)
            VALUES (@category_name, @description);
            SELECT LAST_INSERT_ID();
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@category_name", category.CategoryName.Trim());
        cmd.Parameters.AddWithValue("@description", string.IsNullOrWhiteSpace(category.Description) ? DBNull.Value : category.Description.Trim());
        return Convert.ToInt32(cmd.ExecuteScalar());
    }

    public void UpdateCategory(MaterialCategory category)
    {
        const string sql = """
            UPDATE material_categories
               SET category_name = @category_name,
                   description = @description
             WHERE id_category = @id_category;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_category", category.IdCategory);
        cmd.Parameters.AddWithValue("@category_name", category.CategoryName.Trim());
        cmd.Parameters.AddWithValue("@description", string.IsNullOrWhiteSpace(category.Description) ? DBNull.Value : category.Description.Trim());
        cmd.ExecuteNonQuery();
    }

    public void DeleteCategory(int idCategory)
    {
        const string sql = "DELETE FROM material_categories WHERE id_category = @id_category;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_category", idCategory);
        cmd.ExecuteNonQuery();
    }

    private static MaterialStockView ReadMaterialStock(MySqlDataReader r) => new()
    {
        IdMaterial = r.GetInt(0),
        Sku = r.GetString(1),
        MaterialName = r.GetString(2),
        IdCategory = r.GetInt(3),
        CategoryName = r.GetString(4),
        Unit = r.GetString(5),
        MinStock = r.GetDec(6),
        CurrentStock = r.GetDec(7),
        UnitPrice = r.GetDec(8),
        StockValue = r.GetDec(9),
        IsDeficit = r.GetInt(10) == 1,
        DeficitQty = r.GetDec(11),
        Description = r.GetNullableString(12),
        PhotosCount = r.IsDBNull(13) ? 0 : Convert.ToInt32(r.GetValue(13)),
        PrimaryPhotoPath = r.GetNullableString(14)
    };

    private static void AddMaterialParameters(MySqlCommand cmd, Material material)
    {
        cmd.Parameters.AddWithValue("@sku", material.Sku.Trim());
        cmd.Parameters.AddWithValue("@material_name", material.MaterialName.Trim());
        cmd.Parameters.AddWithValue("@id_category", material.IdCategory);
        cmd.Parameters.AddWithValue("@unit", material.Unit.Trim());
        cmd.Parameters.AddWithValue("@min_stock", material.MinStock);
        cmd.Parameters.AddWithValue("@current_stock", material.CurrentStock);
        cmd.Parameters.AddWithValue("@unit_price", material.UnitPrice);
        cmd.Parameters.AddWithValue("@description", string.IsNullOrWhiteSpace(material.Description) ? DBNull.Value : material.Description.Trim());
    }
}
