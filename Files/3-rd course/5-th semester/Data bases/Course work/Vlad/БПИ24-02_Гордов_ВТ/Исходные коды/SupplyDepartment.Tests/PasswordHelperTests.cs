using SupplyDepartment.App.Services;
using Xunit;

namespace SupplyDepartment.Tests;

public sealed class PasswordHelperTests
{
    [Fact]
    public void Hash_Admin123_MatchesSeededSha256Hash()
    {
        var hash = PasswordHelper.Hash("admin123");
        Assert.Equal("240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9", hash);
    }

    [Fact]
    public void Verify_ValidAndInvalidPasswords_ReturnsExpectedResult()
    {
        var hash = PasswordHelper.Hash("manager123");

        Assert.True(PasswordHelper.Verify("manager123", hash));
        Assert.False(PasswordHelper.Verify("wrongpass", hash));
        Assert.False(PasswordHelper.Verify("", hash));
        Assert.False(PasswordHelper.Verify(null, hash));
        Assert.False(PasswordHelper.Verify("manager123", null));
    }

    [Fact]
    public void HashWithSalt_VerifyRoundTrip_Succeeds()
    {
        var salted = PasswordHelper.HashWithSalt("store123");

        Assert.Contains(':', salted);
        Assert.True(PasswordHelper.Verify("store123", salted));
        Assert.False(PasswordHelper.Verify("store124", salted));
    }
}
