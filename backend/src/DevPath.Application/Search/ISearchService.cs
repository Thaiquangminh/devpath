using DevPath.Application.Search.Response;

namespace DevPath.Application.Search;

public interface ISearchService
{
    Task<List<SearchHitResponse>> SearchAsync(string query);
}
