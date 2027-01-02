using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using DevPath.Application.English.Vocabulary;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers.English;

/// <summary>Từ vựng của người học và bộ từ có sẵn.</summary>
[ApiController]
[Route("api/english")]
public class EnglishVocabController(IVocabService service) : ControllerBase
{
    [HttpGet("vocab")]
    public Task<VocabListResponse> Vocab([FromQuery] DateOnly today) => service.GetVocabAsync(today);

    /// <summary>Thêm một từ; trả 204 nếu từ đã có trong danh sách.</summary>
    [HttpPost("vocab")]
    public Task<VocabResponse?> Add(AddWordRequest request) => service.AddWordAsync(request);

    [HttpPost("vocab/{id:long}/review")]
    public Task<object> Review(long id, ReviewWordRequest request) => service.ReviewWordAsync(id, request);

    [HttpDelete("vocab/{id:long}")]
    public async Task<IActionResult> Delete(long id)
    {
        await service.DeleteWordAsync(id);
        return NoContent();
    }

    [HttpGet("decks")]
    public Task<List<DeckSummaryResponse>> Decks() => service.GetDecksAsync();

    [HttpGet("decks/search")]
    public Task<List<DeckSearchResponse>> Search([FromQuery] string? q) => service.SearchDecksAsync(q);

    [HttpGet("decks/{id}")]
    public Task<DeckResponse> Deck(string id) => service.GetDeckAsync(id);

    [HttpPost("decks/{id}/add")]
    public async Task<object> AddDeck(string id, AddDeckRequest request) => new { added = await service.AddDeckAsync(id, request) };
}
