# API

## Quy ước chung

- Gốc: `/api`, dữ liệu JSON (upload dùng `multipart/form-data`). Đăng nhập bằng cookie `devpath`.
- Lệnh ghi cần header `X-DevPath: 1`.
- Lỗi trả dạng ProblemDetails `{status, title, detail}`; `detail` là câu tiếng Việt để hiện cho người dùng.

| Mã | Khi nào |
|---|---|
| 400 | dữ liệu sai, hoặc thiếu header `X-DevPath` |
| 401 | chưa đăng nhập, hoặc sai mật khẩu khi đăng nhập |
| 403 | bài đang khóa, việc chỉ quản trị viên được làm, hoặc đăng ký đang tắt |
| 404 | không có |
| 409 | trùng tên đăng nhập, hoặc đề đã nộp rồi |
| 429 | quá 20 lần đăng nhập/đăng ký mỗi phút từ một địa chỉ, sai mật khẩu 10 lần trong 15 phút với một tên, hoặc hết lượt hỏi AI (của mình trong giờ, hoặc của cả server trong ngày) |
| 502, 503 | dịch vụ AI lỗi; chưa cấu hình khóa AI |

Gọi thử bằng curl:

    curl -c jar -H 'X-DevPath: 1' -H 'Content-Type: application/json' \
      -d '{"username":"ten","password":"mat-khau","remember":true}' http://localhost:5080/api/auth/login
    curl -b jar http://localhost:5080/api/topics

## Lập trình, tài khoản và dữ liệu chung

| Method | Đường dẫn | Việc |
|---|---|---|
| GET | /api/auth/me | `{user, hasUsers, canRegister}`; `user` là null nếu chưa đăng nhập; `canRegister` là false khi quản trị viên tắt đăng ký |
| POST | /api/auth/register | `{username, displayName, password}`; đăng ký xong là đăng nhập; 403 khi đăng ký đang tắt (`Auth:AllowRegister`) |
| POST | /api/auth/login | `{username, password, remember}` |
| POST | /api/auth/logout | |
| PUT | /api/auth/profile | `{displayName}` |
| PUT | /api/auth/password | `{current, next}`; đăng xuất các phiên khác, phiên này giữ nguyên lựa chọn "ghi nhớ" |
| DELETE | /api/auth/account | `{password}`; xóa tài khoản và mọi dữ liệu học của nó |
| GET | /api/leaderboard?offset= | xếp hạng mọi tài khoản theo số việc 7 ngày qua |
| GET | /api/topics | danh sách chủ đề và tiến độ |
| GET | /api/topics/{topic} | lộ trình, trạng thái từng chặng |
| GET | /api/topics/{topic}/days/{n} | nội dung một ngày (403 nếu đang khóa) |
| PUT | /api/topics/{topic}/days/{n}/progress | `{theory?, practice?, note?, bookmarked?}` |
| GET | /api/topics/{topic}/quizzes/{id} | đề thi: `week-1`, `big-4`, `final` |
| POST | /api/topics/{topic}/quizzes/{id} | `{attemptNo, answers}`; trả điểm và giải thích; 409 khi đề đã nộp (tải lại để lấy đề mới) |
| GET | /api/topics/{topic}/review | câu hỏi để ôn (tuần đã học xong hoặc đã thi), kèm đáp án, số lần sai, hộp nhớ và ngày đến hạn |
| POST | /api/topics/{topic}/review/{questionId} | `{correct, today}`: ghi kết quả ôn một câu; trả `{box, due}` (hộp nhớ và ngày ôn lần sau) |
| GET | /api/review/summary?today= | số câu cần ôn hôm nay (đến hạn, câu mới) ở từng chủ đề |
| GET | /api/topics/{topic}/days/{n}/comments | 200 bình luận mới nhất dưới bài (403 nếu bài đang khóa) |
| POST | /api/topics/{topic}/days/{n}/comments | `{body}` (1–2000 ký tự) |
| DELETE | /api/comments/{id} | người viết hoặc quản trị viên |
| DELETE | /api/topics/{topic}/progress | xóa tiến độ, lần thi, nhật ký của chủ đề (giữ bài học) |
| GET | /api/search?q= | tìm trong mọi bài, không phân biệt dấu; bài đang khóa có `locked: true` |
| GET | /api/stats?offset= | chuỗi ngày học, lịch học, điểm test, huy hiệu, tốc độ học và ngày dự kiến xong từng chủ đề; `offset` = `Date.getTimezoneOffset()` |
| GET | /api/notes | các bài có ghi chú hoặc được đánh dấu |
| GET | /api/cards?today= | thẻ ghi nhớ của tôi (kèm số thẻ đến hạn) |
| GET | /api/cards/summary?today= | `{due, total}` |
| POST | /api/cards | `{topicId, day, front, back, today}` (mặt trước ≤ 500, mặt sau ≤ 2000 ký tự, tối đa 2000 thẻ) |
| POST | /api/cards/{id}/review | `{correct, today}`: ôn một thẻ theo lịch ngắt quãng; trả `{box, due}` |
| DELETE | /api/cards/{id} | xóa thẻ |
| GET | /api/highlights | mọi đoạn đã tô, kèm tên chủ đề và bài |
| GET/POST | /api/topics/{topic}/days/{n}/highlights | đọc/thêm đoạn tô: `{quote, occurrence, color}`; màu `yellow, green, blue, pink`; `occurrence` là lần xuất hiện thứ mấy của đoạn chữ trong bài (từ 0) |
| DELETE | /api/highlights/{id} | bỏ tô |
| GET | /api/topics/{topic}/mock | các tuần đã học xong có thể thi thử, kèm lịch sử các lần thi thử |
| POST | /api/topics/{topic}/mock/start | `{weeks, count}`: tạo đề ngẫu nhiên (5–60 câu), trả `{seed, minutes, questions}`; chỉ lấy câu của tuần đã học xong |
| POST | /api/topics/{topic}/mock/submit | `{seed, weeks, count, answers, seconds, today}`: dựng lại đề từ `seed`, chấm, trả điểm tổng và theo tuần; câu sai vào lịch ôn; nộp lại cùng `seed` trả 409 |
| GET | /api/mistakes | mọi câu từng sai ở mọi chủ đề (đang sai và sai nhiều lần đứng trước); ôn lại đúng thì câu hết "đang sai" (`stillWrong`) |
| GET | /api/ai/status | `{enabled, model}`; `enabled=false` khi server chưa có khóa Anthropic hoặc Gemini |
| POST | /api/ai/ask | `{topicId, day, selection, mode, question}`; `mode` = `simpler, example, explain, custom`; trả `{answer}` (Markdown) |
| POST | /api/ai/grade | `{topicId, day, answer}`: chấm bài tự luận so với đáp án mẫu; trả `{score, verdict, good[], missing[], advice}` |
| POST | /api/ai/card | `{topicId, day, selection}`: soạn thẻ; trả `{front, back}` (chưa lưu) |
| GET | /api/backup | tải file JSON chứa dữ liệu học (không gồm bài học, bình luận, tài khoản) |
| POST | /api/backup | khôi phục từ file đó (thay dữ liệu của các mục có trong file); file sai thì trả 400 và không đổi gì |
| GET | /api/library | chủ đề đang có trong database |
| POST | /api/library/upload | form `files` (zip hoặc .md/.sql), `topicId` tùy chọn |
| GET | /api/library/{topic}/download | tải chủ đề về (`.zip`, hoặc `.md` nếu upload bằng một file); chỉ quản trị viên, vì file có đáp án test |
| DELETE | /api/library/{topic} | xóa bài học của chủ đề (giữ tiến độ) |

Mọi API trừ `/api/auth/me`, `register`, `login`, `logout` cần đăng nhập (cookie `devpath`), nếu không trả 401. Dữ liệu học (tiến độ, ghi chú, lần thi, nhật ký, sao lưu) là của người đang đăng nhập. Upload, tải về và xóa bài học chỉ dành cho quản trị viên (403 với người khác).

Mọi lệnh ghi (không phải GET) cần header `X-DevPath: 1` để chống CSRF (`RequireAppHeaderAttribute`, đăng ký cho mọi controller).

Bảng `activity` ghi lại mỗi phần lý thuyết/thực hành lần đầu tick xong (bỏ tick rồi tick lại không tính thêm) và mỗi lần nộp test; thống kê và chuỗi ngày học tính từ bảng này.

Luật khóa nằm ở `Application/Learning/`, cách ra đề ở `Application/Quizzes/`.

Ôn tập ngắt quãng (`Application/Quizzes/Spaced.cs`): đúng thì lên hộp, lần ôn sau cách 1, 2, 4, 7, 15, 30, 60 ngày; sai thì về hộp đầu và đến hạn ngay. Ngày "hôm nay" do trình duyệt gửi (giờ máy người dùng), server chỉ nhận lệch tối đa một ngày so với UTC.

Trợ lý Claude (`Application/Ai/`): server gọi `POST /v1/messages` của Anthropic bằng khóa trong cấu hình `Anthropic` (`ApiKey`, `Model`, `BaseUrl`, `PerHour`, `PerDay`); không có khóa Anthropic mà có khóa Gemini thì gọi Gemini. Chỉ dùng được cho bài đã mở khóa; đoạn chọn tối đa 2500 ký tự, câu hỏi 500, bài làm 6000. Nội dung bài và bài làm được đặt trong thẻ riêng và mô hình được dặn coi là dữ liệu, không làm theo lệnh nằm trong đó. Không có khóa thì trả 503; quá 60 lượt mỗi giờ mỗi người, hoặc 500 lượt mỗi ngày tính chung cả server, thì trả 429; Anthropic lỗi thì 502.

Thi thử (`Application/Mock/`): đề dựng từ `seed` (xáo câu và đáp án theo `Random(seed)`), nên server không lưu đề; mỗi `(user, topic, seed)` chỉ nộp được một lần. Câu sai ghi vào `review_cards` ở hộp 0 đến hạn hôm nay, nên cũng hiện ở `/api/mistakes`.

Sao lưu (`/api/backup`) gồm `progress`, `attempts`, `activity`, `cards`, `highlights`, lịch ôn câu hỏi (`reviewCards`), thi thử (`mockAttempts`) và phần tiếng Anh (`vocab`, `englishLog`, `englishTests`, `toeic`); file sao lưu cũ thiếu mục nào thì khi khôi phục giữ nguyên dữ liệu của mục đó.

## Tiếng Anh (`/api/english`)

| Method | Đường dẫn | Ghi chú |
|---|---|---|
| GET | /api/english/summary?today=&offset= | số từ, từ đến hạn, chuỗi ngày, lượt luyện hôm nay, điểm đọc trung bình (`offset` = Date.getTimezoneOffset, phút) |
| GET | /api/english/progress?today=&offset= | trang tiến bộ: chuỗi ngày, số ngày học, lịch học theo ngày, điểm 6 kỹ năng (trung bình 10 lần gần nhất), thống kê từ (mới, đang học, đã thuộc, thêm mỗi tuần), điểm 20 lần thi gần nhất, số lượt theo loại |
| POST | /api/english/log | ghi bài kiểm tra từ vựng chấm ở trình duyệt `{kind:"vocab-quiz",score}` |
| GET | /api/english/vocab?today= | từ của tôi |
| POST | /api/english/vocab | thêm từ `{word,pos,meaning,example,source,today}`; trùng từ trả 204 |
| POST | /api/english/vocab/{id}/review | `{correct,today}` xếp lịch ôn (hộp Leitner như thẻ ghi nhớ) |
| DELETE | /api/english/vocab/{id} | xóa từ |
| GET | /api/english/decks, /decks/{id} | bộ từ có sẵn (`content/english/vocab.json`) |
| POST | /api/english/decks/{id}/add | thêm cả bộ, trả số từ mới thêm |
| GET | /api/english/passages, /passages/{id} | bài đọc (`content/english/reading.json`) |
| POST | /api/english/passages/{id}/answers | chấm câu hỏi đọc hiểu `{answers:{id:index}}` |
| POST | /api/english/passages/{id}/read | ghi điểm đọc to `{accuracy,seconds}` (trình duyệt tính) |
| GET | /api/english/grammar, /grammar/{id} | chủ điểm ngữ pháp (`grammar.json`); bài tập không kèm đáp án |
| POST | /api/english/grammar/{id}/answers | `{answers:{id:"2" hoặc "chữ đã gõ"}}` → đúng/sai từng câu, đáp án, giải thích |
| GET | /api/english/dictation, /dictation/{id} | bộ câu nghe chép và nói theo (`dictation.json`) |
| POST | /api/english/dictation/{id}/log | `{mode:"dictation"|"shadowing",score}` (trình duyệt chấm) |
| POST | /api/english/test/start | đề thi thử mới: `{seed,minutes,parts:[{kind,title,passage,questions:[{id,text,options,audio}]}]}` |
| POST | /api/english/test/submit | `{seed,answers:{id:index},seconds}` → điểm từng phần, đáp án, giải thích; nộp lại cùng seed trả 409 |
| GET | /api/english/test/history | 30 lần thi gần nhất |
| GET | /api/english/scenarios | tình huống hội thoại |
| POST | /api/english/define | Claude giải nghĩa một từ theo ngữ cảnh `{word,context}` |
| POST | /api/english/chat | một lượt hội thoại `{scenario,history}`; trả `reply`, `vi`, `corrections`, `tip`. Lịch sử do trình duyệt giữ (tối đa 16 lượt) |
| POST | /api/english/chat/report | tổng kết buổi nói `{scenario,history}` (cần ít nhất 2 lượt của người học) → điểm trôi chảy, ngữ pháp, từ vựng (1–10), nhận xét, từ nên học |

Đề thi thử dựng lại từ seed bằng `EnglishTestBuilder` (8 câu từ vựng, 8 ngữ pháp, 1 bài đọc, 4 câu nghe chọn từ còn thiếu) nên server không lưu đề; điểm từng phần lưu ở bảng `english_tests`. Phần nghe gửi kèm câu gốc (`audio`) để trình duyệt đọc to.

Nhận giọng và đọc to dùng Web Speech API của trình duyệt (`frontend/src/lib/voice.ts`), không qua server. Cần Chrome, Edge hoặc Safari; Firefox chỉ đọc và gõ được. WebView iOS của Capacitor không có nhận giọng, nên dùng bản PWA trong Safari khi cần luyện nói. `define`, `chat` và `chat/report` dùng chung khóa và giới hạn lượt của trợ lý Claude.

## TOEIC

| Phương thức | Đường dẫn | Mô tả |
|---|---|---|
| GET | `/api/english/toeic` | Danh sách đề kèm điểm cao nhất (thang 990, ước tính) |
| GET | `/api/english/toeic/{id}?mode=full\|listening\|reading\|part1..part7` | Đề theo chế độ, không có đáp án; phần nghe có lời thoại để trình duyệt đọc |
| POST | `/api/english/toeic/{id}/submit` | `{ mode, token, answers: {"số câu": chỉ số}, seconds }`; nộp lại cùng token trả kết quả cũ |
| GET | `/api/english/toeic/history` | 50 lần làm gần nhất |
| GET | `/api/english/toeic/attempts/{id}` | Kết quả một lần làm, có đáp án và giải thích |

Đề nằm ở `content/english/toeic/*.json` (mỗi file một đề 200 câu). Bảng `toeic_attempts` có trong sao lưu.
