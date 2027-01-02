---
title: Bài test cuối khóa: Thiết kế hệ thống
---

<!-- exercise -->
Trả lời trong 90 phút. Mỗi câu nêu giả định, con số nếu tính được, lựa chọn và cái giá của nó.

1. Khách nhắn: "Làm giúp tính năng thông báo, tuần sau cần". Viết sáu câu hỏi, đánh dấu ba câu làm đổi thiết kế nhiều nhất và nói đổi thế nào.
2. 500.000 người dùng hoạt động mỗi ngày, mỗi người xem 30 trang, mỗi trang 2 request API, đỉnh gấp 4, mỗi request 80 ms. Tính request mỗi giây lúc đỉnh, số request đang xử lý, và rút ra hai kết luận.
3. Thiết kế dịch vụ mã giảm giá: mỗi mã dùng tối đa 1.000 lần, mỗi người một lần. Viết lược đồ và câu lệnh giữ được cả hai bất biến khi nhiều người bấm cùng lúc.
4. Thu tiền bị hết giờ, sau đó webhook báo thành công đến hai lần. Trình bày trạng thái và hành động ở từng bước.
5. Việc chốt công nợ chạy mỗi đêm trên ba bản ứng dụng; đêm qua không chạy. Thiết kế lại để không chạy trùng, biết khi bị sót và chạy bù đúng kỳ.
6. Đổi cột `phone` thành bảng nhiều số điện thoại mỗi người, không dừng hệ thống. Liệt kê các lần phát hành, cách kiểm, điểm không quay lại được.
7. Sau một năm, trang danh sách đơn chậm từ 200 ms lên 3 giây, CPU ứng dụng thấp. Nêu trình tự đo và ba giả thuyết.
8. Một SaaS đang chung bảng. Khách lớn đầu tiên đòi cách ly. Các phương án, câu cần hỏi họ, và việc phải làm trong mã dù chọn phương án nào.

<!-- answer -->
Mỗi câu 10 điểm, đạt từ 56/80. Chấm lập luận, không chấm trùng từ.

1. Câu hỏi tốt: kênh nào; ai nhận và bao nhiêu; trễ và trùng chấp nhận được không; cần lịch sử, đã đọc không; người nhận tắt được không; có đợt gửi toàn bộ không. Mỗi câu phải chỉ ra thiết kế đổi ra sao.
2. 500.000 × 30 × 2 = 30 triệu/ngày ≈ 347/giây, đỉnh ≈ 1.390/giây. Đang xử lý ≈ 1.390 × 0,08 ≈ 111. Kết luận chấp nhận được: vài máy ứng dụng; kết nối database là thứ phải tính; cân nhắc cache cho đường đọc sau khi đo.
3. Bảng mã có `used` và `limit`, bảng lượt dùng có khóa duy nhất `(code, user_id)`. Trong một transaction: chèn lượt dùng `ON CONFLICT DO NOTHING`; chèn được thì `UPDATE ... SET used = used + 1 WHERE code = $1 AND used < max_uses`; cập nhật 0 dòng thì rollback cả lượt dùng. Trừ điểm nếu đếm rồi mới chèn.
4. `pending` trước khi gọi; hết giờ giữ `pending`; webhook kiểm chữ ký, số tiền, chuyển `succeeded` có điều kiện; lần hai cập nhật 0 dòng, trả 2xx, không tác dụng phụ; tác vụ quét làm lưới đỡ; đối soát hằng ngày. Không tạo lần thu mới bằng khóa mới.
5. Lịch là dữ liệu, tạo lượt chạy duy nhất theo `(việc, kỳ)` bằng `FOR UPDATE SKIP LOCKED`; worker có hạn khóa và ghi tiến độ; lấy số theo kỳ; cảnh báo khi đến mốc mà kỳ chưa thành công; chính sách chạy bù đủ.
6. Tạo bảng mới; ghi đôi; lấp theo lô; đối soát và đọc bóng; chuyển đọc sau cờ; mở tính năng nhiều số (điểm không quay lại); ngừng ghi cũ; tìm nơi đọc; xóa cột. DDL có `lock_timeout`.
7. Trace để xem thời gian đi đâu; truy vấn tốn tổng thời gian nhất và kế hoạch; chờ pool; chờ khóa. Giả thuyết: dữ liệu lớn làm quét tuần tự hoặc thiếu chỉ mục; N+1 theo số đơn; phân trang `OFFSET` sâu; pool cạn do một việc nặng.
8. Phương án: giữ chung và tăng lớp chặn; schema riêng; database riêng. Hỏi: yêu cầu pháp lý hay hiệu năng, vùng dữ liệu, khôi phục riêng, chấp nhận giá nào. Việc phải làm: ngữ cảnh khách đặt một chỗ, bảng định tuyến khách, khóa cache và đường tệp theo khách, migration chạy nhiều nơi, kiểm thử rò.
