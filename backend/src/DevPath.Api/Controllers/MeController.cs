using DevPath.Application.Backup;
using DevPath.Application.Leaderboard;
using DevPath.Application.Leaderboard.Response;
using DevPath.Application.Notes;
using DevPath.Application.Notes.Response;
using DevPath.Application.Search;
using DevPath.Application.Search.Response;
using DevPath.Application.Stats;
using DevPath.Application.Stats.Response;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

/// <summary>Dữ liệu gộp mọi chủ đề: tìm kiếm, thống kê, ghi chú, sao lưu.</summary>
[ApiController]
[Route("api")]
public class MeController(ISearchService search, IStatsService stats, INoteService notes, IBackupService backup) : ControllerBase
{
    [HttpGet("search")]
    public Task<List<SearchHitResponse>> Search([FromQuery] string? q) => search.SearchAsync(q ?? "");

    [HttpGet("stats")]
    public Task<StatsResponse> Stats([FromQuery] int offset = 0) => stats.GetAsync(offset);

    [HttpGet("leaderboard")]
    public Task<LeaderboardResponse> Leaderboard([FromServices] ILeaderboardService board, [FromQuery] string? period, [FromQuery] string? subject,
        [FromQuery] int offset = 0) => board.GetAsync(period, subject, offset);

    [HttpGet("review/summary")]
    public Task<List<Application.Quizzes.Response.ReviewSummaryResponse>> ReviewSummary([FromQuery] DateOnly today,
        [FromServices] Application.Quizzes.IQuizService quizzes) => quizzes.GetReviewSummaryAsync(today);

    [HttpGet("mistakes")]
    public Task<List<Application.Quizzes.Response.MistakeResponse>> Mistakes([FromServices] Application.Quizzes.IQuizService quizzes) =>
        quizzes.GetMistakesAsync();

    [HttpGet("notes")]
    public Task<List<NoteResponse>> Notes() => notes.GetAllAsync();

    [HttpGet("backup")]
    public async Task<IActionResult> Export()
    {
        var data = await backup.ExportAsync();
        Response.Headers.CacheControl = "no-store";
        return File(System.Text.Json.JsonSerializer.SerializeToUtf8Bytes(data, new System.Text.Json.JsonSerializerOptions(System.Text.Json.JsonSerializerDefaults.Web) { WriteIndented = true }),
            "application/json", $"devpath-sao-luu-{DateTime.Now:yyyy-MM-dd}.json");
    }

    [HttpPost("backup")]
    [RequestSizeLimit(50 * 1024 * 1024)]
    public async Task<object> Import(BackupData data) => new { rows = await backup.ImportAsync(data) };

    [HttpDelete("topics/{topicId}/progress")]
    public async Task<IActionResult> ResetTopic(string topicId)
    {
        await backup.ResetTopicAsync(topicId);
        return NoContent();
    }
}
