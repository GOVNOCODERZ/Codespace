using System.Text;
using MySqlConnector;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий подразделений предприятия.
/// </summary>
public sealed class DepartmentRepository
{
    private readonly DbConnectionFactory _factory;

    public DepartmentRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<Department> GetAll(string? search = null, decimal? minBudget = null)
    {
        var sb = new StringBuilder("""
            SELECT id_department, dept_name, head_name, phone, monthly_budget
            FROM departments
            WHERE 1=1
            """);

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand { Connection = conn };

        if (!string.IsNullOrWhiteSpace(search))
        {
            sb.Append(" AND (dept_name LIKE @search OR head_name LIKE @search OR COALESCE(phone, '') LIKE @search)");
            cmd.Parameters.AddWithValue("@search", $"%{search.Trim()}%");
        }

        if (minBudget.HasValue)
        {
            sb.Append(" AND monthly_budget >= @min_budget");
            cmd.Parameters.AddWithValue("@min_budget", minBudget.Value);
        }

        sb.Append(" ORDER BY dept_name;");
        cmd.CommandText = sb.ToString();

        var list = new List<Department>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(ReadDepartment(reader));
        }

        return list;
    }

    public Department? GetById(int idDepartment)
    {
        const string sql = """
            SELECT id_department, dept_name, head_name, phone, monthly_budget
            FROM departments
            WHERE id_department = @id_department;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_department", idDepartment);

        using var reader = cmd.ExecuteReader();
        return reader.Read() ? ReadDepartment(reader) : null;
    }

    public int Create(Department department)
    {
        const string sql = """
            INSERT INTO departments (dept_name, head_name, phone, monthly_budget)
            VALUES (@dept_name, @head_name, @phone, @monthly_budget);
            SELECT LAST_INSERT_ID();
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        AddDepartmentParameters(cmd, department);
        return Convert.ToInt32(cmd.ExecuteScalar());
    }

    public void Update(Department department)
    {
        const string sql = """
            UPDATE departments
               SET dept_name = @dept_name,
                   head_name = @head_name,
                   phone = @phone,
                   monthly_budget = @monthly_budget
             WHERE id_department = @id_department;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_department", department.IdDepartment);
        AddDepartmentParameters(cmd, department);
        cmd.ExecuteNonQuery();
    }

    public void Delete(int idDepartment)
    {
        const string sql = "DELETE FROM departments WHERE id_department = @id_department;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_department", idDepartment);
        cmd.ExecuteNonQuery();
    }

    private static Department ReadDepartment(MySqlDataReader r) => new()
    {
        IdDepartment = r.GetInt(0),
        DeptName = r.GetString(1),
        HeadName = r.GetString(2),
        Phone = r.GetNullableString(3),
        MonthlyBudget = r.GetDec(4)
    };

    private static void AddDepartmentParameters(MySqlCommand cmd, Department department)
    {
        cmd.Parameters.AddWithValue("@dept_name", department.DeptName.Trim());
        cmd.Parameters.AddWithValue("@head_name", department.HeadName.Trim());
        cmd.Parameters.AddWithValue("@phone", string.IsNullOrWhiteSpace(department.Phone) ? DBNull.Value : department.Phone.Trim());
        cmd.Parameters.AddWithValue("@monthly_budget", department.MonthlyBudget);
    }
}
