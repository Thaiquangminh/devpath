namespace DevPath.Api.Application.Auth;

/// <summary>Người đang đăng nhập trong request hiện tại.</summary>
public interface ICurrentUser
{
    /// <summary>Ném lỗi 401 nếu chưa đăng nhập.</summary>
    int Id { get; }
    bool IsAdmin { get; }
}
