namespace DevPath.Api.Models.Learning;

/// <summary>Một việc đã làm: kind là theory, practice hoặc quiz; Ref là id chặng (day-3, week-1).</summary>
public record Activity(string TopicId, string Kind, string Ref, DateTime CreatedAt);
