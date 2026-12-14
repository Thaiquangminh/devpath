using DevPath.Api.Data.Repository;
using DevPath.Api.Models.Catalog;

namespace DevPath.Api.Application.Learning;

public sealed class LearningStateService(IProgressRepository progressRepository, IQuizAttemptRepository attemptRepository)
    : ILearningStateService
{
    public async Task<LearningState> GetAsync(Topic topic)
    {
        var progress = await progressRepository.GetAsync(topic.Id);
        var attempts = await attemptRepository.GetAsync(topic.Id);
        var passed = attempts.Where(a => a.Passed).Select(a => a.QuizId).ToHashSet();
        return new LearningState(LearningPath.Build(topic, progress, passed), attempts, progress);
    }
}
