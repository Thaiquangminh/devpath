# Handoff: course `kiem-thu-phan-mem` (order 17)

## Done
- 4 weeks, 16 days (001-016), each with theory, exercise, answer and 14 quiz questions.
- 4 weekly quizzes (16 questions each) and an open-question final exam (14 questions).
- Theory is 1,800-1,920 words per day.

## Checks run
- Content loader (e2e copy, this course only): 288 questions, 0 errors.
- In a scratch solution on .NET SDK 10 targeting net8.0: the Shop unit and integration tests (Testcontainers PostgreSQL, Respawn, WireMock.Net), the concurrent payment test (5 charges before the claim fix, 1 after), Pact consumer and provider (pass and deliberate failure), property tests, coverage, Stryker, k6 closed and open runs, BenchmarkDotNet, the WireMock scenario and timeout snippets, the OpenAPI schema test, the flaky-test loop (8 of 20 red), the characterization output, the fake auth handler, the retry loop and the `Fee` refactor.

## Not checked by running
- Smaller fragments: Stryker config JSON, `xunit.runner.json`, CouponCodes, gate-test variants, architecture namespace-rule and reference-check snippets, the `Renewal` snippet, some TheoryData examples, `ConfigureTestServices` and `UseEnvironment` lines, the `catch (TaskCanceledException ...) when` filter.
- Stated outcomes of some exercises that were reasoned, not run (for example 409 after removing the `finally` block on day 11, the expected k6 trends on day 13).
- Mentioned tools that were not run: `dotnet-counters`, `dotnet-trace`, Playwright, Pact Broker, `--blame-hang-timeout`.
- Mutation scores on day 7 varied between runs when random property tests were included.

## Independent review (2027-01-02, second session)

Read all 288 questions and the theory and exercises of all 16 days. No wrong or double correct answers found. No answer or title changed.

Fixed:
- Day 3: the NSubstitute capture snippet used `default` for the token argument, so it captured 0 with a real `Guid`; now uses `Arg.Any`.
- Day 6: the "better tier never pays more" property was false with a coupon; replaced by a Gold-without-coupon property, and the surrounding text updated.
- Day 7: duplicate heading renamed.
- Day 9, answer 4: an unregistered `Checkout` gives 400 "Implicit body inferred" in minimal APIs, not a `ValidateOnBuild` startup failure.

Checked by running: the day 3 capture, the day 6 properties, the day 9 DI behaviour, content loader (288 questions, 0 errors). Other samples were reviewed by reading only.
