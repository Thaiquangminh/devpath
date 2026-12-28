using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Application.Auth;
using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Learning;

/// <summary>Trạng thái học của người đang đăng nhập.</summary>
public sealed class LearningStateService(ILearningDataRepository repository, ITopicCatalog catalog, ICurrentUser user)
    : ILearningStateService
{
    public async Task<LearningState> GetAsync(Topic topic) =>
        Build(topic, (await repository.GetAsync(user.Id, topic.Id)).GetValueOrDefault(topic.Id));

    public async Task<Dictionary<string, LearningState>> GetAllAsync()
    {
        var data = await repository.GetAsync(user.Id);
        return catalog.All.Where(t => t.Status == "ready").ToDictionary(t => t.Id, t => Build(t, data.GetValueOrDefault(t.Id)));
    }

    private LearningState Build(Topic topic, LearningData? data)
    {
        var (progress, attempts) = data ?? new LearningData(new(), []);
        var passed = attempts.Where(a => a.Passed).Select(a => a.QuizId).ToHashSet();
        return new LearningState(LearningPath.Build(topic, progress, passed, openAll: user.IsAdmin), attempts, progress);
    }
}
