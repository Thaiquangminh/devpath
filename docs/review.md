# Known limitations

Last full code review: 25/12/2026. Every bug found then has been fixed and has a test in `backend/tests/` (`DevPath.IntegrationTests/RegressionTests.cs` and neighbouring files) or `frontend/tests/`. This file only lists what was deliberately left.

When you find a bug and do not fix it immediately: add an entry here with a test marked `[KnownBug("code")]`. Once fixed, change `[KnownBug]` to `[Fact]` or `[DbFact]` and remove the entry.

## Required when deploying

- **Behind an HTTPS proxy you must set `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true`.** The server cannot detect a proxy. Without it the cookie lacks the `Secure` flag and everyone counts as one address for the login limit. See [cai-dat.md](cai-dat.md).
- **Registration is open by default.** Close it with `Auth__AllowRegister=false`.

## Accepted

| Item | Impact | If you want to fix it |
|---|---|---|
| Sign-out only removes the browser cookie | A copied cookie still works until it expires or the password changes | Change `session_stamp` on sign-out (signs out every device), or add a sessions table |
| AI quota and wrong-password counts are in memory | A restart resets them; multiple servers count separately | Count in the database |
| Someone can be temporarily locked out by deliberately mistyping their password | No new sign-in for 15 minutes; open sessions are fine | Use a captcha instead of locking |
| Submitting a mock exam and writing wrong answers to review are separate commands | A crash between them keeps the score but loses the review entries | Put them in one transaction |
| Mock exam submitted but connection lost before the reply | The score is saved, but per-question explanations cannot be seen again (TOEIC can) | Save chosen answers and return the earlier result on resubmit |
| Real-time connections (`LiveHub`) are in memory | With several servers, users on one do not get the other's messages instantly (a reload shows them) | Relay through PostgreSQL `LISTEN/NOTIFY` |
| Messages cannot be recalled or deleted and are stored as plain text | A database administrator can read them | Add deletion; end-to-end encryption is a large job |
| No push notifications when the app is closed | Messages notify only while open; reopening shows the unread count | Web Push, or Capacitor push |
| Only the latest 200 comments per lesson are shown | Older ones remain in the database | Pagination |
| Miu's items and daily goals are stored per device | People sharing a device share these options | Move `prefs` to `lib/own.ts` |
| The SQL sandbox has one connection and loses data when you leave the lesson | Locking and two-session exercises must be done locally; labs continuing from an earlier day must rerun its setup | Persist the database in IndexedDB |
| Mock interview content stays in the browser, last session only | Not visible on another device | Add a table for interviews |
| Review does not count toward the Programming daily goal | A review-only day leaves the goal bar at 0 | Count reviews in `StatsService` |

## Not tested

- Real phones and the Capacitor app (including whether the CSP header affects the Capacitor shell).
- Real microphone, speech and AI: tests use fakes only.
- Firefox and Safari: only tried in Chrome.
- Heavy load: not measured with many concurrent users.
