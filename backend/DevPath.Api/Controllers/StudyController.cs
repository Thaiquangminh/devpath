using DevPath.Api.Application.Study;
using DevPath.Api.Application.Study.Request;
using DevPath.Api.Application.Study.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

/// <summary>Công cụ tự học: thẻ ghi nhớ và đoạn tô sáng trong bài.</summary>
[ApiController]
[Route("api")]
public class StudyController(ICardService cards, IHighlightService highlights) : ControllerBase
{
    [HttpGet("cards")]
    public Task<CardListResponse> Cards([FromQuery] DateOnly today) => cards.GetAsync(today);

    [HttpGet("cards/summary")]
    public Task<CardSummaryResponse> CardSummary([FromQuery] DateOnly today) => cards.GetSummaryAsync(today);

    [HttpPost("cards")]
    public Task<CardResponse> AddCard(AddCardRequest request) => cards.AddAsync(request);

    [HttpPost("cards/{id:long}/review")]
    public Task<CardReviewResponse> ReviewCard(long id, ReviewCardRequest request) => cards.ReviewAsync(id, request);

    [HttpDelete("cards/{id:long}")]
    public async Task<IActionResult> DeleteCard(long id)
    {
        await cards.DeleteAsync(id);
        return NoContent();
    }

    [HttpGet("highlights")]
    public Task<List<HighlightItemResponse>> AllHighlights() => highlights.GetAllAsync();

    [HttpGet("topics/{topicId}/days/{day:int}/highlights")]
    public Task<List<HighlightResponse>> DayHighlights(string topicId, int day) => highlights.GetDayAsync(topicId, day);

    [HttpPost("topics/{topicId}/days/{day:int}/highlights")]
    public Task<HighlightResponse> AddHighlight(string topicId, int day, AddHighlightRequest request) => highlights.AddAsync(topicId, day, request);

    [HttpDelete("highlights/{id:long}")]
    public async Task<IActionResult> DeleteHighlight(long id)
    {
        await highlights.DeleteAsync(id);
        return NoContent();
    }
}
