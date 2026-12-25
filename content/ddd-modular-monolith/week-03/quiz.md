---
title: Test tuần 3: Từ mô hình tới ứng dụng chạy được
---

## Repository nên có những gì?
- [x] Lấy và lưu trọn một aggregate
- [ ] Hàm cập nhật từng cột
- [ ] Trả IQueryable cho mọi nơi
- [ ] Một repository cho mỗi bảng con
> Cập nhật từng cột là đường vòng qua quy tắc của domain.

## Xung đột phiên bản khi lưu thì nên làm gì?
- [x] Nạp lại và chạy lại cả use case, hoặc báo người dùng
- [ ] Ghi đè bằng phiên bản mới nhất
- [ ] Bỏ qua lỗi
- [ ] Tăng thời gian chờ
> Quy tắc phải được kiểm tra trên trạng thái mới.

## Quy tắc "chưa kiểm tra nhà thì không duyệt" nằm ở đâu?
- [x] Trong aggregate
- [ ] Chỉ ở giao diện
- [ ] Trong controller
- [ ] Trong middleware
> Use case có thể được gọi từ nơi khác ngoài API.

## Vì sao trả mã lỗi ổn định kèm câu chữ?
- [x] Giao diện xử lý theo mã, câu chữ đổi thoải mái
- [ ] Mã ngắn hơn nên nhanh hơn
- [ ] HTTP bắt buộc
- [ ] Để giấu lỗi với người dùng
> So sánh câu chữ sẽ vỡ khi sửa nội dung.

## Hai module gọi trực tiếp lẫn nhau cho thấy điều gì?
- [x] Có vòng phụ thuộc, nên đổi một chiều sang sự kiện hoặc gộp lại
- [ ] Thiết kế tốt
- [ ] Cần thêm module Shared
- [ ] Cần tách thành microservices ngay
> Vòng phụ thuộc nghĩa là ranh giới chưa đúng.

## Bản sao dữ liệu giữa các module cần có gì?
- [x] Cách dựng lại từ đầu
- [ ] Quyền ghi từ cả hai phía
- [ ] Mọi cột của bảng gốc
- [ ] Khóa ngoại sang bảng gốc
> Mất một sự kiện mà không dựng lại được thì sai mãi mãi.

## Màn hình danh sách nên lấy dữ liệu thế nào?
- [x] Truy vấn SQL trả DTO, không qua aggregate
- [ ] Nạp mọi aggregate rồi lọc trong bộ nhớ
- [ ] Gọi từng aggregate theo id
- [ ] Đọc từ nhật ký sự kiện mỗi lần
> Đọc không đổi gì nên không cần domain.

## Hiện nút theo quy tắc nghiệp vụ bằng cách nào để không lệch?
- [x] Server trả danh sách hành động được phép, tính từ domain
- [ ] Viết lại điều kiện ở giao diện
- [ ] Luôn hiện mọi nút
- [ ] Tính bằng CSS
> Quy tắc chỉ nên nằm một chỗ.
