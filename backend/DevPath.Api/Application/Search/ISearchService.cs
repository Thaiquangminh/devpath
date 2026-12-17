using DevPath.Api.Application.Search.Response;

namespace DevPath.Api.Application.Search;

public interface ISearchService
{
    Task<List<SearchHitResponse>> SearchAsync(string query);
}
