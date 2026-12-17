# API

| Method | Đường dẫn | Việc |
|---|---|---|
| GET | /api/auth/me | `{user, hasUsers}`; `user` là null nếu chưa đăng nhập |
| POST | /api/auth/register | `{username, displayName, password}`; đăng ký xong là đăng nhập |
| POST | /api/auth/login | `{username, password, remember}` |
| POST | /api/auth/logout | |
| PUT | /api/auth/profile | `{displayName}` |
| PUT | /api/auth/password | `{current, next}`; đăng xuất các phiên khác |
| DELETE | /api/auth/account | `{password}`; xóa tài khoản và mọi dữ liệu học của nó |
| GET | /api/leaderboard?offset= | xếp hạng mọi tài khoản theo số việc 7 ngày qua |
| GET | /api/topics | danh sách chủ đề và tiến độ |
| GET | /api/topics/{topic} | lộ trình, trạng thái từng chặng |
| GET | /api/topics/{topic}/days/{n} | nội dung một ngày (403 nếu đang khóa) |
| PUT | /api/topics/{topic}/days/{n}/progress | `{theory?, practice?, note?, bookmarked?}` |
| GET | /api/topics/{topic}/quizzes/{id} | đề thi: `week-1`, `big-4`, `final` |
| POST | /api/topics/{topic}/quizzes/{id} | `{attemptNo, answers}`; trả điểm và giải thích |
| GET | /api/topics/{topic}/review | câu hỏi để ôn (tuần đã học xong hoặc đã thi), kèm đáp án, số lần sai, hộp nhớ và ngày đến hạn |
| POST | /api/topics/{topic}/review/{questionId} | `{correct, today}`: ghi kết quả ôn một câu; trả `{box, due}` (hộp nhớ và ngày ôn lần sau) |
| GET | /api/review/summary?today= | số câu cần ôn hôm nay (đến hạn, câu mới) ở từng chủ đề |
| GET | /api/topics/{topic}/days/{n}/comments | thảo luận dưới bài (403 nếu bài đang khóa) |
| POST | /api/topics/{topic}/days/{n}/comments | `{body}` (1–2000 ký tự) |
| DELETE | /api/comments/{id} | người viết hoặc quản trị viên |
| DELETE | /api/topics/{topic}/progress | xóa tiến độ, lần thi, nhật ký của chủ đề (giữ bài học) |
| GET | /api/search?q= | tìm trong mọi bài, không phân biệt dấu; bài đang khóa có `locked: true` |
| GET | /api/stats?offset= | chuỗi ngày học, lịch học, điểm test, huy hiệu, tốc độ học và ngày dự kiến xong từng chủ đề; `offset` = `Date.getTimezoneOffset()` |
| GET | /api/notes | các bài có ghi chú hoặc được đánh dấu |
| GET | /api/backup | tải file JSON chứa toàn bộ dữ liệu học |
| POST | /api/backup | khôi phục từ file đó (thay toàn bộ dữ liệu học) |
| GET | /api/library | chủ đề đang có trong database |
| POST | /api/library/upload | form `files` (zip hoặc .md/.sql), `topicId` tùy chọn |
| GET | /api/library/{topic}/download | tải chủ đề về dạng zip |
| DELETE | /api/library/{topic} | xóa bài học của chủ đề (giữ tiến độ) |

Mọi API trừ `/api/auth/me`, `register`, `login`, `logout` cần đăng nhập (cookie `devpath`), nếu không trả 401. Dữ liệu học (tiến độ, ghi chú, lần thi, nhật ký, sao lưu) là của người đang đăng nhập. Upload và xóa bài học chỉ dành cho quản trị viên (403 với người khác).

Mọi lệnh ghi (không phải GET) cần header `X-DevPath: 1` để chống CSRF (`RequireAppHeaderAttribute`, đăng ký cho mọi controller).

Bảng `activity` ghi lại mỗi lần tick xong lý thuyết/thực hành và mỗi lần nộp test; thống kê và chuỗi ngày học tính từ bảng này.

Luật khóa nằm ở `Application/Learning/`, cách ra đề ở `Application/Quizzes/`.

Ôn tập ngắt quãng (`Application/Quizzes/Spaced.cs`): đúng thì lên hộp, lần ôn sau cách 1, 2, 4, 7, 15, 30, 60 ngày; sai thì về hộp đầu và đến hạn ngay. Ngày "hôm nay" do trình duyệt gửi (giờ máy người dùng), server chỉ nhận lệch tối đa một ngày so với UTC.
