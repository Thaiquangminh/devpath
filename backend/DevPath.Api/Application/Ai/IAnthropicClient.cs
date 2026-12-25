namespace DevPath.Api.Application.Ai;

public interface IAnthropicClient
{
    bool Enabled { get; }
    string Model { get; }

    /// <summary>Gửi một lượt hỏi, trả về phần chữ của câu trả lời.</summary>
    Task<string> CompleteAsync(string system, string user, int maxTokens, CancellationToken cancellationToken);
}
