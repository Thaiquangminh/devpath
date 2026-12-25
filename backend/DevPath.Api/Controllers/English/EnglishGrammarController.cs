using DevPath.Api.Application.English.Grammar;
using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Chủ điểm ngữ pháp và bài tập.</summary>
[ApiController]
[Route("api/english/grammar")]
public class EnglishGrammarController(IGrammarService service) : ControllerBase
{
    [HttpGet]
    public Task<List<GrammarUnitSummaryResponse>> List() => service.GetUnitsAsync();

    [HttpGet("{id}")]
    public GrammarUnitResponse Get(string id) => service.GetUnit(id);

    [HttpPost("{id}/answers")]
    public Task<GrammarResultResponse> Answers(string id, GrammarAnswersRequest request) => service.AnswerAsync(id, request);
}
