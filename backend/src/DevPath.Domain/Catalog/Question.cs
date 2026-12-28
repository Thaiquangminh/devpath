namespace DevPath.Domain.Catalog;

/// <param name="Body">Phần thêm dưới câu hỏi (Markdown): đoạn code, bảng số liệu, tình huống. Trống nếu câu chỉ có một dòng.</param>
public record Question(string Id, string Text, List<string> Options, int Correct, string Explain, string Body = "");
