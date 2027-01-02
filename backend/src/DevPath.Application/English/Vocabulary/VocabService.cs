using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.English.Request;
using DevPath.Application.English.Response;
using DevPath.Application.Quizzes;
using DevPath.Application.Study;
using DevPath.Domain.English;

namespace DevPath.Application.English.Vocabulary;

/// <summary>Từ vựng của người học (ôn ngắt quãng như thẻ ghi nhớ) và các bộ từ có sẵn.</summary>
public sealed class VocabService(IVocabRepository repository, IEnglishLogRepository log, IEnglishCatalog catalog, ICurrentUser user) : IVocabService
{
    public const int MaxWords = 3000;
    private const int MaxWord = 60, MaxText = 300;
    private static readonly string[] Sources = ["manual", "deck", "reading", "ai", "talk"];

    public async Task<VocabListResponse> GetVocabAsync(DateOnly today)
    {
        var words = await repository.GetAllAsync(user.Id);
        return new VocabListResponse(words.Select(ToResponse).ToList(), words.Count(w => w.Due <= today));
    }

    public async Task<VocabResponse?> AddWordAsync(AddWordRequest request)
    {
        var today = ClientDate.Check(request.Today);
        var word = (request.Word ?? "").Trim();
        var meaning = (request.Meaning ?? "").Trim();
        if (word.Length is 0 or > MaxWord) throw new BadRequestException($"Từ dài 1–{MaxWord} ký tự.");
        if (meaning.Length is 0 or > MaxText) throw new BadRequestException($"Nghĩa dài 1–{MaxText} ký tự.");
        var source = Sources.Contains(request.Source) ? request.Source! : "manual";
        if ((await repository.CountAsync(user.Id, today)).Total >= MaxWords) throw new BadRequestException($"Tối đa {MaxWords} từ. Hãy xóa bớt từ cũ.");
        var added = await repository.AddAsync(user.Id, word, EnglishText.Cut(request.Pos, 20), meaning, EnglishText.Cut(request.Example, MaxText), source, today);
        return added is null ? null : ToResponse(added);
    }

    public async Task<object> ReviewWordAsync(long id, ReviewWordRequest request)
    {
        var today = ClientDate.Check(request.Today);
        var word = await repository.FindAsync(user.Id, id) ?? throw new NotFoundException();
        var (box, due, memory) = Spaced.Next(word.Box, word.Memory, request.Correct, today);
        await repository.SaveReviewAsync(user.Id, id, box, due, memory);
        await log.LogAsync(user.Id, LogKind.Review, word.Word, request.Correct ? 100 : 0);
        return new { box, due };
    }

    public Task DeleteWordAsync(long id) => repository.DeleteAsync(user.Id, id);

    public async Task<List<DeckSummaryResponse>> GetDecksAsync()
    {
        var have = await HaveAsync();
        return catalog.Decks.Select(d => new DeckSummaryResponse(d.Id, d.Title, d.Level, d.Description, d.Group ?? "Khác", d.Words.Count,
            d.Words.Count(w => have.Contains(w.Word.ToLowerInvariant())))).ToList();
    }

    /// <summary>Tìm trong mọi bộ từ: từ bắt đầu bằng chuỗi gõ xếp trước, rồi tới từ hoặc nghĩa có chứa.</summary>
    public async Task<List<DeckSearchResponse>> SearchDecksAsync(string? query)
    {
        var q = (query ?? "").Trim();
        if (q.Length is < 2 or > 60) return [];
        var hits = catalog.Decks.SelectMany(d => d.Words.Select(w => (Deck: d, Word: w)))
            .Where(x => x.Word.Word.Contains(q, StringComparison.OrdinalIgnoreCase) || x.Word.Meaning.Contains(q, StringComparison.OrdinalIgnoreCase))
            .OrderByDescending(x => x.Word.Word.StartsWith(q, StringComparison.OrdinalIgnoreCase)).ThenBy(x => x.Word.Word.Length)
            .DistinctBy(x => x.Word.Word.ToLowerInvariant()).Take(30).ToList();
        var have = (await repository.GetAllAsync(user.Id)).Select(w => w.Word.ToLowerInvariant()).ToHashSet();
        return hits.Select(x => new DeckSearchResponse(x.Word.Word, x.Word.Pos, x.Word.Meaning, x.Word.Example, have.Contains(x.Word.Word.ToLowerInvariant()), x.Deck.Title)).ToList();
    }

    public async Task<DeckResponse> GetDeckAsync(string id)
    {
        var deck = catalog.Decks.FirstOrDefault(d => d.Id == id) ?? throw new NotFoundException();
        var have = await HaveAsync();
        return new DeckResponse(deck.Id, deck.Title, deck.Level, deck.Description, deck.Group ?? "Khác",
            deck.Words.Select(w => new DeckWordResponse(w.Word, w.Pos, w.Meaning, w.Example, have.Contains(w.Word.ToLowerInvariant()))).ToList());
    }

    public async Task<int> AddDeckAsync(string id, AddDeckRequest request)
    {
        var today = ClientDate.Check(request.Today);
        var deck = catalog.Decks.FirstOrDefault(d => d.Id == id) ?? throw new NotFoundException();
        var have = await HaveAsync();
        var fresh = deck.Words.Where(w => !have.Contains(w.Word.ToLowerInvariant())).ToList();
        if (have.Count + fresh.Count > MaxWords) throw new BadRequestException($"Danh sách sẽ vượt {MaxWords} từ. Hãy xóa bớt từ cũ.");
        return fresh.Count == 0 ? 0 : await repository.AddManyAsync(user.Id, fresh, "deck", today);
    }

    private async Task<HashSet<string>> HaveAsync() => (await repository.GetAllAsync(user.Id)).Select(w => w.Word.ToLowerInvariant()).ToHashSet();

    private static VocabResponse ToResponse(VocabWord w) => new(w.Id, w.Word, w.Pos, w.Meaning, w.Example, w.Source, w.Box, w.Due, w.CreatedAt);
}
