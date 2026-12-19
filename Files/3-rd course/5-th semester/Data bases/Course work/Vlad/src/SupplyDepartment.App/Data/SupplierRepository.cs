using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий поставщиков.
/// </summary>
public sealed class SupplierRepository
{
    private readonly DbConnectionFactory _factory;

    public SupplierRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<Supplier> GetAll(string? search = null, decimal? minRating = null)
    {
        var sb = new StringBuilder("""
            SELECT id_supplier, supplier_name, inn, address, phone, email, contact_person, rating
            FROM suppliers
            WHERE 1=1
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (!string.IsNullOrWhiteSpace(search))
        {
            sb.Append("""
                 AND (supplier_name LIKE @search
                      OR inn LIKE @search
                      OR COALESCE(contact_person, '') LIKE @search
                      OR COALESCE(address, '') LIKE @search)
                """);
            cmd.Parameters.AddWithValue("@search", $"%{search.Trim()}%");
        }

        if (minRating.HasValue)
        {
            sb.Append(" AND rating >= @min_rating");
            cmd.Parameters.AddWithValue("@min_rating", minRating.Value);
        }

        sb.Append(" ORDER BY supplier_name;");
        cmd.CommandText = sb.ToString();

        var list = new List<Supplier>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(ReadSupplier(reader));
        }

        return list;
    }

    public Supplier? GetById(int idSupplier)
    {
        const string sql = """
            SELECT id_supplier, supplier_name, inn, address, phone, email, contact_person, rating
            FROM suppliers
            WHERE id_supplier = @id_supplier;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_supplier", idSupplier);

        using var reader = cmd.ExecuteReader();
        return reader.Read() ? ReadSupplier(reader) : null;
    }

    public int Create(Supplier supplier)
    {
        const string sql = """
            INSERT INTO suppliers (supplier_name, inn, address, phone, email, contact_person, rating)
            VALUES (@supplier_name, @inn, @address, @phone, @email, @contact_person, @rating);
            SELECT LAST_INSERT_ID();
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        AddSupplierParameters(cmd, supplier);
        return Convert.ToInt32(cmd.ExecuteScalar());
    }

    public void Update(Supplier supplier)
    {
        const string sql = """
            UPDATE suppliers
               SET supplier_name = @supplier_name,
                   inn = @inn,
                   address = @address,
                   phone = @phone,
                   email = @email,
                   contact_person = @contact_person,
                   rating = @rating
             WHERE id_supplier = @id_supplier;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_supplier", supplier.IdSupplier);
        AddSupplierParameters(cmd, supplier);
        cmd.ExecuteNonQuery();
    }

    public void Delete(int idSupplier)
    {
        const string sql = "DELETE FROM suppliers WHERE id_supplier = @id_supplier;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_supplier", idSupplier);
        cmd.ExecuteNonQuery();
    }

    private static Supplier ReadSupplier(MySqlDataReader r) => new()
    {
        IdSupplier = r.GetInt(0),
        SupplierName = r.GetString(1),
        Inn = r.GetString(2),
        Address = r.GetNullableString(3),
        Phone = r.GetNullableString(4),
        Email = r.GetNullableString(5),
        ContactPerson = r.GetNullableString(6),
        Rating = r.GetDec(7)
    };

    private static void AddSupplierParameters(MySqlCommand cmd, Supplier supplier)
    {
        cmd.Parameters.AddWithValue("@supplier_name", supplier.SupplierName.Trim());
        cmd.Parameters.AddWithValue("@inn", supplier.Inn.Trim());
        cmd.Parameters.AddWithValue("@address", string.IsNullOrWhiteSpace(supplier.Address) ? DBNull.Value : supplier.Address.Trim());
        cmd.Parameters.AddWithValue("@phone", string.IsNullOrWhiteSpace(supplier.Phone) ? DBNull.Value : supplier.Phone.Trim());
        cmd.Parameters.AddWithValue("@email", string.IsNullOrWhiteSpace(supplier.Email) ? DBNull.Value : supplier.Email.Trim());
        cmd.Parameters.AddWithValue("@contact_person", string.IsNullOrWhiteSpace(supplier.ContactPerson) ? DBNull.Value : supplier.ContactPerson.Trim());
        cmd.Parameters.AddWithValue("@rating", supplier.Rating);
    }
}
