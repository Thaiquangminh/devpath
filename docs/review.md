# Giới hạn đã biết

Lần xem lại toàn bộ code gần nhất: 25/12/2026. Mọi lỗi tìm được trong lần đó đã sửa và có test ở `backend/DevPath.Tests` (`Integration/RegressionTests.cs` và các file bên cạnh) hoặc `frontend/tests/`. File này chỉ còn các điểm chủ động để lại.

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
| Bình luận chỉ hiện 200 cái mới nhất mỗi bài | Bình luận cũ hơn vẫn còn trong database | Phân trang |
| Phụ kiện của Miu và mục tiêu hằng ngày lưu theo máy | Hai người chung máy dùng chung các tùy chọn này | Chuyển `prefs` sang `lib/own.ts` |

## Chưa kiểm thử

- Điện thoại thật và app Capacitor (kể cả việc header CSP có ảnh hưởng tới vỏ Capacitor hay không).
- Micro, giọng đọc thật và AI thật: test chỉ dùng bản giả lập.
- Firefox và Safari: mới chạy thử bằng Chrome.
- Tải nặng: chưa đo với nhiều người dùng cùng lúc.
