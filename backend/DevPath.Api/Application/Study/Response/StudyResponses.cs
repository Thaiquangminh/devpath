namespace DevPath.Api.Application.Study.Response;

public record CardResponse(long Id, string TopicId, string TopicTitle, int Day, string Front, string Back, int? Box, DateOnly Due, DateTime CreatedAt);

public record CardListResponse(List<CardResponse> Cards, int Due);

public record CardSummaryResponse(int Due, int Total);

public record CardReviewResponse(int Box, DateOnly Due);

public record HighlightResponse(long Id, string Quote, int Occurrence, string Color);

/// <summary>Đoạn tô sáng ở mọi bài, kèm tên chủ đề và bài (trang Ghi chú).</summary>
public record HighlightItemResponse(long Id, string TopicId, string TopicTitle, int Week, int Day, string DayTitle, string Quote, string Color, DateTime CreatedAt);
