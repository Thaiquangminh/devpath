namespace DevPath.Domain.Auth;

/// <summary>Loại link gửi qua email.</summary>
public static class EmailTokenKind
{
    public const string Verify = "verify", Reset = "reset";
}

/// <summary>Link gửi qua email. Chỉ có bản băm của mã nằm trong database.</summary>
public record EmailToken(int UserId, string Kind, string Email);
