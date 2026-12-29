---
title: Bài test lớn: đánh giá bảo mật một ứng dụng
---

<!-- exercise -->
Thời gian 2 giờ. Làm trên **ứng dụng của bạn** hoặc Juice Shop chạy trên máy bạn.
1. Mô hình mối đe dọa cho luồng "đăng nhập → đặt hàng → thanh toán": sơ đồ, STRIDE, 5 rủi ro lớn nhất.
2. Tìm ít nhất 4 lỗ hổng thuộc 4 loại khác nhau. Mỗi lỗi: bước tái hiện, ảnh hưởng, mức độ, cách sửa.
3. Xem lại đoạn mã sau và nêu mọi vấn đề:

```text
app.MapPost("/login", async (string email, string password, Db db) => {
    var u = await db.Users.FromSqlRaw($"SELECT * FROM users WHERE email = '{email}'").FirstOrDefaultAsync();
    if (u == null) return Results.BadRequest("Email không tồn tại");
    if (u.PasswordHash != Md5(password)) return Results.BadRequest("Sai mật khẩu");
    log.LogInformation($"Login {email} {password}");
    ctx.Response.Cookies.Append("uid", u.Id.ToString());
    return Results.Redirect(ctx.Request.Query["returnUrl"]);
});
```
4. Viết `Dockerfile` và cấu hình chạy đã siết cho ứng dụng đó.
5. Khóa cloud của đội lộ lên GitHub 2 giờ trước. Viết các bước xử lý theo thời gian.

**Phần mở rộng**

6. Trang cho người dùng nhập URL ảnh đại diện và server tải về. Nêu rủi ro, cách khai thác thử trên môi trường của bạn và cách chặn.
7. Chức năng đặt lại mật khẩu gửi link theo header `Host` của request. Giải thích lỗi và sửa.

<!-- answer -->
Tự chấm 20 điểm, mỗi câu 4 điểm, đạt từ 14.
1. Có ranh giới tin cậy ở trình duyệt, cổng thanh toán, webhook. Mối đe dọa cụ thể: sửa giá ở client, giả webhook, xem đơn người khác, nhồi mật khẩu, chối bỏ giao dịch.
2. Báo cáo tái hiện được bởi người khác; mức độ có lý do; cách sửa chữa gốc chứ không che triệu chứng.
3. Mười vấn đề, 0,4 điểm mỗi cái: SQL injection; tham số `email`, `password` nằm trên query string nên vào log; lộ email có tồn tại; MD5; không muối; so sánh không cố định thời gian; ghi mật khẩu vào log; cookie là id đoán và sửa được; cookie thiếu `HttpOnly`, `Secure`, `SameSite`; chuyển hướng mở (`returnUrl` không kiểm tra). Nêu thêm thiếu giới hạn số lần thử thì cộng điểm.
4. Hai giai đoạn, không root, hệ thống file chỉ đọc, bỏ capability, giới hạn tài nguyên, không có bí mật trong image.
5. Đổi khóa ngay → xem nhật ký từ lúc lộ → tìm danh tính, khóa, máy lạ ở **mọi vùng** → cô lập → đánh giá dữ liệu bị đọc → dọn lịch sử Git → thông báo người liên quan → sửa gốc bằng OIDC và quét tự động.

**Phần mở rộng**

6. SSRF: server bị lừa gọi địa chỉ nội bộ hoặc metadata của cloud. Chặn bằng danh sách cho phép, phân giải rồi kiểm IP (cấm dải riêng và link-local), không theo chuyển hướng mù, và giới hạn đường ra mạng.
7. Kẻ tấn công gửi yêu cầu cho email nạn nhân kèm `Host` của chúng; link trong thư trỏ về chúng và lộ token. Dùng địa chỉ gốc cấu hình sẵn ở server.
