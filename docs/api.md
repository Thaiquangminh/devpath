# API

| Method | Đường dẫn | Việc |
|---|---|---|
| GET | /api/topics | danh sách chủ đề và tiến độ |
| GET | /api/topics/{topic} | lộ trình, trạng thái từng chặng |
| GET | /api/topics/{topic}/days/{n} | nội dung một ngày (403 nếu đang khóa) |
| PUT | /api/topics/{topic}/days/{n}/progress | `{theory?, practice?, note?}` |
| GET | /api/topics/{topic}/quizzes/{id} | đề thi: `week-1`, `big-4`, `final` |
| POST | /api/topics/{topic}/quizzes/{id} | `{attemptNo, answers}`; trả điểm và giải thích |

Luật khóa nằm ở `Path.cs`, cách ra đề ở `Quizzes.cs`.
