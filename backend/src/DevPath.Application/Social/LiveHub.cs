using System.Threading.Channels;
using DevPath.Application.Common.Exceptions;

namespace DevPath.Application.Social;

/// <summary>Một tin gửi ngay xuống trình duyệt: <c>{"type":"message","data":{…}}</c>.</summary>
public record LiveEvent(string Type, object? Data = null);

/// <summary>
/// Danh sách trình duyệt đang mở app, giữ trong bộ nhớ nên chỉ đúng khi chạy một server.
/// Không giữ tin cho người vắng mặt: mọi thứ đã nằm trong database, trình duyệt kết nối lại thì tự tải bù.
/// </summary>
public sealed class LiveHub
{
    public const int MaxPerUser = 20, Backlog = 200;

    private readonly object gate = new();
    private readonly Dictionary<int, HashSet<Connection>> users = new();

    public sealed class Connection(int user)
    {
        internal Channel<LiveEvent> Channel { get; } = System.Threading.Channels.Channel.CreateBounded<LiveEvent>(Backlog);
        public int User => user;
        /// <summary>Hết (completed) khi trình duyệt nhận quá chậm; lúc đó phải đóng kết nối để nó vào lại và tải bù.</summary>
        public ChannelReader<LiveEvent> Events => Channel.Reader;
    }

    /// <summary><c>First</c>: người này vừa từ vắng mặt thành có mặt.</summary>
    public (Connection Connection, bool First) Connect(int user)
    {
        lock (gate)
        {
            if (!users.TryGetValue(user, out var open)) users[user] = open = [];
            if (open.Count >= MaxPerUser) throw new TooManyRequestsException("Bạn đang mở quá nhiều cửa sổ.");
            var connection = new Connection(user);
            open.Add(connection);
            return (connection, open.Count == 1);
        }
    }

    /// <summary>true nếu đó là kết nối cuối cùng của người này.</summary>
    public bool Disconnect(Connection connection)
    {
        lock (gate)
        {
            if (!users.TryGetValue(connection.User, out var open) || !open.Remove(connection)) return false;
            connection.Channel.Writer.TryComplete();
            if (open.Count > 0) return false;
            users.Remove(connection.User);
            return true;
        }
    }

    public bool IsOnline(int user) { lock (gate) return users.ContainsKey(user); }

    public void Send(int user, LiveEvent e)
    {
        lock (gate)
            if (users.TryGetValue(user, out var open))
                foreach (var c in open)
                    if (!c.Channel.Writer.TryWrite(e)) c.Channel.Writer.TryComplete();
    }
}
