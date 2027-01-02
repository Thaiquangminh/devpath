using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Application.Common.Exceptions;
using DevPath.Application.Quizzes;
using DevPath.Application.Study.Request;
using DevPath.Application.Study.Response;
using DevPath.Domain.Study;

namespace DevPath.Application.Study;

public sealed class CardService(ICardRepository repository, ITopicCatalog catalog, ICurrentUser user) : ICardService
{
    private const int MaxFront = 500, MaxBack = 2000, MaxCards = 2000;

    public async Task<CardListResponse> GetAsync(DateOnly today)
    {
        var cards = (await repository.GetAllAsync(user.Id)).Select(ToResponse).ToList();
        return new CardListResponse(cards, cards.Count(c => c.Due <= today));
    }

    public async Task<CardSummaryResponse> GetSummaryAsync(DateOnly today)
    {
        var cards = await repository.GetAllAsync(user.Id);
        return new CardSummaryResponse(cards.Count(c => c.Due <= today), cards.Count);
    }

    public async Task<CardResponse> AddAsync(AddCardRequest request)
    {
        var today = ClientDate.Check(request.Today);
        var front = (request.Front ?? "").Trim();
        var back = (request.Back ?? "").Trim();
        if (front.Length is 0 or > MaxFront) throw new BadRequestException($"Mặt trước dài 1–{MaxFront} ký tự.");
        if (back.Length is 0 or > MaxBack) throw new BadRequestException($"Mặt sau dài 1–{MaxBack} ký tự.");
        var topic = request.TopicId ?? "";
        if (topic.Length > 0 && !catalog.All.Any(t => t.Id == topic)) throw new NotFoundException();
        if (await repository.CountAsync(user.Id) >= MaxCards) throw new BadRequestException($"Tối đa {MaxCards} thẻ. Hãy xóa bớt thẻ cũ.");
        return ToResponse(await repository.AddAsync(user.Id, topic, topic.Length > 0 ? Math.Max(0, request.Day) : 0, front, back, today));
    }

    public async Task<CardReviewResponse> ReviewAsync(long id, ReviewCardRequest request)
    {
        var today = ClientDate.Check(request.Today);
        var card = await repository.FindAsync(user.Id, id) ?? throw new NotFoundException();
        var (box, due, memory) = Spaced.Next(card.Box, card.Memory, request.Correct, today);
        await repository.SaveReviewAsync(user.Id, id, box, due, memory);
        return new CardReviewResponse(box, due);
    }

    public Task DeleteAsync(long id) => repository.DeleteAsync(user.Id, id);

    private CardResponse ToResponse(Card c) =>
        new(c.Id, c.TopicId, catalog.All.FirstOrDefault(t => t.Id == c.TopicId)?.Title ?? "", c.Day, c.Front, c.Back, c.Box, c.Due, c.CreatedAt);
}
