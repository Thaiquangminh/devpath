---
title: Test tuần 9: Load balancing, availability và resilience
---

## Load balancer làm gì?
- [x] Phân phối request tới các instance khỏe
- [ ] Lưu dữ liệu
- [ ] Biên dịch code
- [ ] Mã hóa DB
> Đồng thời loại instance hỏng.

## Liveness khác readiness?
- [x] Liveness: còn sống không; readiness: sẵn sàng nhận traffic chưa
- [ ] Giống nhau
- [ ] Readiness dùng để restart DB
- [ ] Liveness đo chi phí
> Trộn hai loại dễ gây restart dây chuyền.

## Circuit breaker ở trạng thái open thì sao?
- [x] Từ chối nhanh, không gọi dịch vụ lỗi
- [ ] Gọi nhiều hơn
- [ ] Xóa dữ liệu
- [ ] Retry vô hạn
> Sau một thời gian chuyển half-open để thử.

## Single point of failure là gì?
- [x] Thành phần hỏng làm cả hệ thống ngừng
- [ ] Điểm log duy nhất
- [ ] Một index
- [ ] Một API chậm
> Khắc phục bằng dự phòng.

## 99,9% availability cho phép ngừng khoảng bao lâu mỗi 30 ngày?
- [x] Khoảng 43 phút
- [ ] Khoảng 7 giờ
- [ ] Khoảng 4 phút
- [ ] Khoảng 1 ngày
> 0,1% của 43.200 phút.

## Graceful degradation là gì?
- [x] Giữ chức năng chính khi phần phụ lỗi
- [ ] Tắt toàn hệ thống
- [ ] Ẩn mọi lỗi bằng 200
- [ ] Giảm số log
> Ví dụ gợi ý lỗi thì vẫn xem được danh sách.

## Backoff nên kèm jitter vì sao?
- [x] Tránh các client retry cùng lúc
- [ ] Tăng bảo mật
- [ ] Giảm RAM
- [ ] Để đúng HTTP
> Rải tải khi dịch vụ đang phục hồi.

## Stateless service lưu session ở đâu?
- [x] Kho ngoài như Redis hoặc dùng token
- [ ] Biến static
- [ ] RAM từng instance
- [ ] File tạm cục bộ
> Instance có thể bị thay bất cứ lúc nào.
