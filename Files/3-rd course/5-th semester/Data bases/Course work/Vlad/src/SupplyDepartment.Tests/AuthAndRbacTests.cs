using SupplyDepartment.App.Data;
using SupplyDepartment.App.Services;
using Xunit;

namespace SupplyDepartment.Tests;

[Collection("Database")]
public sealed class AuthAndRbacTests
{
    private readonly DbConnectionFactory _factory;

    public AuthAndRbacTests(DatabaseTestFixture fixture)
    {
        _factory = fixture.Factory;
    }

    [Theory]
    [InlineData("admin", "admin123", RoleCodes.Admin, "Администратор")]
    [InlineData("manager", "manager123", RoleCodes.Manager, "Менеджер по снабжению")]
    [InlineData("storekeeper", "store123", RoleCodes.Storekeeper, "Кладовщик")]
    public void Authenticate_AllThreeSeededRoles_Succeeds(
        string login,
        string password,
        string expectedRoleCode,
        string expectedRoleName)
    {
        var repo = new AuthRepository(_factory);
        var result = repo.AuthenticateDetailed(login, password);

        Assert.Equal(AuthStatus.Success, result.Status);
        Assert.NotNull(result.User);
        Assert.Equal(login, result.User!.Login);
        Assert.Equal(expectedRoleCode, result.User.RoleCode);
        Assert.Equal(expectedRoleName, result.User.RoleName);
        Assert.True(result.User.IsActive);
    }

    [Fact]
    public void Authenticate_WrongPasswordOrUnknownUser_FailsGracefully()
    {
        var repo = new AuthRepository(_factory);

        var wrongPass = repo.AuthenticateDetailed("admin", "incorrect");
        Assert.Equal(AuthStatus.WrongPassword, wrongPass.Status);
        Assert.Null(wrongPass.User);

        var notFound = repo.AuthenticateDetailed("nonexistent_user_xyz", "123");
        Assert.Equal(AuthStatus.UserNotFound, notFound.Status);
        Assert.Null(notFound.User);
    }

    [Fact]
    public void RolePermissions_EnforceExpectedSectionVisibility()
    {
        Assert.True(RolePermissions.CanAccessSection(RoleCodes.Admin, AppSection.Users));
        Assert.True(RolePermissions.CanBackupDatabase(RoleCodes.Admin));

        Assert.True(RolePermissions.CanAccessSection(RoleCodes.Manager, AppSection.Suppliers));
        Assert.True(RolePermissions.CanAccessSection(RoleCodes.Manager, AppSection.Charts));
        Assert.False(RolePermissions.CanAccessSection(RoleCodes.Manager, AppSection.Users));
        Assert.False(RolePermissions.CanBackupDatabase(RoleCodes.Manager));

        Assert.True(RolePermissions.CanAccessSection(RoleCodes.Storekeeper, AppSection.Materials));
        Assert.True(RolePermissions.CanAccessSection(RoleCodes.Storekeeper, AppSection.StockMovements));
        Assert.True(RolePermissions.CanReceiveOrders(RoleCodes.Storekeeper));
        Assert.True(RolePermissions.CanIssueRequests(RoleCodes.Storekeeper));
        Assert.False(RolePermissions.CanAccessSection(RoleCodes.Storekeeper, AppSection.Suppliers));
        Assert.False(RolePermissions.CanAccessSection(RoleCodes.Storekeeper, AppSection.Users));
        Assert.False(RolePermissions.CanManageOrders(RoleCodes.Storekeeper));
    }
}
