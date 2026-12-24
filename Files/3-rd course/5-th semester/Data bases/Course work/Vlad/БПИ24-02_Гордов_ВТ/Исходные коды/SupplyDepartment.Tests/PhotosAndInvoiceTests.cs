using System.Drawing;
using System.Drawing.Imaging;
using MySqlConnector;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using Xunit;

namespace SupplyDepartment.Tests;

[Collection("Database")]
public sealed class PhotosAndInvoiceTests
{
    private readonly DbConnectionFactory _factory;

    public PhotosAndInvoiceTests(DatabaseTestFixture fixture)
    {
        _factory = fixture.Factory;
    }

    [Theory]
    [InlineData(0, "Ноль рублей 00 копеек")]
    [InlineData(1, "Один рубль 00 копеек")]
    [InlineData(2.50, "Два рубля 50 копеек")]
    [InlineData(11, "Одиннадцать рублей 00 копеек")]
    [InlineData(21, "Двадцать один рубль 00 копеек")]
    [InlineData(112, "Сто двенадцать рублей 00 копеек")]
    [InlineData(1001.01, "Одна тысяча один рубль 01 копейка")]
    [InlineData(12345.67, "Двенадцать тысяч триста сорок пять рублей 67 копеек")]
    [InlineData(2000000, "Два миллиона рублей 00 копеек")]
    [InlineData(8598.75, "Восемь тысяч пятьсот девяносто восемь рублей 75 копеек")]
    public void RussianMoneyWords_FormatsExpectedStrings(decimal amount, string expected)
    {
        Assert.Equal(expected, RussianMoneyWords.ToWords(amount));
    }

    [Fact]
    public void InvoiceBuilder_SeedIncomeAndOutcome_BuildsValidHtml()
    {
        var builder = new InvoiceBuilderService(_factory);

        var income = builder.Build("ПН-2026-0001", "Приход");
        Assert.True(income.IsIncome);
        Assert.Single(income.Lines);
        Assert.Equal("ЗК-2026-0001", income.OrderNumber);
        Assert.Equal("2465112340", income.SupplierInn);
        Assert.Equal(8598.75m, income.TotalAmount);

        var incomeHtml = InvoiceExportService.GenerateHtml(income);
        Assert.Contains("ПРИХОДНАЯ НАКЛАДНАЯ", incomeHtml);
        Assert.Contains("ПН-2026-0001", incomeHtml);
        Assert.Contains("2465112340", incomeHtml);
        Assert.Contains("Восемь тысяч пятьсот девяносто восемь рублей 75 копеек", incomeHtml);

        var outcome = builder.Build("РН-2026-0001", "Расход");
        Assert.False(outcome.IsIncome);
        Assert.Equal("Механический цех № 1", outcome.DeptName);
        Assert.Equal("Волков Игорь Николаевич", outcome.DeptHeadName);
        Assert.Equal("ЗВ-2026-0001", outcome.RequestNumber);
        Assert.Equal(8160.00m, outcome.TotalAmount);

        Assert.Throws<InvalidOperationException>(() => builder.Build("NO-SUCH-DOC-9999", "Приход"));
    }

    [Fact]
    public void InvoiceBuilder_MultiLineInvoice_AggregatesAllLines()
    {
        var matRepo = new MaterialRepository(_factory);
        var movRepo = new MovementRepository(_factory);
        var suffix = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        var docNumber = $"TEST-INV-{suffix}";

        int? catId = null;
        int? matId = null;
        int? mov1 = null;
        int? mov2 = null;

        try
        {
            catId = matRepo.CreateCategory(new MaterialCategory
            {
                CategoryName = $"TEST_INV_CAT_{suffix}",
                Description = "Тест многострочной накладной"
            });
            matId = matRepo.CreateMaterial(new Material
            {
                Sku = $"TINV-{suffix}",
                MaterialName = $"Тестовый материал накладной {suffix}",
                IdCategory = catId.Value,
                Unit = "шт",
                MinStock = 1m,
                CurrentStock = 0m,
                UnitPrice = 100m
            });

            mov1 = movRepo.Create(new StockMovement
            {
                DocNumber = docNumber,
                MovementType = "Приход",
                MovementDate = DateTime.Now,
                IdMaterial = matId.Value,
                Quantity = 10m,
                UnitPrice = 100m,
                IdUser = 3,
                Notes = "Строка 1"
            });

            mov2 = movRepo.Create(new StockMovement
            {
                DocNumber = docNumber,
                MovementType = "Приход",
                MovementDate = DateTime.Now,
                IdMaterial = matId.Value,
                Quantity = 5m,
                UnitPrice = 200m,
                IdUser = 3,
                Notes = "Строка 2"
            });

            var doc = new InvoiceBuilderService(_factory).Build(docNumber, "Приход");
            Assert.Equal(2, doc.Lines.Count);
            Assert.Equal(2000m, doc.TotalAmount);
        }
        finally
        {
            if (mov1.HasValue) movRepo.Delete(mov1.Value);
            if (mov2.HasValue) movRepo.Delete(mov2.Value);
            if (matId.HasValue) matRepo.DeleteMaterial(matId.Value);
            if (catId.HasValue) matRepo.DeleteCategory(catId.Value);
        }
    }

    [Fact]
    public void MaterialPhotos_EndToEndStorageTriggersAndImport_WorksAndCleansUp()
    {
        var matRepo = new MaterialRepository(_factory);
        var photoRepo = new MaterialPhotoRepository(_factory);
        var suffix = Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();
        var sku = $"TPH-{suffix}";
        var tempRoot = Path.Combine(Path.GetTempPath(), "sd_photos_test_" + Guid.NewGuid().ToString("N"));
        var importDir = Path.Combine(tempRoot, "import");
        var storageDir = Path.Combine(tempRoot, "storage");
        Directory.CreateDirectory(importDir);

        int? catId = null;
        int? matId = null;

        try
        {
            var storage = new PhotoStorageService(storageDir);
            var service = new MaterialPhotoService(_factory, storage);

            Assert.Throws<ArgumentException>(() => storage.ResolveFullPath("../x.jpg"));

            catId = matRepo.CreateCategory(new MaterialCategory
            {
                CategoryName = $"TEST_PH_CAT_{suffix}",
                Description = "Тест галереи фото"
            });
            matId = matRepo.CreateMaterial(new Material
            {
                Sku = sku,
                MaterialName = $"Тестовый материал фото {suffix}",
                IdCategory = catId.Value,
                Unit = "шт",
                MinStock = 1m,
                CurrentStock = 5m,
                UnitPrice = 100m
            });

            var src1 = Path.Combine(importDir, $"{sku}.png");
            var src2 = Path.Combine(importDir, $"{sku}_2.png");
            var srcWide = Path.Combine(tempRoot, "wide.png");
            var srcUnknown = Path.Combine(importDir, "UNKNOWN-SKU-XYZ.png");
            CreateTestPng(src1, 400, 300, Color.SteelBlue);
            CreateTestPng(src2, 500, 400, Color.ForestGreen);
            CreateTestPng(srcWide, 3000, 1000, Color.OrangeRed);
            CreateTestPng(srcUnknown, 200, 200, Color.Gray);

            var p1 = service.AddPhotoFromFile(matId.Value, src1, 1, "Первое фото");
            var p2 = service.AddPhotoFromFile(matId.Value, src2, 1, "Второе фото");

            Assert.True(p1.IsPrimary);
            Assert.False(p2.IsPrimary);
            Assert.Equal(1, p1.SortOrder);
            Assert.Equal(2, p2.SortOrder);
            Assert.True(File.Exists(storage.ResolveFullPath(p1.FilePath)));
            Assert.True(File.Exists(storage.ResolveFullPath(p2.FilePath)));

            var stock = matRepo.GetStockById(matId.Value);
            Assert.NotNull(stock);
            Assert.Equal(2, stock!.PhotosCount);
            Assert.Equal(p1.FilePath, stock.PrimaryPhotoPath);

            service.SetPrimary(p2.IdPhoto);
            var afterPrimary = service.GetByMaterial(matId.Value);
            Assert.Single(afterPrimary, x => x.IsPrimary);
            Assert.Equal(p2.IdPhoto, afterPrimary.First(x => x.IsPrimary).IdPhoto);

            service.DeletePhoto(p2.IdPhoto);
            Assert.False(File.Exists(storage.ResolveFullPath(p2.FilePath)));
            var afterDelete = service.GetByMaterial(matId.Value);
            Assert.Single(afterDelete);
            Assert.True(afterDelete[0].IsPrimary);
            Assert.Equal(p1.IdPhoto, afterDelete[0].IdPhoto);

            // Проверка триггеров валидации пути
            Assert.ThrowsAny<MySqlException>(() => photoRepo.Add(new MaterialPhoto
            {
                IdMaterial = matId.Value,
                FilePath = "C:/x.jpg",
                MimeType = "image/jpeg",
                FileSize = 10
            }));
            Assert.ThrowsAny<MySqlException>(() => photoRepo.Add(new MaterialPhoto
            {
                IdMaterial = matId.Value,
                FilePath = "../x.jpg",
                MimeType = "image/jpeg",
                FileSize = 10
            }));

            // Проверка уменьшения большого изображения (3000×1000 -> 1600×533 ±1)
            var wide = service.AddPhotoFromFile(matId.Value, srcWide, 1);
            Assert.Equal(1600, wide.WidthPx);
            Assert.InRange(wide.HeightPx ?? 0, 532, 534);

            // Проверка массового импорта (удаляем p1 и wide сначала, чтобы проверить чистый импорт по имени файла)
            service.DeletePhoto(p1.IdPhoto);
            service.DeletePhoto(wide.IdPhoto);

            var importResult = service.ImportFromFolder(importDir, [stock], 1);
            Assert.Equal(2, importResult.Added);
            Assert.Single(importResult.Skipped);
        }
        finally
        {
            if (matId.HasValue) matRepo.DeleteMaterial(matId.Value);
            if (catId.HasValue) matRepo.DeleteCategory(catId.Value);
            if (Directory.Exists(tempRoot))
            {
                try { Directory.Delete(tempRoot, recursive: true); } catch { }
            }
        }
    }

    private static void CreateTestPng(string path, int width, int height, Color color)
    {
        using var bmp = new Bitmap(width, height, PixelFormat.Format24bppRgb);
        using var g = Graphics.FromImage(bmp);
        g.Clear(color);
        bmp.Save(path, ImageFormat.Png);
    }
}
