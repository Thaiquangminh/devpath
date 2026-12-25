using DevPath.Application.Social.Response;
using DevPath.Domain.Social;

namespace DevPath.Application.Social;

public interface IChatService
{
    Task<List<ChatResponse>> ChatsAsync();
    Task<UnreadResponse> UnreadAsync();
    Task<List<ChatMessage>> MessagesAsync(int peer, long? before, long? after);
    Task<ChatMessage> SendAsync(int peer, string? body);
    Task ReadAsync(int peer, long upTo);

    /// <summary>Báo cho người kia là tôi đang gõ. Không lưu gì.</summary>
    Task TypingAsync(int peer);
}
