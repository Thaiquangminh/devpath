namespace DevPath.Api.Models.Catalog;

public record Question(string Id, string Text, List<string> Options, int Correct, string Explain);
