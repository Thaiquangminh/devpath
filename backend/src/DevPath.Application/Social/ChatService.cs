using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Social.Response;
using DevPath.Domain.Social;

namespace DevPath.Application.Social;

/// <summary>Nhắn tin riêng giữa hai người. Lưu vào database trước, rồi mới gửi ngay cho các cửa sổ đang mở của cả hai.</summary>
public sealed class ChatService(IMessageRepository messages, ISocialRepository social, IUserRepository users, LiveHub hub, ICurrentUser user) : IChatService
{
    public const int PageSize = 50;
    private const int MaxLength = 2000, MaxChats = 200;

    public async Task<List<ChatResponse>> ChatsAsync()
    {
        // Người đã chặn nhau thì không thấy nhau có mặt
        var visible = (await social.WatchersAsync(user.Id)).ToHashSet();
        return (await messages.ChatsAsync(user.Id, MaxChats))
            .Select(c => new ChatResponse(c.PeerId, c.PeerName, c.PeerAvatar, visible.Contains(c.PeerId) && hub.IsOnline(c.PeerId), c.Last, c.Unread)).ToList();
    }

    public async Task<UnreadResponse> UnreadAsync() => new(await messages.UnreadAsync(user.Id));

    public Task<List<ChatMessage>> MessagesAsync(int peer, long? before, long? after) => messages.GetAsync(user.Id, peer, before, after, PageSize);

    public async Task<ChatMessage> SendAsync(int peer, string? body)
    {
        var text = (body ?? "").Trim();
        if (text.Length is 0 or > MaxLength) throw new BadRequestException($"Tin nhắn dài 1–{MaxLength} ký tự.");
        var person = await FindAsync(peer);
        if (person.Blocked) throw new ForbiddenException("Bạn đang chặn người này. Bỏ chặn rồi mới nhắn được.");
        var sent = person.BlockedMe ? null : await messages.AddAsync(user.Id, peer, text);
        if (sent is null) throw new ForbiddenException("Không gửi được tin cho người này.");

        var me = await users.GetAsync(user.Id);
        var e = new LiveEvent("message", new { message = sent, name = me?.DisplayName ?? "" });
        hub.Send(peer, e);
        hub.Send(user.Id, e);   // các cửa sổ khác của chính tôi
        return sent;
    }

    public async Task ReadAsync(int peer, long upTo)
    {
        if (await messages.ReadAsync(user.Id, peer, upTo) == 0) return;
        var e = new LiveEvent("read", new { by = user.Id, peer, upTo });
        hub.Send(user.Id, e);
        hub.Send(peer, e);
    }

    public async Task TypingAsync(int peer)
    {
        var person = await FindAsync(peer);
        if (!person.Blocked && !person.BlockedMe) hub.Send(peer, new LiveEvent("typing", new { id = user.Id }));
    }

    private async Task<Person> FindAsync(int peer)
    {
        if (peer == user.Id) throw new BadRequestException("Không nhắn cho chính mình được.");
        return await social.FindAsync(user.Id, peer) ?? throw new NotFoundException();
    }
}
