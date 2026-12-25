using DevPath.Domain.Social;

namespace DevPath.Application.Abstractions.Persistence;

/// <summary>Theo dõi và chặn.</summary>
public interface ISocialRepository
{
    /// <summary>Discover: tìm theo tên hiển thị (không phân biệt dấu) hoặc đúng tên đăng nhập; không gõ gì thì gợi ý người chưa theo dõi.</summary>
    Task<List<Person>> ListAsync(int me, PeopleList list, string query, int limit);
    Task<Person?> FindAsync(int me, int id);

    /// <summary>false nếu đã theo dõi từ trước, người kia không tồn tại, hoặc một trong hai đã chặn nhau.</summary>
    Task<bool> FollowAsync(int me, int id);
    Task UnfollowAsync(int me, int id);

    /// <summary>Chặn, đồng thời gỡ theo dõi cả hai chiều và coi tin của người đó là đã đọc.</summary>
    Task BlockAsync(int me, int id);
    Task UnblockAsync(int me, int id);

    /// <summary>Những người cần biết tôi vừa vào hay rời: đang theo dõi tôi hoặc đã nhắn tin với tôi, không ai chặn ai.</summary>
    Task<List<int>> WatchersAsync(int me);
}
