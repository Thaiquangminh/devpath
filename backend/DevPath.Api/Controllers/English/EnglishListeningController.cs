using DevPath.Api.Application.English.Listening;
using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Bộ câu nghe chép và nói theo.</summary>
[ApiController]
[Route("api/english/dictation")]
public class EnglishListeningController(IListeningService service) : ControllerBase
{
    [HttpGet]
    public Task<List<DictationSummaryResponse>> List() => service.GetSetsAsync();

    [HttpGet("{id}")]
    public DictationSetResponse Get(string id) => service.GetSet(id);

    [HttpPost("{id}/log")]
    public async Task<IActionResult> Log(string id, ListeningLogRequest request)
    {
        await service.LogAsync(id, request);
        return NoContent();
    }
}
