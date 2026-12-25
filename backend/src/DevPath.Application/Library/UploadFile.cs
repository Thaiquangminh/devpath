namespace DevPath.Application.Library;

/// <summary>Một file người dùng gửi lên, không phụ thuộc cách nó tới (form HTTP, test…).</summary>
public sealed record UploadFile(string FileName, Func<Stream> Open);
