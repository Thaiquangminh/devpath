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

### Phần bổ sung

8. Webhook từ cổng thanh toán chỉ được kiểm bằng cách so IP nguồn. Kế toán phát hiện đơn "đã trả tiền" nhưng không có tiền. Nêu nguyên nhân có thể và thiết kế lại việc xác minh.
9. Ứng dụng dùng JWT HS256 với khóa `cathub2024`, hạn 30 ngày, payload có `role`. Nêu cách tấn công và phương án sửa, kể cả việc chuyển đổi người dùng đang đăng nhập.
10. Một dev xin quyền admin cloud "để khỏi phải hỏi mỗi lần thiếu quyền". Viết câu trả lời và quy trình thay thế.
11. Công cụ quét báo 60 lỗ hổng trong image ngay trước ngày phát hành. Trình bày cách phân loại và quyết định có hoãn phát hành hay không.
12. Người dùng báo thấy đơn hàng của người khác trong trang lịch sử. Viết các bước xử lý trong 24 giờ đầu.
13. Đội muốn ghi log toàn bộ request để gỡ lỗi. Nêu thứ phải che, nơi lưu và thời hạn.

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

### Phần bổ sung: đáp án và cách chấm

Mỗi câu 4 điểm, tổng phần này 24, đạt từ 17.

8. IP nguồn có thể sai do proxy hoặc dải IP thay đổi, và không chứng minh nội dung. Cần HMAC hoặc chữ ký trên thân gốc (1 điểm), kiểm mốc thời gian (1), lưu mã sự kiện để không xử lý hai lần (1), đối chiếu số tiền với đơn hoặc hỏi lại API của cổng (1).
9. Dò khóa ngoại tuyến từ một token rồi tự ký `role=admin` (1). Đổi khóa ngẫu nhiên từ 32 byte hoặc chuyển RS256/ES256 (1). Access token ngắn kèm refresh thu hồi được, quyền kiểm ở server (1). Kế hoạch chuyển: khóa cũ bị coi là lộ nên bỏ ngay, chấp nhận bắt đăng nhập lại (1).
10. Từ chối quyền admin thường trực, giải thích thiệt hại khi khóa lộ (1). Cấp quyền tạm, có hạn, có nhật ký khi cần (1). Role theo công việc, bổ sung dựa trên lỗi từ chối thật (1). Có đường khẩn cấp và người duyệt (1).
11. Hỏi theo thứ tự: đang bị khai thác (KEV), mã có chạm tới, có lộ Internet (2). Hoãn khi có lỗi thỏa cả ba mà chưa vá được; còn lại đặt hạn và ghi người chịu trách nhiệm (1). Giảm bề mặt bằng image nhỏ hơn hoặc cập nhật image nền (1).
12. Xác nhận và chặn đường rò (tắt tính năng nếu cần) (1). Giữ nhật ký, xác định ai đã xem gì (1). Sửa gốc bằng điều kiện sở hữu trong truy vấn, kiểm cả endpoint tương tự và cache (1). Báo người có trách nhiệm, thông báo người bị ảnh hưởng theo quy định, viết lại sự cố (1).
13. Che mật khẩu, token, cookie, header `Authorization`, số thẻ, giấy tờ cá nhân (2). Lưu ở nơi riêng có phân quyền, ngoài máy chạy ứng dụng (1). Thời hạn xóa rõ ràng và chỉ bật mức chi tiết trong thời gian ngắn (1).
