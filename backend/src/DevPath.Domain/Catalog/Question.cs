namespace DevPath.Domain.Catalog;

public record Question(string Id, string Text, List<string> Options, int Correct, string Explain);
