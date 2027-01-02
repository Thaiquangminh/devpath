using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using DevPath.Application.Quizzes;
using DevPath.Application.Study;
using DevPath.Domain.English;

namespace DevPath.Application.English.Mistakes;

/// <summary>Ôn lại câu tiếng Anh từng làm sai (ngữ pháp, đọc hiểu, nghe, TOEIC) theo lịch ngắt quãng như từ vựng.</summary>
public sealed class EnglishMistakeService(IEnglishMistakeRepository mistakes, IEnglishLogRepository log, IEnglishCatalog catalog, ICurrentUser user) : IEnglishMistakeService
{
    /// <summary>Số câu gửi mỗi lần: bài đọc và đoạn TOEIC khá dài, gửi hết sẽ nặng.</summary>
    public const int MaxItems = 40;

    public async Task<EnglishMistakesResponse> GetAsync(DateOnly today)
    {
        ClientDate.Check(today);
        // Đã xếp theo hạn ôn, nên cắt bớt thì vẫn giữ các câu đến hạn trước
        var all = (await mistakes.GetAllAsync(user.Id)).Select(m => MistakeResolver.Resolve(catalog, m)).OfType<EnglishMistakeResponse>().ToList();
        return new EnglishMistakesResponse(all.Count(m => m.Due <= today), all.Count, all.Take(MaxItems).ToList());
    }

    public async Task<int> CountDueAsync(DateOnly today) =>
        (await mistakes.GetAllAsync(user.Id)).Count(m => m.Due <= today && MistakeResolver.Resolve(catalog, m) is not null);

    public async Task<object> ReviewAsync(ReviewMistakeRequest request)
    {
        var today = ClientDate.Check(request.Today);
        var key = new MistakeKey(request.Source ?? "", request.Ref ?? "");
        var m = await mistakes.FindAsync(user.Id, key) ?? throw new NotFoundException();
        var (box, due, memory) = Spaced.Next(m.Box, m.Memory, request.Correct, today);
        await mistakes.SaveReviewAsync(user.Id, key, box, due, request.Correct, memory);
        await log.LogAsync(user.Id, LogKind.Mistake, $"{key.Source}:{key.Ref}", request.Correct ? 100 : 0);
        return new { box, due };
    }
}
