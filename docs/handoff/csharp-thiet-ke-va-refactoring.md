# csharp-thiet-ke-va-refactoring: new course

- Done: all 4 weeks (16 days, 4 weekly quizzes, final exam). 14 questions per day, 16 per weekly quiz, 288 in total.
- Verified: the C# samples marked as the lesson's main code were compiled and run on .NET 8 (day 15 also uses Microsoft.CodeAnalysis.CSharp 4.11.0); printed outputs in the lessons come from those runs. `BannedSymbols.txt` (RS0030) and `[Obsolete(DiagnosticId)]` were checked with a separate build. Content loader check: 0 errors.
- Not run: short inline fragments in prose, the day 16 part 1 review snippet as a whole (its timer and `try/catch` behaviour was checked with a fake handler), and exercises that ask the learner to use their own project.
- Case studies ("Tình huống thực tế") are illustrative; their figures are not measurements.
- Timing figures (day 4 reflection, day 8 exceptions) vary between machines; the text gives orders of magnitude.
- Not checked: how the lessons look in the browser.
- Related lessons kept separate: system-level strangler fig is in `ddd-modular-monolith` day 14, review etiquette is in `design-doc-va-dan-dat-ky-thuat` day 4.

## Independent review (2027-01-02, second session)

Read all 288 questions and the theory and exercises of all 16 days. No wrong correct answers found.

Fixed (the first two change a question title, so their ids change):
- Week 2 day 7, question 12: the premise contradicted the lesson (with Development checks on, the captive dependency fails at dev startup). The title now says the dev machine runs under another environment name.
- Week 3 day 12, question 8: "hàm tạo" could mean a constructor, and `Lazy<T>` does not cache exceptions without a factory. Title and theory now say a factory is passed in.
- Week 4 day 16, answer: one of the three suggested mutants is unreachable while the exercise requires all three to be detected; added a reachable replacement.

Reviewed by reading only; the code samples were not rerun. Content loader: 288 questions, 0 errors.
