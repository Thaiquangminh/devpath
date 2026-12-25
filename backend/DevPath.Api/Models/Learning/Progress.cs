namespace DevPath.Api.Models.Learning;

public record Progress(bool Theory, bool Practice, string Note, bool Bookmarked = false)
{
    public static readonly Progress Empty = new(false, false, "");
}

/// <summary>Dữ liệu học thô của một người ở một chủ đề.</summary>
public record LearningData(Dictionary<int, Progress> Progress, List<Attempt> Attempts);
