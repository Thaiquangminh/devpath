namespace DevPath.Domain.Catalog;

public record Topic(string Id, string Title, string Description, int Order, string Status, List<Week> Weeks);
