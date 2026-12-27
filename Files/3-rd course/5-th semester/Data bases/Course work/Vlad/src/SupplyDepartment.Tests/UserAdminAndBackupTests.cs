using System.Text;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using Xunit;

namespace SupplyDepartment.Tests;

[Collection("Database")]
public sealed class UserAdminAndBackupTests
{
    private readonly DbConnectionFactory _factory;

    public UserAdminAndBackupTests(DatabaseTestFixture fixture)
    {
        _factory = fixture.Factory;
    }

    [Fact]
    public void UserRepository_CreateEditToggleActiveResetPasswordAndDelete_WorksEndToEnd()
    {
        var userRepo = new UserRepository(_factory);
        var authRepo = new AuthRepository(_factory);
        var roles = userRepo.GetAllRoles();
        var managerRole = roles.First(r => r.RoleCode == RoleCodes.Manager);
        var storeRole = roles.First(r => r.RoleCode == RoleCodes.Storekeeper);

        var suffix = Guid.NewGuid().ToString("N")[..8];
        var login = $"tst_{suffix}";
        int? userId = null;

        try
        {
            userId = userRepo.Create(new User
            {
                Login = login,
                FullName = $"Тестовый Пользователь {suffix}",
                IdRole = managerRole.IdRole,
                IsActive = true
            }, "Pass123!");

            var created = userRepo.GetById(userId.Value);
            Assert.NotNull(created);
            Assert.Contains(":", created!.PasswordHash); // формат salt:sha256

            var authOk = authRepo.AuthenticateDetailed(login, "Pass123!");
            Assert.Equal(AuthStatus.Success, authOk.Status);

            created.FullName = $"Обновлённый Пользователь {suffix}";
            created.IdRole = storeRole.IdRole;
            userRepo.Update(created);

            var filtered = userRepo.GetAll(search: login, idRole: storeRole.IdRole, isActive: true);
            Assert.Single(filtered);

            userRepo.SetActive(userId.Value, false);
            var authInactive = authRepo.AuthenticateDetailed(login, "Pass123!");
            Assert.Equal(AuthStatus.UserInactive, authInactive.Status);

            userRepo.SetActive(userId.Value, true);
            userRepo.UpdatePassword(userId.Value, "NewPass456!");

            Assert.Equal(AuthStatus.WrongPassword, authRepo.AuthenticateDetailed(login, "Pass123!").Status);
            Assert.Equal(AuthStatus.Success, authRepo.AuthenticateDetailed(login, "NewPass456!").Status);

            Assert.True(userRepo.CountActiveAdmins() >= 1);
        }
        finally
        {
            if (userId.HasValue)
            {
                userRepo.Delete(userId.Value);
            }
        }
    }

    [Fact]
    public void InputValidator_ValidatesUserAndPasswordRules()
    {
        var validUser = new User
        {
            Login = "user_01.test",
            FullName = "Иванов Иван Иванович",
            IdRole = 2
        };
        Assert.True(InputValidator.ValidateUser(validUser, "secret123", requirePassword: true).IsValid);
        Assert.True(InputValidator.ValidateUser(validUser, null, requirePassword: false).IsValid);

        var badLogin = new User { Login = "ab", FullName = "Тест", IdRole = 2 };
        Assert.False(InputValidator.ValidateUser(badLogin, "secret123", requirePassword: true).IsValid);

        var badPass = InputValidator.ValidatePassword("123");
        Assert.False(badPass.IsValid);
    }

    [Fact]
    public void DatabaseBackupService_CreatesValidSqlDumpViaMysqldumpAndFallback()
    {
        var service = new DatabaseBackupService(_factory);
        var tempDir = Path.Combine(Path.GetTempPath(), $"supply_backup_test_{Guid.NewGuid():N}");
        Directory.CreateDirectory(tempDir);

        try
        {
            var dumpPath = Path.Combine(tempDir, "backup_main.sql");
            var result = service.CreateBackup(dumpPath);
            Assert.True(File.Exists(result.FilePath));
            Assert.True(result.FileSizeBytes > 5000);

            var sqlMain = File.ReadAllText(result.FilePath, Encoding.UTF8);
            Assert.Contains("CREATE TABLE", sqlMain);
            Assert.Contains("TRIGGER", sqlMain);
            Assert.Contains("PROCEDURE", sqlMain);
            Assert.Contains("VIEW", sqlMain);
            Assert.Contains("Администратор", sqlMain);
            Assert.DoesNotContain("utf8mb4_0900_ai_ci", sqlMain);

            var fallbackPath = Path.Combine(tempDir, "backup_fallback.sql");
            var fallback = service.CreateSqlDumpFallback(fallbackPath);
            Assert.False(fallback.UsedMysqldump);
            Assert.True(File.Exists(fallback.FilePath));
            Assert.True(fallback.FileSizeBytes > 5000);

            var sqlFallback = File.ReadAllText(fallback.FilePath, Encoding.UTF8);
            Assert.Contains("CREATE TABLE", sqlFallback);
            Assert.Contains("CREATE DEFINER=", sqlFallback);
            Assert.Contains("Металлопрокат", sqlFallback);
            Assert.DoesNotContain("utf8mb4_0900_ai_ci", sqlFallback);
        }
        finally
        {
            if (Directory.Exists(tempDir))
            {
                Directory.Delete(tempDir, recursive: true);
            }
        }
    }

    [Theory]
    [InlineData("admin", "admin123")]
    [InlineData("manager", "manager123")]
    [InlineData("storekeeper", "store123")]
    public void MainForm_RendersAllAllowedSectionsIncludingReportsChartsUsers(string login, string password)
    {
        Exception? threadException = null;

        var thread = new Thread(() =>
        {
            try
            {
                var authRepo = new AuthRepository(_factory);
                var auth = authRepo.AuthenticateDetailed(login, password);
                Assert.Equal(AuthStatus.Success, auth.Status);

                using var form = new MainForm(_factory, auth.User!);
                foreach (var section in Enum.GetValues<AppSection>())
                {
                    if (RolePermissions.CanAccessSection(auth.User!.RoleCode, section))
                    {
                        form.SelectSection(section);
                    }
                }
            }
            catch (Exception ex)
            {
                threadException = ex;
            }
        });

        thread.SetApartmentState(ApartmentState.STA);
        thread.Start();
        thread.Join();

        Assert.Null(threadException);
    }
}
