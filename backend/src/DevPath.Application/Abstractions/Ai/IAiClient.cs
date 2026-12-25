namespace DevPath.Application.Abstractions.Ai;

/// <summary>Một lượt trong cuộc hỏi đáp nhiều lượt. Lượt đầu và lượt cuối phải là của người hỏi.</summary>
public record AiTurn(bool FromUser, string Text);

public interface IAiClient
{
    bool Enabled { get; }
    string Model { get; }

    /// <summary>Gửi một lượt hỏi, trả về phần chữ của câu trả lời.</summary>
    Task<string> CompleteAsync(string system, string user, int maxTokens, CancellationToken cancellationToken);

    /// <summary>Gửi cả cuộc hỏi đáp, trả câu trả lời theo từng đoạn chữ ngay khi mô hình viết ra. Lỗi khi mở kết nối ném ở đoạn đầu tiên.</summary>
    IAsyncEnumerable<string> StreamAsync(string system, IReadOnlyList<AiTurn> turns, int maxTokens, CancellationToken cancellationToken);
}
