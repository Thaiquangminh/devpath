using DevPath.Domain.Social;

namespace DevPath.Application.Social.Response;

/// <param name="CanMessage">false khi một trong hai đã chặn nhau.</param>
public record PersonResponse(int Id, string DisplayName, string Bio, int Avatar, bool Following, bool FollowsMe, bool Blocked, bool CanMessage, bool Online, int Followers);

public record ChatResponse(int PeerId, string PeerName, int PeerAvatar, bool Online, ChatMessage Last, int Unread);

public record UnreadResponse(int Unread);
