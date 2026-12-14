using DevPath.Api.Models.Catalog;

namespace DevPath.Api.Application.Learning;

public interface ILearningStateService
{
    Task<LearningState> GetAsync(Topic topic);
}
