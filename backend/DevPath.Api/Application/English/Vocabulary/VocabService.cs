using DevPath.Api.Application.Auth;
using DevPath.Api.Application.English.Request;
using DevPath.Api.Application.English.Response;
using DevPath.Api.Application.Quizzes;
using DevPath.Api.Application.Study;
using DevPath.Api.Data.English;
using DevPath.Api.Data.Repository;
using DevPath.Api.Exceptions;
using DevPath.Api.Models.English;

namespace DevPath.Api.Application.English.Vocabulary;

public interface IVocabService
{
    Task<VocabListResponse> GetVocabAsync(DateOnly today);
    /// <returns>Null nếu từ đã có trong danh sách.</returns>
    Task<VocabResponse?> AddWordAsync(AddWordRequest request);
    Task<object> ReviewWordAsync(long id, ReviewWordRequest request);
    Task DeleteWordAsync(long id);
    Task<List<DeckSummaryResponse>> GetDecksAsync();
    Task<DeckResponse> GetDeckAsync(string id);
    Task<int> AddDeckAsync(string id, AddDeckRequest request);
}

/// <summary>Từ vựng của người học (ôn ngắt quãng như thẻ ghi nhớ) và các bộ từ có sẵn.</summary>
public sealed class VocabService(IVocabRepository repository, IEnglishLogRepository log, IEnglishCatalog catalog, ICurrentUser user) : IVocabService
{
    private const int MaxWord = 60, MaxText = 300, MaxWords = 3000;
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
        var (box, due) = Spaced.Next(word.Box, request.Correct, today);
        await repository.SaveReviewAsync(user.Id, id, box, due);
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
