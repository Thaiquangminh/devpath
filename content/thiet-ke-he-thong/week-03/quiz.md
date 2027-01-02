---
title: Test tuần 3
---

## Bán 500 suất: `SELECT` số còn lại rồi `UPDATE` bằng số vừa tính trong mã. Lỗi?
- [x] Hai người cùng đọc một số rồi ghi đè nhau
- [ ] Database không cho một request đọc trước rồi mới ghi
- [ ] Số còn lại chỉ đọc được từ replica
- [ ] Câu `UPDATE` không dùng được chỉ mục
> Mất cập nhật: trừ ngay trong câu lệnh với điều kiện còn hàng.

## Bản sửa: `SET con = con - 1 WHERE id=$1 AND con > 0`. Cập nhật 0 dòng nghĩa là?
- [x] Đã hết, không tạo đơn
- [ ] Lỗi mạng thoáng qua, cần gửi lại ngay câu lệnh
- [ ] Dòng đang bị khóa bởi người khác
- [ ] Đã trừ nhưng chưa commit xong
> Điều kiện không còn đúng là một kết quả nghiệp vụ.

## Giữ chỗ 5 phút, thanh toán có thể mất 10 phút. Cần?
- [x] Quyết cách xử lý khi tiền về sau hạn
- [ ] Bỏ hạn giữ chỗ, ai giữ trước thì được giữ mãi
- [ ] Từ chối mọi thanh toán quá 1 phút
- [ ] Giữ transaction mở trong 10 phút
> Gia hạn khi bắt đầu thu tiền và có nhánh hoàn tiền.

## Lời gọi hoàn tiền bị hết giờ. Làm gì?
- [x] Giữ chờ và gọi lại với cùng khóa
- [ ] Hoàn thêm lần nữa ngay bằng một khóa mới
- [ ] Đánh dấu thất bại và bỏ qua
- [ ] Ghi sổ là đã hoàn thành công
> Hoàn tiền cũng có kết quả không rõ như thu tiền.

## Tổng hoàn không được vượt số đã thu khi hai người bấm cùng lúc. Ép bằng?
- [x] Cập nhật có điều kiện trên bản ghi thanh toán
- [ ] Ẩn nút hoàn sau khi một người bấm
- [ ] Kiểm tổng ở ứng dụng trước khi gọi
- [ ] Dặn nhân viên không bấm cùng lúc
> Bất biến phải nằm trong một thao tác nguyên tử.

## Webhook không có chữ ký hợp lệ nhưng đúng mã đơn. Xử lý?
- [x] Từ chối và ghi lại
- [ ] Ẩn nút hoàn tiền sau khi một người đã bấm
- [ ] Chấp nhận nếu số tiền nhỏ
- [ ] Trả 200 rồi xử lý như thường
> Mã đơn không phải bí mật; không có chữ ký thì ai cũng gửi được.

## Đối soát tổng ngày khớp tuyệt đối. Kết luận chắc chắn được?
- [x] Chưa, các lỗi có thể bù trừ nhau
- [ ] Có, mọi giao dịch đều đúng
- [ ] Có, webhook không bao giờ mất
- [ ] Chưa, vì tổng không bao giờ dùng được
> So từng giao dịch theo mã mới chắc.

## Việc tính lãi chạy lại cho kỳ hôm qua. Nhờ gì không cộng lãi hai lần?
- [x] Khóa duy nhất theo tài khoản và kỳ
- [ ] Chạy việc tính lãi vào giờ vắng người dùng
- [ ] Khóa toàn bộ bảng tài khoản
- [ ] Xóa lãi cũ trước mỗi lần chạy
> Khóa theo kỳ làm việc lặp vô hại.

## Bộ lập lịch tạo lượt và dời `next_run` trong hai transaction riêng. Rủi ro?
- [x] Chết ở giữa thì lặp hoặc mất lượt
- [ ] `next_run` bị đổi sang múi giờ của máy chủ
- [ ] Khóa `SKIP LOCKED` ngừng hoạt động
- [ ] Lượt chạy luôn thành công
> Hai thay đổi phải nguyên tử.

## Đến 9:00 chưa có lượt 8:00 thành công. Ai phát hiện?
- [x] Cảnh báo theo kỳ vọng vắng mặt
- [ ] Cảnh báo theo số exception
- [ ] Biểu đồ CPU của worker
- [ ] Log của lượt chạy đó
> Việc không chạy thì không sinh exception hay log.

## Thẻ vào phòng chờ chỉ kiểm ở giao diện. Hậu quả?
- [x] Gọi thẳng API là vượt hàng
- [ ] Cảnh báo theo số exception mà worker ném ra
- [ ] Số chờ bị cấp trùng
- [ ] CDN phục vụ sai trang
> API giữ vé phải tự kiểm chữ ký và hạn.

## Cổng thanh toán chậm trong đợt mở bán. Phản ứng hợp lý?
- [x] Giảm cho vào và kéo dài giữ chỗ đang trả
- [ ] Tăng tốc độ cho vào để bù
- [ ] Đánh dấu mọi khoản chờ là thất bại
- [ ] Bỏ khóa chống trùng cho nhanh
> Không đổ thêm người vào nút đang nghẽn, không phạt người đang trả.

## Số lần xác nhận thất bại vì hết hạn giữ tăng. Gợi ý?
- [x] Hạn giữ ngắn hơn thời gian trả thật
- [ ] Tăng tốc độ cho người mới vào để bù doanh thu
- [ ] Chỉ mục khóa chính bị thiếu
- [ ] Người dùng bấm quá chậm nút tải lại
> Đó là khách trả tiền rồi mất chỗ.

## Yêu cầu "cho bán quá 5% vì nhiều người bỏ". Cách làm đúng?
- [x] Đặt sức chứa 105% và giữ ràng buộc
- [ ] Bỏ điều kiện kiểm số lượng
- [ ] Đọc từ cache để bán nhanh
- [ ] Để lỗi đua tự tạo ra phần vượt
> Quyết định có con số khác với lỗi ngẫu nhiên.

## Với mỗi bất biến về tiền và chỗ, thiết kế nên chỉ ra gì?
- [x] Câu lệnh hay ràng buộc nào giữ nó
- [ ] Người lập trình nào nhớ nó
- [ ] Màn hình nào hiển thị nó
- [ ] Tài liệu nào nhắc tới nó
> Bất biến chỉ nằm trong ý định thì sẽ bị phá.

## Sửa trạng thái thanh toán bằng `UPDATE` tay trên production. Vấn đề?
- [x] Bỏ qua quy tắc chuyển và không để bút toán
- [ ] Bỏ hẳn điều kiện kiểm số lượng còn lại
- [ ] Database tự hoàn tác sau một giờ
- [ ] Webhook sẽ ngừng gửi tới
> Dùng công cụ quản trị đi qua cùng quy tắc và có ghi vết.
