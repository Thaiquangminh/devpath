namespace DevPath.Api.Models.Learning;

/// <summary>Một chặng trên lộ trình: bài học, test tuần, test lớn hoặc test cuối khóa.</summary>
public record Node(string Id, string Type, int Week, int? Day, string Title, string Status, bool TheoryDone, bool PracticeDone);
