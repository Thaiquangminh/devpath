namespace DevPath.Domain.Catalog;

/// <param name="Quiz">Trắc nghiệm riêng của ngày, có cả đáp án đúng: đừng gửi thẳng cho trình duyệt.</param>
public record Day(int Number, string Title, string Goal, string Output, string Theory, string Exercise, string Answer, List<Lab> Labs, List<Question> Quiz);
