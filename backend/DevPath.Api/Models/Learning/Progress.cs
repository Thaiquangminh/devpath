namespace DevPath.Api.Models.Learning;

public record Progress(bool Theory, bool Practice, string Note)
{
    public static readonly Progress Empty = new(false, false, "");
}
