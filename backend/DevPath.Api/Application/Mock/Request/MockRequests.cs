namespace DevPath.Api.Application.Mock.Request;

public record StartMockRequest(List<int>? Weeks, int Count);

/// <param name="Seed">Số ngẫu nhiên server đã cấp lúc bắt đầu; cùng (tuần, số câu, seed) dựng lại đúng đề cũ.</param>
/// <param name="Seconds">Thời gian làm bài, tính ở trình duyệt.</param>
public record SubmitMockRequest(int Seed, List<int>? Weeks, int Count, Dictionary<string, int>? Answers, int Seconds, DateOnly Today);
