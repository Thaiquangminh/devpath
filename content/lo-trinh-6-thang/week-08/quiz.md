---
title: Test tuần 8: System design căn bản
---

## Bước đầu của bài system design là gì?
- [x] Làm rõ yêu cầu và phạm vi
- [ ] Chọn Kafka
- [ ] Vẽ 20 service
- [ ] Chọn ngôn ngữ
> Sai yêu cầu thì thiết kế vô nghĩa.

## Yêu cầu nào là phi chức năng?
- [x] p95 dưới 200ms
- [ ] Người dùng đăng ảnh
- [ ] Người dùng tìm mèo
- [ ] Admin duyệt đơn
> Phi chức năng mô tả chất lượng hệ thống.

## 8,64 triệu request một ngày xấp xỉ bao nhiêu RPS trung bình?
- [x] 100
- [ ] 10
- [ ] 1.000
- [ ] 10.000
> Một ngày có 86.400 giây.

## Modular monolith là gì?
- [x] Một đơn vị triển khai, bên trong chia module rõ ranh giới
- [ ] Nhiều service nhỏ
- [ ] Monolith không có tầng
- [ ] Chỉ frontend
> Giữ vận hành đơn giản mà vẫn tách trách nhiệm.

## Scale up khác scale out?
- [x] Scale up tăng cấu hình máy, scale out thêm máy
- [ ] Ngược lại
- [ ] Cả hai là thêm máy
- [ ] Scale out chỉ cho DB
> Scale up có trần phần cứng.

## Scale out tầng API cần điều kiện gì?
- [x] API không giữ trạng thái cục bộ
- [ ] Chỉ một instance
- [ ] Lưu session trong RAM
- [ ] Tắt health check
> Request nào vào instance nào cũng được.

## Phân trang cursor hơn offset ở điểm nào?
- [x] Không phải bỏ qua nhiều dòng và ổn định khi có dữ liệu mới
- [ ] Nhảy tới trang bất kỳ dễ hơn
- [ ] Không cần index
- [ ] Không cần ORDER BY
> Offset lớn vẫn phải đọc các dòng bị bỏ.

## Vì sao ước lượng tải?
- [x] Để chọn thiết kế đúng tầm và thấy nút thắt
- [ ] Để có số đẹp
- [ ] Để bỏ test
- [ ] Để chọn màu UI
> Chỉ cần đúng bậc độ lớn.
