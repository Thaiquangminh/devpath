using DevPath.Api.Models.Catalog;

namespace DevPath.Api.Models.Learning;

public record ShuffledQuestion(Question Source, List<string> Options, int Correct);
