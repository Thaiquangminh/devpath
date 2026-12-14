---
title: Test tuần 14: Docker và môi trường triển khai
---

## Image khác container?
- [x] Image là mẫu, container là tiến trình chạy từ mẫu
- [ ] Giống nhau
- [ ] Container là file nguồn
- [ ] Image là máy ảo đang chạy
> Một image chạy được nhiều container.

## Lợi ích của multi-stage build?
- [x] Image cuối chỉ chứa phần cần chạy
- [ ] Build không cần mạng
- [ ] Tự deploy
- [ ] Tự viết test
> Nhỏ và ít bề mặt tấn công.

## Dữ liệu PostgreSQL trong container giữ lại bằng gì?
- [x] Volume
- [ ] ENV
- [ ] EXPOSE
- [ ] Label
> Xóa container không mất volume.

## Trong docker compose, API gọi DB bằng host nào?
- [x] Tên service của DB
- [ ] localhost
- [ ] 127.0.0.1 của máy host
- [ ] IP công cộng
> Compose có DNS nội bộ.

## depends_on đơn thuần có đảm bảo DB sẵn sàng không?
- [x] Không, cần healthcheck với condition
- [ ] Có
- [ ] Có nếu có volume
- [ ] Chỉ trên Linux
> Container khởi động chưa phải dịch vụ sẵn sàng.

## Cấu hình theo môi trường nên đặt ở đâu?
- [x] Biến môi trường hoặc kho cấu hình
- [ ] Hard-code
- [ ] Trong image production
- [ ] Trong frontend công khai
> Một image, nhiều môi trường.

## Reverse proxy thường làm gì?
- [x] Kết thúc TLS và chuyển tiếp request
- [ ] Biên dịch C#
- [ ] Lưu dữ liệu chính
- [ ] Chạy migration
> Ví dụ Nginx, Caddy, ALB.

## CI pipeline tối thiểu gồm?
- [x] Build và chạy test mỗi lần đẩy code
- [ ] Deploy thẳng không test
- [ ] Chỉ format
- [ ] Chỉ gửi email
> Phát hiện lỗi sớm.
