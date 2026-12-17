namespace DevPath.Api.Data.Repository;

public interface IReviewCardRepository
{
    /// <summary>question id → (hộp, ngày đến hạn) của một người ở một chủ đề.</summary>
    Task<Dictionary<string, (int Box, DateOnly Due)>> GetAsync(int user, string topic);

    Task SaveAsync(int user, string topic, string question, int box, DateOnly due);
}
