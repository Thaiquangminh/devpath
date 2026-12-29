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
- [ ] Lấy số phiên bản mới nhất rồi ghi đè dữ liệu đang có lên
- [ ] Bỏ qua lỗi và báo cho người dùng là đã lưu thành công
- [ ] Tăng thời gian chờ của transaction rồi chạy lại câu ghi
> Quy tắc phải được kiểm tra trên trạng thái mới.

## Quy tắc "chưa kiểm tra nhà thì không duyệt" nằm ở đâu?
- [x] Trong aggregate
- [ ] Chỉ ở giao diện
- [ ] Trong controller
- [ ] Trong middleware
> Use case có thể được gọi từ nơi khác ngoài API.

## Vì sao trả mã lỗi ổn định kèm câu chữ?
- [x] Giao diện xử lý theo mã, câu chữ đổi thoải mái
- [ ] Mã ngắn hơn câu chữ nên phản hồi tải nhanh hơn hẳn
- [ ] Chuẩn HTTP bắt buộc mọi lỗi phải có mã riêng
- [ ] Để người dùng không biết được lỗi gì đã xảy ra
> So sánh câu chữ sẽ vỡ khi sửa nội dung.

## Hai module gọi trực tiếp lẫn nhau cho thấy điều gì?
- [x] Có vòng phụ thuộc, nên đổi một chiều sang sự kiện hoặc gộp lại
- [ ] Thiết kế tốt, vì hai module luôn thấy dữ liệu mới nhất của nhau
- [ ] Cần chuyển toàn bộ lời gọi sang một module Shared nằm ở giữa
- [ ] Cần tách ngay hai module thành hai microservice gọi nhau qua HTTP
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
- [ ] Chép lại điều kiện sang giao diện và nhắc đội sửa cả hai nơi
- [ ] Luôn hiện mọi nút, người dùng bấm sai thì giao diện tự đoán lỗi
- [ ] Ẩn hiện nút bằng CSS dựa trên vai trò lưu ở trình duyệt
> Quy tắc chỉ nên nằm một chỗ.
