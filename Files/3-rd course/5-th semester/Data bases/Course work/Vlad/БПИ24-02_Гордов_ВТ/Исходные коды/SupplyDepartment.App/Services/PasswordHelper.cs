using System.Security.Cryptography;
using System.Text;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Утилита хеширования и проверки паролей (SHA-256).
/// Совместима с форматом хешей в db/03_seed.sql и поддерживает солёный формат salt:sha256.
/// </summary>
public static class PasswordHelper
{
    /// <summary>
    /// Вычисляет SHA-256 хеш пароля в нижнем регистре (64 hex-символа).
    /// </summary>
    public static string Hash(string password)
    {
        ArgumentNullException.ThrowIfNull(password);
        var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(password));
        return Convert.ToHexString(bytes).ToLowerInvariant();
    }

    /// <summary>
    /// Вычисляет солёный SHA-256 хеш в формате salt:sha256.
    /// </summary>
    public static string HashWithSalt(string password)
    {
        ArgumentNullException.ThrowIfNull(password);
        var saltBytes = RandomNumberGenerator.GetBytes(16);
        var salt = Convert.ToHexString(saltBytes).ToLowerInvariant();
        var hash = Hash($"{salt}:{password}");
        return $"{salt}:{hash}";
    }

    /// <summary>
    /// Проверяет соответствие введённого пароля сохранённому хешу (обычному или salt:sha256).
    /// </summary>
    public static bool Verify(string? password, string? storedHash)
    {
        if (string.IsNullOrEmpty(password) || string.IsNullOrWhiteSpace(storedHash))
        {
            return false;
        }

        string expectedHex;
        string actualHex;

        var colonIndex = storedHash.IndexOf(':');
        if (colonIndex > 0 && colonIndex < storedHash.Length - 1)
        {
            var salt = storedHash[..colonIndex];
            expectedHex = storedHash[(colonIndex + 1)..].Trim().ToLowerInvariant();
            actualHex = Hash($"{salt}:{password}");
        }
        else
        {
            expectedHex = storedHash.Trim().ToLowerInvariant();
            actualHex = Hash(password);
        }

        var expectedBytes = Encoding.ASCII.GetBytes(expectedHex);
        var actualBytes = Encoding.ASCII.GetBytes(actualHex);

        return expectedBytes.Length == actualBytes.Length
            && CryptographicOperations.FixedTimeEquals(expectedBytes, actualBytes);
    }
}
