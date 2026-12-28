namespace DevPath.Domain.Catalog;

/// <param name="Quiz">Kho câu của tuần: câu trong quiz.md trước, rồi tới trắc nghiệm của từng ngày.</param>
public record Week(int Number, string Title, string Focus, List<Day> Days, List<Question> Quiz, Exam? Exam);
