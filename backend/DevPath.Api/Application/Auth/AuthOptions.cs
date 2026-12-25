namespace DevPath.Api.Application.Auth;

/// <summary>Mục "Auth" trong appsettings.json.</summary>
public sealed class AuthOptions
{
    /// <summary>false: không cho tạo thêm tài khoản. Khi chưa có ai thì người đầu tiên vẫn đăng ký được.</summary>
    public bool AllowRegister { get; set; } = true;
}
