using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Listening;

public interface IListeningService
{
    Task<List<DictationSummaryResponse>> GetSetsAsync();
    DictationSetResponse GetSet(string id);
    Task LogAsync(string id, ListeningLogRequest request);
}
