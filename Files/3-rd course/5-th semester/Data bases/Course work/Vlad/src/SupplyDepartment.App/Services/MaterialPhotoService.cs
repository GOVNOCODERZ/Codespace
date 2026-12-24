using System.Text.RegularExpressions;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Результат массового импорта фотографий ТМЦ из папки.
/// </summary>
public sealed record PhotoImportResult(int Added, List<string> Skipped);

/// <summary>
/// Сервис управления галереей фотографий материалов (БД + внешнее хранилище файлов).
/// </summary>
public sealed class MaterialPhotoService
{
    private static readonly HashSet<string> SupportedExtensions = new(StringComparer.OrdinalIgnoreCase)
    {
        ".jpg", ".jpeg", ".png", ".bmp", ".gif"
    };

    private static readonly Regex TrailingIndexRegex = new(@"(?:_\d+|\s+\(\d+\))$", RegexOptions.Compiled);

    private readonly MaterialPhotoRepository _repo;
    private readonly PhotoStorageService _storage;

    public PhotoStorageService Storage => _storage;

    public MaterialPhotoService(DbConnectionFactory factory, PhotoStorageService storage)
    {
        _repo = new MaterialPhotoRepository(factory);
        _storage = storage;
    }

    public List<MaterialPhoto> GetByMaterial(int idMaterial) =>
        _repo.GetByMaterial(idMaterial);

    public MaterialPhoto AddPhotoFromFile(int idMaterial, string sourceFile, int? idUser, string? caption = null)
    {
        var stored = _storage.SaveProcessedImage(sourceFile, idMaterial);

        var photo = new MaterialPhoto
        {
            IdMaterial = idMaterial,
            FilePath = stored.RelativePath,
            OriginalName = Path.GetFileName(sourceFile),
            MimeType = stored.MimeType,
            FileSize = stored.FileSize,
            WidthPx = stored.Width,
            HeightPx = stored.Height,
            Caption = caption,
            IdUser = idUser
        };

        try
        {
            _repo.Add(photo);
            return photo;
        }
        catch
        {
            _storage.DeleteFileSafe(stored.RelativePath);
            throw;
        }
    }

    public void DeletePhoto(int idPhoto)
    {
        var deletedPath = _repo.Delete(idPhoto);
        if (!string.IsNullOrWhiteSpace(deletedPath))
        {
            _storage.DeleteFileSafe(deletedPath);
        }
    }

    public void SetPrimary(int idPhoto) =>
        _repo.SetPrimary(idPhoto);

    public void DeleteAllFilesForMaterial(IEnumerable<string> paths)
    {
        foreach (var path in paths)
        {
            if (!string.IsNullOrWhiteSpace(path))
            {
                _storage.DeleteFileSafe(path);
            }
        }
    }

    public PhotoImportResult ImportFromFolder(string folder, IReadOnlyList<MaterialStockView> materials, int? idUser)
    {
        if (string.IsNullOrWhiteSpace(folder) || !Directory.Exists(folder))
        {
            throw new DirectoryNotFoundException($"Папка с фотографиями не найдена: {folder}");
        }

        var bySku = new Dictionary<string, MaterialStockView>(StringComparer.OrdinalIgnoreCase);
        foreach (var m in materials)
        {
            var key = m.Sku.Trim();
            if (!string.IsNullOrEmpty(key) && !bySku.ContainsKey(key))
            {
                bySku[key] = m;
            }
        }

        var files = Directory.EnumerateFiles(folder, "*.*", SearchOption.TopDirectoryOnly)
            .Where(f => SupportedExtensions.Contains(Path.GetExtension(f)))
            .OrderBy(f => Path.GetFileName(f), StringComparer.OrdinalIgnoreCase)
            .ToList();

        var added = 0;
        var skipped = new List<string>();

        foreach (var file in files)
        {
            var fileName = Path.GetFileName(file);
            var baseName = Path.GetFileNameWithoutExtension(file);
            var skuKey = TrailingIndexRegex.Replace(baseName, string.Empty).Trim();

            if (!bySku.TryGetValue(skuKey, out var material))
            {
                skipped.Add($"{fileName} — артикул не найден");
                continue;
            }

            if (_repo.ExistsByOriginalName(material.IdMaterial, fileName))
            {
                skipped.Add($"{fileName} — уже загружено");
                continue;
            }

            try
            {
                AddPhotoFromFile(material.IdMaterial, file, idUser);
                added++;
            }
            catch (Exception ex)
            {
                skipped.Add($"{fileName} — {ex.Message}");
            }
        }

        return new PhotoImportResult(added, skipped);
    }
}
