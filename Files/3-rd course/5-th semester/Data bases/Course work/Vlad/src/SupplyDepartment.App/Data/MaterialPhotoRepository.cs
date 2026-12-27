using System.Data;
using MySqlConnector;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Data;

/// <summary>
/// Репозиторий метаданных галереи фотографий ТМЦ (таблица material_photos).
/// </summary>
public sealed class MaterialPhotoRepository
{
    private readonly DbConnectionFactory _factory;

    public MaterialPhotoRepository(DbConnectionFactory factory)
    {
        _factory = factory;
    }

    public List<MaterialPhoto> GetByMaterial(int idMaterial)
    {
        const string sql = """
            SELECT mp.id_photo, mp.id_material, mp.file_path, mp.original_name,
                   mp.mime_type, mp.file_size, mp.width_px, mp.height_px,
                   mp.caption, mp.sort_order, mp.is_primary, mp.uploaded_at,
                   mp.id_user, u.full_name
            FROM material_photos mp
            LEFT JOIN users u ON u.id_user = mp.id_user
            WHERE mp.id_material = @id_material
            ORDER BY mp.is_primary DESC, mp.sort_order ASC, mp.id_photo ASC;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_material", idMaterial);

        var list = new List<MaterialPhoto>();
        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            list.Add(ReadPhoto(reader));
        }

        return list;
    }

    public MaterialPhoto? GetById(int idPhoto)
    {
        const string sql = """
            SELECT mp.id_photo, mp.id_material, mp.file_path, mp.original_name,
                   mp.mime_type, mp.file_size, mp.width_px, mp.height_px,
                   mp.caption, mp.sort_order, mp.is_primary, mp.uploaded_at,
                   mp.id_user, u.full_name
            FROM material_photos mp
            LEFT JOIN users u ON u.id_user = mp.id_user
            WHERE mp.id_photo = @id_photo;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_photo", idPhoto);

        using var reader = cmd.ExecuteReader();
        return reader.Read() ? ReadPhoto(reader) : null;
    }

    public int Add(MaterialPhoto photo)
    {
        using var conn = _factory.OpenConnection();
        using var tx = conn.BeginTransaction();
        try
        {
            int count;
            int maxSort;
            using (var metaCmd = new MySqlCommand(
                       "SELECT COUNT(*), COALESCE(MAX(sort_order), 0) FROM material_photos WHERE id_material = @id_material FOR UPDATE;",
                       conn, tx))
            {
                metaCmd.Parameters.AddWithValue("@id_material", photo.IdMaterial);
                using var reader = metaCmd.ExecuteReader();
                reader.Read();
                count = Convert.ToInt32(reader.GetValue(0));
                maxSort = Convert.ToInt32(reader.GetValue(1));
            }

            photo.IsPrimary = count == 0;
            photo.SortOrder = maxSort + 1;

            const string insertSql = """
                INSERT INTO material_photos (
                    id_material, file_path, original_name, mime_type, file_size,
                    width_px, height_px, caption, sort_order, is_primary, id_user
                ) VALUES (
                    @id_material, @file_path, @original_name, @mime_type, @file_size,
                    @width_px, @height_px, @caption, @sort_order, @is_primary, @id_user
                );
                SELECT LAST_INSERT_ID();
                """;

            using var cmd = new MySqlCommand(insertSql, conn, tx);
            cmd.Parameters.AddWithValue("@id_material", photo.IdMaterial);
            cmd.Parameters.AddWithValue("@file_path", photo.FilePath);
            cmd.Parameters.AddWithValue("@original_name", string.IsNullOrWhiteSpace(photo.OriginalName) ? DBNull.Value : photo.OriginalName.Trim());
            cmd.Parameters.AddWithValue("@mime_type", photo.MimeType);
            cmd.Parameters.AddWithValue("@file_size", photo.FileSize);
            cmd.Parameters.AddWithValue("@width_px", (object?)photo.WidthPx ?? DBNull.Value);
            cmd.Parameters.AddWithValue("@height_px", (object?)photo.HeightPx ?? DBNull.Value);
            cmd.Parameters.AddWithValue("@caption", string.IsNullOrWhiteSpace(photo.Caption) ? DBNull.Value : photo.Caption.Trim());
            cmd.Parameters.AddWithValue("@sort_order", photo.SortOrder);
            cmd.Parameters.AddWithValue("@is_primary", photo.IsPrimary ? 1 : 0);
            cmd.Parameters.AddWithValue("@id_user", (object?)photo.IdUser ?? DBNull.Value);

            var id = Convert.ToInt32(cmd.ExecuteScalar());
            tx.Commit();
            photo.IdPhoto = id;
            return id;
        }
        catch
        {
            tx.Rollback();
            throw;
        }
    }

    public string? Delete(int idPhoto)
    {
        using var conn = _factory.OpenConnection();
        using var tx = conn.BeginTransaction();
        try
        {
            int idMaterial;
            string filePath;
            bool wasPrimary;

            using (var selCmd = new MySqlCommand(
                       "SELECT id_material, file_path, is_primary FROM material_photos WHERE id_photo = @id_photo FOR UPDATE;",
                       conn, tx))
            {
                selCmd.Parameters.AddWithValue("@id_photo", idPhoto);
                using var reader = selCmd.ExecuteReader();
                if (!reader.Read())
                {
                    tx.Rollback();
                    return null;
                }

                idMaterial = reader.GetInt(0);
                filePath = reader.GetString(1);
                wasPrimary = reader.GetInt(2) == 1;
            }

            using (var delCmd = new MySqlCommand("DELETE FROM material_photos WHERE id_photo = @id_photo;", conn, tx))
            {
                delCmd.Parameters.AddWithValue("@id_photo", idPhoto);
                delCmd.ExecuteNonQuery();
            }

            if (wasPrimary)
            {
                using var promoteCmd = new MySqlCommand("""
                    UPDATE material_photos
                       SET is_primary = 1
                     WHERE id_material = @id_material
                     ORDER BY sort_order ASC, id_photo ASC
                     LIMIT 1;
                    """, conn, tx);
                promoteCmd.Parameters.AddWithValue("@id_material", idMaterial);
                promoteCmd.ExecuteNonQuery();
            }

            tx.Commit();
            return filePath;
        }
        catch
        {
            tx.Rollback();
            throw;
        }
    }

    public void SetPrimary(int idPhoto)
    {
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand("sp_set_primary_material_photo", conn)
        {
            CommandType = CommandType.StoredProcedure
        };
        cmd.Parameters.AddWithValue("p_id_photo", idPhoto);
        cmd.ExecuteNonQuery();
    }

    public void UpdateCaption(int idPhoto, string? caption)
    {
        const string sql = "UPDATE material_photos SET caption = @caption WHERE id_photo = @id_photo;";
        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_photo", idPhoto);
        cmd.Parameters.AddWithValue("@caption", string.IsNullOrWhiteSpace(caption) ? DBNull.Value : caption.Trim());
        cmd.ExecuteNonQuery();
    }

    public bool ExistsByOriginalName(int idMaterial, string originalName)
    {
        const string sql = """
            SELECT COUNT(*)
            FROM material_photos
            WHERE id_material = @id_material
              AND original_name = @original_name;
            """;

        using var conn = _factory.OpenConnection();
        using var cmd = new MySqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id_material", idMaterial);
        cmd.Parameters.AddWithValue("@original_name", originalName.Trim());
        return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
    }

    private static MaterialPhoto ReadPhoto(MySqlDataReader r) => new()
    {
        IdPhoto = r.GetInt(0),
        IdMaterial = r.GetInt(1),
        FilePath = r.GetString(2),
        OriginalName = r.GetNullableString(3),
        MimeType = r.GetString(4),
        FileSize = Convert.ToInt64(r.GetValue(5)),
        WidthPx = r.GetNullableInt32(6),
        HeightPx = r.GetNullableInt32(7),
        Caption = r.GetNullableString(8),
        SortOrder = r.GetInt(9),
        IsPrimary = r.GetInt(10) == 1,
        UploadedAt = r.GetDateTime(11),
        IdUser = r.GetNullableInt32(12),
        UploadedByName = r.GetNullableString(13)
    };
}
