namespace DevPath.Api.Models.Catalog;

public record Week(int Number, string Title, string Focus, List<Day> Days, List<Question> Quiz, Exam? Exam);
