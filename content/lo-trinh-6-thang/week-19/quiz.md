---
title: Test tuần 19: System design case 1: dịch vụ ảnh
---

## Ảnh nên lưu ở đâu?
- [x] Object storage, DB giữ metadata
- [ ] Cột text trong DB
- [ ] RAM của API
- [ ] Git
> Rẻ và mở rộng tốt.

## Tạo thumbnail nên chạy thế nào?
- [x] Bất đồng bộ bằng worker
- [ ] Trong request upload, đồng bộ
- [ ] Ở trình duyệt người xem mỗi lần
- [ ] Trong migration
> Upload trả nhanh.

## CDN giúp gì?
- [x] Phục vụ file từ điểm gần người dùng
- [ ] Lưu giao dịch
- [ ] Chạy truy vấn
- [ ] Xác thực mật khẩu
> Giảm độ trễ và tải origin.

## Trạng thái ảnh đang xử lý nên lưu thế nào?
- [x] Cột status: pending, ready, failed
- [ ] Không lưu
- [ ] Trong tên file tạm trên API
- [ ] Trong log
> Client biết khi nào hiển thị.

## Kiểm tra file upload nên dựa vào?
- [x] Nội dung thật, kích thước, loại cho phép
- [ ] Chỉ phần mở rộng tên
- [ ] Tên người gửi
- [ ] Không cần
> Phần mở rộng dễ giả.

## Key object nên đặt thế nào?
- [x] Server sinh, không trùng
- [ ] Dùng tên file người dùng gửi
- [ ] Luôn là "image.jpg"
- [ ] Là mật khẩu
> Tránh ghi đè và đoán đường dẫn.

## Worker lỗi giữa chừng thì?
- [x] Message được giao lại và xử lý idempotent
- [ ] Mất việc luôn
- [ ] Xóa ảnh gốc
- [ ] Trả 200
> Kèm DLQ cho lỗi lặp.

## Cho xem ảnh riêng tư bằng cách nào?
- [x] URL ký có thời hạn sau khi kiểm tra quyền
- [ ] Bucket công khai
- [ ] Gửi access key cho client
- [ ] Đổi tên khó đoán
> Tên khó đoán không phải phân quyền.
