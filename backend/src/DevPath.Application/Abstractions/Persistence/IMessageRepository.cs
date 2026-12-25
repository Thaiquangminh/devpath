using DevPath.Domain.Social;

namespace DevPath.Application.Abstractions.Persistence;

public interface IMessageRepository
{
    /// <summary>Các cuộc trò chuyện, mới nhất trước.</summary>
    Task<List<ChatSummary>> ChatsAsync(int me, int limit);

    /// <summary>Tin giữa hai người, cũ trước mới sau. <paramref name="after"/>: các tin ngay sau mốc; <paramref name="before"/>: các tin ngay trước mốc; không có gì thì lấy mới nhất.</summary>
    Task<List<ChatMessage>> GetAsync(int me, int peer, long? before, long? after, int limit);

    /// <summary>null nếu người nhận không còn, hoặc một trong hai đã chặn nhau.</summary>
    Task<ChatMessage?> AddAsync(int from, int to, string body);

    /// <summary>Đánh dấu đã đọc tin của <paramref name="peer"/> tới <paramref name="upTo"/>; trả số tin vừa đổi.</summary>
    Task<int> ReadAsync(int me, int peer, long upTo);
    Task<int> UnreadAsync(int me);
}
