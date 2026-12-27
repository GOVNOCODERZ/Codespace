using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Информация о сохранённом файле изображения во внешнем каталоге хранилища.
/// </summary>
public sealed record StoredPhotoInfo(
    string RelativePath,
    string MimeType,
    long FileSize,
    int Width,
    int Height);

/// <summary>
/// Сервис работы с внешним файловым хранилищем фотографий ТМЦ (каталог MaterialPhotos рядом с exe).
/// </summary>
public sealed class PhotoStorageService
{
    private const long MaxSourceFileBytes = 25L * 1024L * 1024L;
    private const int MaxDimensionPx = 1600;
    private const int ExifOrientationId = 0x0112;
    private const long JpegQuality = 85L;

    public string RootDirectory { get; }

    public PhotoStorageService(string rootDirectory)
    {
        if (string.IsNullOrWhiteSpace(rootDirectory))
        {
            throw new ArgumentException("Укажите каталог хранилища фотографий.", nameof(rootDirectory));
        }

        RootDirectory = Path.GetFullPath(rootDirectory);
        Directory.CreateDirectory(RootDirectory);
    }

    public static PhotoStorageService CreateDefault() =>
        new(Path.Combine(AppContext.BaseDirectory, "MaterialPhotos"));

    public string ResolveFullPath(string relativePath)
    {
        if (string.IsNullOrWhiteSpace(relativePath))
        {
            throw new ArgumentException("Относительный путь к фотографии не может быть пустым.", nameof(relativePath));
        }

        var normalized = relativePath.Trim().Replace('/', Path.DirectorySeparatorChar).Replace('\\', Path.DirectorySeparatorChar);
        if (Path.IsPathRooted(normalized))
        {
            throw new ArgumentException("В хранилище допускаются только относительные пути.", nameof(relativePath));
        }

        var segments = normalized.Split(Path.DirectorySeparatorChar, StringSplitOptions.RemoveEmptyEntries);
        if (segments.Any(s => s == ".."))
        {
            throw new ArgumentException("Путь не должен содержать сегмент '..'.", nameof(relativePath));
        }

        var rootWithSep = RootDirectory.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar)
                          + Path.DirectorySeparatorChar;
        var fullPath = Path.GetFullPath(Path.Combine(RootDirectory, normalized));

        if (!fullPath.StartsWith(rootWithSep, StringComparison.OrdinalIgnoreCase))
        {
            throw new ArgumentException("Путь выходит за пределы каталога хранилища фотографий.", nameof(relativePath));
        }

        return fullPath;
    }

    public StoredPhotoInfo SaveProcessedImage(string sourceFile, int idMaterial)
    {
        if (string.IsNullOrWhiteSpace(sourceFile) || !File.Exists(sourceFile))
        {
            throw new FileNotFoundException("Файл изображения не найден.", sourceFile);
        }

        var sourceInfo = new FileInfo(sourceFile);
        if (sourceInfo.Length > MaxSourceFileBytes)
        {
            throw new InvalidOperationException("Файл слишком большой (макс. 25 МБ).");
        }

        var ext = sourceInfo.Extension.ToLowerInvariant();
        var saveAsPng = ext is ".png" or ".gif";

        Image loaded;
        try
        {
            using var fs = new FileStream(sourceFile, FileMode.Open, FileAccess.Read, FileShare.Read);
            loaded = Image.FromStream(fs, useEmbeddedColorManagement: false, validateImageData: true);
        }
        catch (Exception ex) when (ex is ArgumentException or OutOfMemoryException or System.Runtime.InteropServices.ExternalException)
        {
            throw new InvalidOperationException("Файл не является поддерживаемым изображением.", ex);
        }

        using (loaded)
        {
            ApplyExifOrientation(loaded);

            var (targetWidth, targetHeight) = CalculateTargetSize(loaded.Width, loaded.Height, MaxDimensionPx);
            var pixelFormat = saveAsPng ? PixelFormat.Format32bppArgb : PixelFormat.Format24bppRgb;

            using var output = new Bitmap(targetWidth, targetHeight, pixelFormat);
            using (var g = Graphics.FromImage(output))
            {
                g.CompositingQuality = CompositingQuality.HighQuality;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;

                if (!saveAsPng)
                {
                    g.Clear(Color.White);
                }

                g.DrawImage(loaded, new Rectangle(0, 0, targetWidth, targetHeight));
            }

            var folderName = $"{idMaterial:D4}";
            var outExt = saveAsPng ? ".png" : ".jpg";
            var mimeType = saveAsPng ? "image/png" : "image/jpeg";
            var fileName = $"{DateTime.Now:yyyyMMdd_HHmmss}_{Guid.NewGuid():N}"[..24] + outExt;
            var relativePath = $"{folderName}/{fileName}";
            var fullPath = ResolveFullPath(relativePath);

            var dir = Path.GetDirectoryName(fullPath);
            if (!string.IsNullOrWhiteSpace(dir))
            {
                Directory.CreateDirectory(dir);
            }

            if (saveAsPng)
            {
                output.Save(fullPath, ImageFormat.Png);
            }
            else
            {
                SaveJpeg(output, fullPath, JpegQuality);
            }

            var savedInfo = new FileInfo(fullPath);
            return new StoredPhotoInfo(relativePath, mimeType, savedInfo.Length, targetWidth, targetHeight);
        }
    }

    public Bitmap? LoadImageSafe(string relativePath)
    {
        try
        {
            var fullPath = ResolveFullPath(relativePath);
            if (!File.Exists(fullPath))
            {
                return null;
            }

            using var fs = new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            using var img = Image.FromStream(fs, useEmbeddedColorManagement: false, validateImageData: true);
            return new Bitmap(img);
        }
        catch
        {
            return null;
        }
    }

    public void DeleteFileSafe(string relativePath)
    {
        try
        {
            var fullPath = ResolveFullPath(relativePath);
            if (File.Exists(fullPath))
            {
                File.Delete(fullPath);
            }

            var dir = Path.GetDirectoryName(fullPath);
            if (!string.IsNullOrWhiteSpace(dir) &&
                !string.Equals(Path.GetFullPath(dir), RootDirectory, StringComparison.OrdinalIgnoreCase) &&
                Directory.Exists(dir) &&
                !Directory.EnumerateFileSystemEntries(dir).Any())
            {
                Directory.Delete(dir, recursive: false);
            }
        }
        catch
        {
            // Ошибки очистки файлов не должны ломать основную операцию в БД.
        }
    }

    private static (int Width, int Height) CalculateTargetSize(int width, int height, int maxSide)
    {
        if (width <= 0 || height <= 0)
        {
            return (1, 1);
        }

        var longest = Math.Max(width, height);
        if (longest <= maxSide)
        {
            return (width, height);
        }

        var scale = (double)maxSide / longest;
        var newWidth = Math.Max(1, (int)Math.Round(width * scale));
        var newHeight = Math.Max(1, (int)Math.Round(height * scale));
        return (newWidth, newHeight);
    }

    private static void ApplyExifOrientation(Image image)
    {
        if (!image.PropertyIdList.Contains(ExifOrientationId))
        {
            return;
        }

        var prop = image.GetPropertyItem(ExifOrientationId);
        if (prop?.Value is null || prop.Value.Length < 2)
        {
            return;
        }

        var orientation = BitConverter.ToUInt16(prop.Value, 0);
        var flip = orientation switch
        {
            2 => RotateFlipType.RotateNoneFlipX,
            3 => RotateFlipType.Rotate180FlipNone,
            4 => RotateFlipType.Rotate180FlipX,
            5 => RotateFlipType.Rotate90FlipX,
            6 => RotateFlipType.Rotate90FlipNone,
            7 => RotateFlipType.Rotate270FlipX,
            8 => RotateFlipType.Rotate270FlipNone,
            _ => RotateFlipType.RotateNoneFlipNone
        };

        if (flip != RotateFlipType.RotateNoneFlipNone)
        {
            image.RotateFlip(flip);
        }
    }

    private static void SaveJpeg(Bitmap bitmap, string path, long quality)
    {
        var codec = ImageCodecInfo.GetImageEncoders()
            .FirstOrDefault(c => c.FormatID == ImageFormat.Jpeg.Guid);

        if (codec is null)
        {
            bitmap.Save(path, ImageFormat.Jpeg);
            return;
        }

        using var encoderParams = new EncoderParameters(1);
        encoderParams.Param[0] = new EncoderParameter(Encoder.Quality, quality);
        bitmap.Save(path, codec, encoderParams);
    }
}
