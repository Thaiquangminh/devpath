---
title: Bài test cuối khóa: Thiết kế API và tích hợp hệ thống
---

<!-- exercise -->
Trả lời trong 90 phút, không tra tài liệu:
1. `POST /transfers` bị hết giờ ở phía bên gọi. Viết hợp đồng đầy đủ cho việc gọi lại: khóa, phạm vi, trùng cùng lúc, khác nội dung, hạn sống, lỗi tạm thời.
2. Response cần đổi `status` thêm giá trị `on_hold`, và request cần thêm trường bắt buộc `channel`. Với từng việc: có phá vỡ không, và làm êm thế nào?
3. Viết điều kiện SQL cho trang kế của danh sách sắp theo `(created_at DESC, id DESC)`, giải thích vì sao không dùng `OFFSET`, và con trỏ nên chứa gì.
4. Dịch vụ gRPC chạy 3 pod, tăng lên 8 mà ba pod cũ vẫn quá tải. Nguyên nhân, cách xác nhận, hai cách sửa.
5. Bạn nhận webhook thanh toán. Viết các bước từ lúc byte đầu tiên tới lúc giao hàng. Nếu một tin không bao giờ tới thì sao?
6. Đối tác A trả mã lạ `Z9` sau khi trừ tiền. Hệ thống của bạn ghi trạng thái gì, giao diện nói gì, việc nền làm gì?
7. Kế hoạch xoay khóa ký token khi (a) định kỳ, (b) khóa bị lộ. Vì sao hai kế hoạch khác nhau?
8. `/v1` còn 3 bên gọi, một bên không liên lạc được. Viết kế hoạch tắt trong 3 tháng.

<!-- answer -->
1. Bắt buộc `Idempotency-Key`, do bên gọi sinh một lần cho mỗi ý định và lưu trước khi gửi. Phạm vi theo bên gọi lấy từ token. Khóa, bút toán và response lưu cùng giao dịch bằng `INSERT … ON CONFLICT DO NOTHING`. Trùng khi bản đầu đang chạy: chờ ngắn, quá thì 409 kèm `Retry-After`. Khác nội dung: 422, so bằng băm các giá trị đã đọc. Xong rồi: trả lại đúng mã và thân cũ. Sống ít nhất vài ngày với tiền, kèm ràng buộc duy nhất trên bảng nghiệp vụ. 5xx không được lưu làm kết quả.
2. `on_hold` trong response: phá vỡ với bên đọc chặt. Tài liệu ghi danh sách mở, báo trước, bật dần, bên gọi cũ có thể nhận giá trị thay thế. `channel` bắt buộc trong request: phá vỡ mọi bên chưa gửi. Cho tùy chọn với mặc định rõ ràng, đo ai chưa gửi, chỉ bắt buộc ở phiên bản sau.
3. `WHERE (created_at, id) < ($1, $2) ORDER BY created_at DESC, id DESC LIMIT n + 1`. `OFFSET` phải đi qua mọi dòng bị bỏ và bị lệch khi có dòng mới. Con trỏ gồm phiên bản, hai giá trị sắp xếp, bộ lọc và chữ ký. Vẫn lọc theo người dùng trong SQL.
4. HTTP/2 giữ một kết nối lâu dài, Service tầng 4 chỉ chia lúc mở kết nối. Xác nhận bằng số kết nối trên từng pod. Sửa: headless service cộng `round_robin` ở client, hoặc proxy tầng 7.
5. Đọc byte gốc, giới hạn kích thước; kiểm timestamp và chữ ký, so sánh thời gian cố định; ghi hộp thư đến với khóa (nhà cung cấp, mã tin), trùng cũng trả 200; việc nền đọc tin, **hỏi lại cổng thanh toán** về trạng thái và số tiền, so với đơn; cập nhật đơn và tạo việc giao hàng trong một giao dịch, có ràng buộc mỗi đơn giao một lần. Tin không tới: công việc đối soát mỗi 15 phút phát hiện và đi qua cùng đường xử lý.
6. `pending_confirmation`. Giao diện: "Đang xác nhận với ngân hàng", không mời trả lại. Việc nền tra trạng thái theo mã tham chiếu với thời gian chờ tăng dần; quá 24 giờ chuyển người. Báo đối tác bổ sung tài liệu cho `Z9` và thêm vào lớp dịch.
7. (a) Công bố khóa mới, chờ hết thời gian cache khóa của mọi bên kiểm, chuyển sang ký bằng khóa mới, chờ token cũ hết hạn, bỏ khóa cũ: không gián đoạn. (b) Bỏ khóa lộ ngay, ép các bên tải lại khóa, chấp nhận 401 trong vài phút, rà lại các lời gọi đã dùng token giả. Khác nhau vì ở (b) mỗi phút còn tin khóa cũ là một phút kẻ xấu vào được.
8. Tháng 1: xác định ba bên và chu kỳ gọi (cửa sổ trên 35 ngày), liên hệ trực tiếp hai bên, đặt header `Deprecation` và `Sunset`. Tháng 2: tắt thử 15 phút rồi 1 giờ, phủ cả ngày đầu tháng, để bên không liên lạc được tự tìm đến. Tháng 3: tắt thử một ngày, rồi tắt hẳn vào giữa tuần, trả 410 kèm liên kết hướng dẫn. Giữ mã và công tắc bật lại thêm một tháng. Điều kiện hoãn: một trong hai bên đã liên lạc chưa chuyển xong, hoãn một lần, có ngày mới.
