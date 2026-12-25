using DevPath.Api.Application.Auth;
using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using DevPath.Api.Data.English;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.English;

namespace DevPath.Api.Application.English.Listening;

public interface IListeningService
{
    Task<List<DictationSummaryResponse>> GetSetsAsync();
    DictationSetResponse GetSet(string id);
    Task LogAsync(string id, ListeningLogRequest request);
}

/// <summary>
/// Nghe chép (nghe câu rồi gõ lại) và nói theo (nghe rồi nói lại). Câu được đọc bằng giọng của trình duyệt
/// nên trình duyệt có sẵn câu gốc và tự chấm; server chỉ cung cấp bộ câu và ghi điểm.
/// </summary>
public sealed class ListeningService(IEnglishLogRepository log, IEnglishCatalog catalog, ICurrentUser user) : IListeningService
{
    public async Task<List<DictationSummaryResponse>> GetSetsAsync()
    {
        var best = await log.GetBestAsync(user.Id, LogKind.Dictation, LogKind.Shadowing);
        return catalog.Dictation.Select(s => new DictationSummaryResponse(s.Id, s.Title, s.Level, s.Sentences.Count,
            best.Score(LogKind.Dictation, s.Id), best.Score(LogKind.Shadowing, s.Id))).ToList();
    }

    public DictationSetResponse GetSet(string id)
    {
        var s = Find(id);
        return new DictationSetResponse(s.Id, s.Title, s.Level, s.Sentences);
    }

    public Task LogAsync(string id, ListeningLogRequest request)
    {
        var kind = request.Mode switch { "dictation" => LogKind.Dictation, "shadowing" => LogKind.Shadowing, _ => throw new BadRequestException("Chế độ phải là dictation hoặc shadowing.") };
        return log.LogAsync(user.Id, kind, Find(id).Id, Math.Clamp(request.Score, 0, 100));
    }

    private DictationSet Find(string id) => catalog.Dictation.FirstOrDefault(x => x.Id == id) ?? throw new NotFoundException();
}
