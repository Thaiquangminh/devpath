---
title: Test tuần 13: Testing và chất lượng kiến trúc
---

## Unit test nên có đặc điểm nào?
- [x] Nhanh, cô lập, kết quả ổn định
- [ ] Cần mạng thật
- [ ] Phụ thuộc thứ tự chạy
- [ ] Chạy trên production
> Test chậm và chập chờn sẽ bị bỏ qua.

## Integration test kiểm tra gì?
- [x] Các thành phần thật phối hợp, ví dụ API với DB
- [ ] Một hàm thuần
- [ ] Màu giao diện
- [ ] Chỉ cú pháp
> Bắt lỗi ở điểm nối.

## Testcontainers giúp gì?
- [x] Dựng dịch vụ thật trong container cho test
- [ ] Mock mọi thứ
- [ ] Deploy production
- [ ] Đo chi phí AWS
> Test với PostgreSQL thật thay vì in-memory.

## Contract test bảo vệ điều gì?
- [x] Hợp đồng giữa bên cung cấp và bên dùng API
- [ ] Tốc độ CPU
- [ ] Kích thước ảnh
- [ ] Index
> Phát hiện thay đổi phá vỡ.

## Test pyramid gợi ý?
- [x] Nhiều unit, vừa integration, ít end-to-end
- [ ] Chỉ end-to-end
- [ ] Không cần unit
- [ ] Ít nhất là unit
> Tầng càng cao càng chậm và dễ vỡ.

## Spike test là?
- [x] Tăng tải đột ngột
- [ ] Chạy tải thấp nhiều ngày
- [ ] Test một hàm
- [ ] Test giao diện
> Xem hệ thống phản ứng và phục hồi.

## Ba trụ cột observability?
- [x] Log, metric, trace
- [ ] Git, CI, CD
- [ ] CPU, RAM, đĩa
- [ ] API, UI, DB
> Ba loại bổ sung cho nhau.

## Độ phủ 100% có đảm bảo không lỗi không?
- [x] Không, nó chỉ cho biết dòng nào đã chạy
- [ ] Có
- [ ] Có nếu là C#
- [ ] Có nếu CI xanh
> Chất lượng assert mới quan trọng.
