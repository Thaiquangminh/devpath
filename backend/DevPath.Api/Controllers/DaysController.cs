using DevPath.Api.Application.Days;
using DevPath.Api.Application.Days.Request;
using DevPath.Api.Application.Days.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/topics/{topicId}/days/{number:int}")]
public class DaysController(IDayService service) : ControllerBase
{
    [HttpGet]
    public Task<DayResponse> Get(string topicId, int number) => service.GetAsync(topicId, number);

    [HttpPut("progress")]
    public async Task<IActionResult> SaveProgress(string topicId, int number, ProgressUpdateRequest request)
    {
        await service.SaveProgressAsync(topicId, number, request);
        return NoContent();
    }
}
