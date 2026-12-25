namespace DevPath.Domain.Catalog;

public record Day(int Number, string Title, string Goal, string Output, string Theory, string Exercise, string Answer, List<Lab> Labs);
