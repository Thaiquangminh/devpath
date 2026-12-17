using System.Security.Cryptography;

namespace DevPath.Api.Application.Auth;

/// <summary>Băm mật khẩu bằng PBKDF2-SHA256 có muối. Dạng lưu: pbkdf2-sha256$số-vòng$muối$băm (base64).</summary>
public static class PasswordHasher
{
    private const int Iterations = 600_000;   // mức OWASP khuyến nghị cho PBKDF2-SHA256
    private const int SaltSize = 16;
    private const int HashSize = 32;

    public static string Hash(string password)
    {
        var salt = RandomNumberGenerator.GetBytes(SaltSize);
        var hash = Rfc2898DeriveBytes.Pbkdf2(password, salt, Iterations, HashAlgorithmName.SHA256, HashSize);
        return $"pbkdf2-sha256${Iterations}${Convert.ToBase64String(salt)}${Convert.ToBase64String(hash)}";
    }

    public static bool Verify(string password, string stored)
    {
        var parts = stored.Split('$');
        if (parts is not ["pbkdf2-sha256", var rounds, var salt, var hash] || !int.TryParse(rounds, out var iterations)) return false;
        var expected = Convert.FromBase64String(hash);
        var actual = Rfc2898DeriveBytes.Pbkdf2(password, Convert.FromBase64String(salt), iterations, HashAlgorithmName.SHA256, expected.Length);
        return CryptographicOperations.FixedTimeEquals(actual, expected);
    }

    /// <summary>Băm sẵn một mật khẩu giả: tên đăng nhập không tồn tại vẫn tốn thời gian như thật, không lộ tên nào có thật.</summary>
    public static readonly string Dummy = Hash(Guid.NewGuid().ToString());
}
