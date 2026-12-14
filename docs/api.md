# API

| Method | Đường dẫn | Việc |
|---|---|---|
| GET | /api/topics | danh sách chủ đề và tiến độ |
| GET | /api/topics/{topic} | lộ trình, trạng thái từng chặng |
| GET | /api/topics/{topic}/days/{n} | nội dung một ngày (403 nếu đang khóa) |
| PUT | /api/topics/{topic}/days/{n}/progress | `{theory?, practice?, note?}` |
| GET | /api/topics/{topic}/quizzes/{id} | đề thi: `week-1`, `big-4`, `final` |
| POST | /api/topics/{topic}/quizzes/{id} | `{attemptNo, answers}`; trả điểm và giải thích |
| GET | /api/library | chủ đề đang có trong database |
| POST | /api/library/upload | form `files` (zip hoặc .md/.sql), `topicId` tùy chọn |
| GET | /api/library/{topic}/download | tải chủ đề về dạng zip |
| DELETE | /api/library/{topic} | xóa bài học của chủ đề (giữ tiến độ) |

Hai lệnh ghi của library cần header `X-DevPath: 1`.

Luật khóa nằm ở `Application/Learning/`, cách ra đề ở `Application/Quizzes/`.
