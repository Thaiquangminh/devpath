using DevPath.Api.Application.Auth;
using DevPath.Api.Data.Repository;
using DevPath.Api.Models.Catalog;

namespace DevPath.Api.Application.Learning;

/// <summary>Trạng thái học của người đang đăng nhập.</summary>
public sealed class LearningStateService(ILearningDataRepository repository, ICurrentUser user)
    : ILearningStateService
{
    public async Task<LearningState> GetAsync(Topic topic)
    {
        var (progress, attempts) = await repository.GetAsync(user.Id, topic.Id);
        var passed = attempts.Where(a => a.Passed).Select(a => a.QuizId).ToHashSet();
        return new LearningState(LearningPath.Build(topic, progress, passed), attempts, progress);
    }
}
