namespace DevPath.Api.Auth;

/// <summary>Tên vai trò, claim và chính sách dùng khi đăng nhập.</summary>
public static class AuthNames
{
    public const string Admin = "admin";
    public const string Stamp = "devpath:stamp";
    public const string RateLimit = "auth";
    /// <summary>Nhắn tin, theo dõi, báo đang gõ: tính theo người dùng.</summary>
    public const string SocialLimit = "social";
}
