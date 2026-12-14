using DevPath.Api.Data.Repository;
using DevPath.Api.Models.Catalog;

namespace DevPath.Api.Application.Learning;

public sealed class LearningStateService(ILearningDataRepository repository)
    : ILearningStateService
{
    public async Task<LearningState> GetAsync(Topic topic)
    {
        var (progress, attempts) = await repository.GetAsync(topic.Id);
        var passed = attempts.Where(a => a.Passed).Select(a => a.QuizId).ToHashSet();
        return new LearningState(LearningPath.Build(topic, progress, passed), attempts, progress);
    }
}
