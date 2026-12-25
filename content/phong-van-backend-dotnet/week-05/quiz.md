---
title: Test tuần 5: Phỏng vấn thiết kế hệ thống
---

## Việc đầu tiên nên làm trong buổi thiết kế hệ thống là gì?
- [x] Làm rõ chức năng, quy mô và ràng buộc
- [ ] Vẽ sơ đồ microservices
- [ ] Chọn database
- [ ] Viết mã
> Thiết kế đúng cho sai bài toán vẫn là sai.

## 10 triệu request mỗi ngày tương đương trung bình khoảng bao nhiêu mỗi giây?
- [x] Khoảng 100
- [ ] Khoảng 10
- [ ] Khoảng 10.000
- [ ] Khoảng 1.000.000
> 10 triệu chia cho gần 100.000 giây; nhớ nhân thêm hệ số đỉnh.

## Dịch vụ rút gọn liên kết cần đếm mọi lượt bấm. Nên dùng mã chuyển hướng nào?
- [x] 302, vì trình duyệt mặc định không nhớ vĩnh viễn
- [ ] 301, vì nhanh hơn
- [ ] 200
- [ ] 404
> 301 được cache lâu dài nên các lần sau không đi qua server.

## Fan-out khi ghi gặp khó nhất với trường hợp nào?
- [x] Người đăng có hàng triệu người theo dõi
- [ ] Người đọc chỉ theo dõi vài người
- [ ] Bài đăng rất ngắn
- [ ] Người dùng ít đăng bài
> Cách phổ biến là kết hợp: người nổi tiếng thì lấy bài khi đọc.

## Vì sao bảng tin nên phân trang bằng con trỏ?
- [x] Bài mới chen vào đầu làm offset lệch và gây lặp bài
- [ ] Vì con trỏ mã hóa dữ liệu
- [ ] Vì offset không dùng được với SQL
- [ ] Vì con trỏ cho nhảy tới trang bất kỳ
> Con trỏ gắn với bài cuối cùng đã xem nên ổn định.

## Ba tầng service, mỗi tầng gọi tối đa 3 lần. Một request gốc có thể thành bao nhiêu ở tầng cuối?
- [x] 27
- [ ] 3
- [ ] 9
- [ ] 6
> 3 × 3 × 3. Chỉ nên thử lại ở một tầng.

## Trong saga, khi một bước giữa chừng thất bại thì làm gì?
- [x] Chạy hành động bù trừ cho các bước đã hoàn thành
- [ ] Database tự rollback mọi service
- [ ] Bỏ qua và đi tiếp
- [ ] Khóa tất cả các bảng
> Mỗi bước đã commit cục bộ nên phải bù trừ tường minh.

## Vì sao nên theo dõi p99 thay vì chỉ trung bình?
- [x] Trung bình che giấu nhóm người dùng gặp phản hồi rất chậm
- [ ] p99 luôn nhỏ hơn trung bình
- [ ] Trung bình không tính được
- [ ] p99 không cần số liệu
> Một ít request rất chậm hầu như không làm đổi trung bình.
