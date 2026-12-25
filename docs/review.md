# Giới hạn đã biết

Lần xem lại toàn bộ code gần nhất: 25/12/2026. Mọi lỗi tìm được trong lần đó đã sửa và có test ở `backend/tests/` (`DevPath.IntegrationTests/RegressionTests.cs` và các file bên cạnh) hoặc `frontend/tests/`. File này chỉ còn các điểm chủ động để lại.

Tìm ra lỗi mới mà chưa sửa ngay: thêm mục ở đây, kèm test gắn `[KnownBug("mã")]`. Sửa xong thì đổi `[KnownBug]` thành `[Fact]` hoặc `[DbFact]` và xóa mục.

## Cần làm khi đưa lên mạng

- **Đứng sau proxy HTTPS phải đặt `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true`.** Server không tự biết có proxy. Thiếu biến này thì cookie không có cờ `Secure` và mọi người bị tính chung một địa chỉ khi giới hạn đăng nhập. Xem [cai-dat.md](cai-dat.md).
- **Đăng ký mặc định mở.** Đóng bằng `Auth__AllowRegister=false`.

## Chấp nhận được

| Điểm | Ảnh hưởng | Nếu muốn sửa |
|---|---|---|
| Đăng xuất chỉ xóa cookie ở trình duyệt | Cookie đã bị chép ra ngoài vẫn dùng được tới khi hết hạn hoặc đổi mật khẩu | Đổi `session_stamp` khi đăng xuất (mọi thiết bị cùng bị đăng xuất), hoặc thêm bảng phiên |
| Hạn mức AI và số lần sai mật khẩu đếm trong bộ nhớ | Khởi động lại là đếm từ đầu; chạy nhiều server thì mỗi server đếm riêng | Đếm trong database |
| Có thể khóa tạm người khác bằng cách cố tình gõ sai mật khẩu của họ | Không đăng nhập mới được trong 15 phút; phiên đang mở không sao | Thêm captcha thay cho khóa |
| Nộp thi thử và ghi câu sai vào lịch ôn là hai lệnh riêng | Server sập đúng giữa hai lệnh thì có điểm nhưng câu sai không vào lịch ôn | Gộp vào một transaction |
| Thi thử đã nộp nhưng mất mạng lúc chờ trả lời | Điểm được lưu, nhưng không xem lại được giải thích từng câu (TOEIC thì xem lại được) | Lưu đáp án đã chọn, trả lại kết quả cũ khi nộp trùng |
| Kết nối thời gian thực (`LiveHub`) giữ trong bộ nhớ | Chạy nhiều server thì người ở server này không nhận ngay tin từ server kia (tải lại trang vẫn thấy) | Chuyển tin qua `LISTEN/NOTIFY` của PostgreSQL |
| Tin nhắn không thu hồi hay xóa được, và lưu dạng thường trong database | Người quản lý database đọc được tin | Thêm lệnh xóa; mã hóa đầu cuối là việc lớn |
| Không có thông báo đẩy khi đã đóng app | Tin nhắn chỉ báo khi app đang mở; mở lại thì thấy số tin chưa đọc | Web Push, hoặc push của Capacitor |
| Bình luận chỉ hiện 200 cái mới nhất mỗi bài | Bình luận cũ hơn vẫn còn trong database | Phân trang |
| Phụ kiện của Miu và mục tiêu hằng ngày lưu theo máy | Hai người chung máy dùng chung các tùy chọn này | Chuyển `prefs` sang `lib/own.ts` |
| Khung SQL chỉ có một kết nối và dữ liệu mất khi rời bài | Bài về khóa và hai phiên phải làm trên máy; lab nối tiếp ngày trước phải chạy lại phần chuẩn bị của ngày đó | Lưu database vào IndexedDB |
| Nội dung phỏng vấn thử chỉ nằm trên trình duyệt, giữ một buổi gần nhất | Đổi máy thì không xem lại được | Thêm bảng lưu buổi phỏng vấn |
| Ôn tập không tính vào mục tiêu hằng ngày của môn Lập trình | Ngày chỉ ôn thì thanh mục tiêu vẫn 0 | Tính cả lượt ôn trong `StatsService` |

## Chưa kiểm thử

- Điện thoại thật và app Capacitor (kể cả việc header CSP có ảnh hưởng tới vỏ Capacitor hay không).
- Micro, giọng đọc thật và AI thật: test chỉ dùng bản giả lập.
- Firefox và Safari: mới chạy thử bằng Chrome.
- Tải nặng: chưa đo với nhiều người dùng cùng lúc.
