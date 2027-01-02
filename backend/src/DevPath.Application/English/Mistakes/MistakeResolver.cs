using DevPath.Application.Abstractions.Content;
using DevPath.Application.English.Response;
using DevPath.Application.English.Test;
using DevPath.Application.English.Toeic;
using DevPath.Domain.English;

namespace DevPath.Application.English.Mistakes;

/// <summary>Dựng lại câu hỏi từ mã đã lưu. Trả null khi nội dung không còn (đã xóa hoặc đổi mã trong content/english).</summary>
public static class MistakeResolver
{
    public static EnglishMistakeResponse? Resolve(IEnglishCatalog catalog, EnglishMistake m)
    {
        var parts = m.Ref.Split(':');
        return m.Source switch
        {
            MistakeSource.Grammar when parts.Length == 2 => Grammar(catalog, m, parts[0], parts[1]),
            MistakeSource.Passage when parts.Length == 2 => Passage(catalog, m, parts[0], parts[1]),
            MistakeSource.Listening when parts.Length == 3 && int.TryParse(parts[1], out var s) && int.TryParse(parts[2], out var t) => Listening(catalog, m, parts[0], s, t),
            MistakeSource.Toeic when parts.Length == 2 && int.TryParse(parts[1], out var num) => Toeic(catalog, m, parts[0], num),
            MistakeSource.Ielts when parts.Length == 3 && int.TryParse(parts[2], out var num) => Ielts(catalog, m, parts[0], parts[1], num),
            _ => null,
        };
    }

    private static EnglishMistakeResponse? Grammar(IEnglishCatalog catalog, EnglishMistake m, string unitId, string id)
    {
        var unit = catalog.Grammar.FirstOrDefault(u => u.Id == unitId);
        if (unit?.Exercises.FirstOrDefault(e => e.Id == id) is not { } e) return null;
        var title = $"Ngữ pháp: {unit.Title}";
        if (e.Type != "choice") return e.Answers is { Count: > 0 } ? Gap(m, title, e.Text, e.Answers, e.Explain) : null;
        return e.Options is { } options && e.Correct >= 0 && e.Correct < options.Count ? Choice(m, title, e.Text, options, e.Correct, e.Explain) : null;
    }

    private static EnglishMistakeResponse? Passage(IEnglishCatalog catalog, EnglishMistake m, string passageId, string id)
    {
        var p = catalog.Passages.FirstOrDefault(x => x.Id == passageId);
        return p?.Questions.FirstOrDefault(x => x.Id == id) is { } q
            ? Choice(m, $"Bài đọc: {p.Title}", q.Text, q.Options, q.Correct, q.Explain) with { Passage = p.Text } : null;
    }

    /// <summary>Lúc thi là chọn từ còn thiếu; lúc ôn thì nghe rồi gõ, để không nhớ vị trí đáp án.</summary>
    private static EnglishMistakeResponse? Listening(IEnglishCatalog catalog, EnglishMistake m, string setId, int sentence, int token)
    {
        var set = catalog.Dictation.FirstOrDefault(x => x.Id == setId);
        if (set is null || sentence < 0 || sentence >= set.Sentences.Count) return null;
        var text = set.Sentences[sentence];
        return EnglishTestBuilder.Hide(text, token) is { } hidden
            ? Gap(m, $"Nghe: {set.Title}", $"Nghe rồi gõ từ còn thiếu: {hidden.Gapped}", [hidden.Word], $"Câu đầy đủ: “{text}”") with { Audio = text } : null;
    }

    private static EnglishMistakeResponse? Toeic(IEnglishCatalog catalog, EnglishMistake m, string testId, int num)
    {
        var test = catalog.Toeic.FirstOrDefault(t => t.Id == testId);
        var group = test?.Groups.FirstOrDefault(g => g.Questions.Any(q => q.Num == num));
        if (group is null) return null;
        var q = group.Questions.First(x => x.Num == num);
        return Choice(m, $"{test!.Title}, câu {num} (Part {group.Part})", q.Text ?? "", q.Options, q.Answer, q.Explain)
            with { Toeic = ToeicService.ToResponse(group with { Questions = [q] }) };
    }

    private static EnglishMistakeResponse? Ielts(IEnglishCatalog catalog, EnglishMistake m, string testId, string passageId, int num)
    {
        var test = catalog.Ielts.FirstOrDefault(t => t.Id == testId);
        var passage = test?.Reading.FirstOrDefault(p => p.Id == passageId);
        foreach (var group in passage?.Groups ?? [])
        {
            if (group.Questions.FirstOrDefault(x => x.Num == num) is not { } q) continue;
            var title = $"{test!.Title}, Reading: {passage!.Title}";
            var text = $"{group.Instruction}\n{q.Text}";
            var answer = (q.Options ?? group.Options) is { } options
                ? Choice(m, title, text, options, options.IndexOf(q.Accept[0]), q.Explain)
                : Gap(m, title, text, q.Accept, q.Explain);
            return answer with { Passage = string.Join("\n\n", passage.Paragraphs) };
        }
        return null;
    }

    private static EnglishMistakeResponse Choice(EnglishMistake m, string title, string text, List<string> options, int correct, string explain) =>
        new(m.Source, m.Ref, "choice", title, text, options, correct, null, explain, m.WrongCount, m.LastCorrect, m.Due);

    private static EnglishMistakeResponse Gap(EnglishMistake m, string title, string text, List<string> answers, string explain) =>
        new(m.Source, m.Ref, "gap", title, text, null, null, answers, explain, m.WrongCount, m.LastCorrect, m.Due);
}
