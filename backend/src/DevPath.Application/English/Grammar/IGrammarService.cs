using DevPath.Application.English.Request;
using DevPath.Application.English.Response;

namespace DevPath.Application.English.Grammar;

public interface IGrammarService
{
    Task<List<GrammarUnitSummaryResponse>> GetUnitsAsync();
    GrammarUnitResponse GetUnit(string id);
    Task<GrammarResultResponse> AnswerAsync(string id, GrammarAnswersRequest request);
}
