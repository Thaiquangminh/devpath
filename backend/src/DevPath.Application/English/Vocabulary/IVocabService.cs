using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Vocabulary;

public interface IVocabService
{
    Task<VocabListResponse> GetVocabAsync(DateOnly today);
    /// <returns>Null nếu từ đã có trong danh sách.</returns>
    Task<VocabResponse?> AddWordAsync(AddWordRequest request);
    Task<object> ReviewWordAsync(long id, ReviewWordRequest request);
    Task DeleteWordAsync(long id);
    Task<List<DeckSummaryResponse>> GetDecksAsync();
    Task<DeckResponse> GetDeckAsync(string id);
    Task<List<DeckSearchResponse>> SearchDecksAsync(string? query);
    Task<int> AddDeckAsync(string id, AddDeckRequest request);
}
