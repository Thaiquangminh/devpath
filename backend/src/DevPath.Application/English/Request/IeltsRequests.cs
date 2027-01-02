namespace DevPath.Application.English.Request;

public record IeltsSubmitRequest(string? Mode, string? Token, Dictionary<string, string>? Answers, int Seconds, DateOnly Today);

public record IeltsWritingRequest(string? Text);

/// <summary>Câu thứ <c>Index</c> (từ 0) của Part 1 hoặc 3; Part 2 là thẻ chủ đề, bỏ qua Index.</summary>
public record IeltsSpeakingRequest(int Part, int Index, string? Text);
