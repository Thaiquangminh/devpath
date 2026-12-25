namespace DevPath.Domain.Social;

public record ChatMessage(long Id, int From, int To, string Body, DateTime CreatedAt, DateTime? ReadAt);

/// <summary>Một cuộc trò chuyện: người kia, tin cuối và số tin tôi chưa đọc.</summary>
public record ChatSummary(int PeerId, string PeerName, int PeerAvatar, ChatMessage Last, int Unread);
