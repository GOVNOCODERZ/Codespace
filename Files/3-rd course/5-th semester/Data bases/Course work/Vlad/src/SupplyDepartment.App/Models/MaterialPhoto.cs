namespace SupplyDepartment.App.Models;

/// <summary>
/// Запись галереи фотографий материала (таблица material_photos).
/// Сами изображения хранятся во внешнем каталоге MaterialPhotos рядом с исполняемым файлом.
/// </summary>
public sealed class MaterialPhoto
{
    public int IdPhoto { get; set; }
    public int IdMaterial { get; set; }
    public string FilePath { get; set; } = string.Empty;
    public string? OriginalName { get; set; }
    public string MimeType { get; set; } = string.Empty;
    public long FileSize { get; set; }
    public int? WidthPx { get; set; }
    public int? HeightPx { get; set; }
    public string? Caption { get; set; }
    public int SortOrder { get; set; }
    public bool IsPrimary { get; set; }
    public DateTime UploadedAt { get; set; }
    public int? IdUser { get; set; }
    public string? UploadedByName { get; set; }
}
