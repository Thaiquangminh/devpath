---
title: Test tuần 6: Caching, Redis và tối ưu API
---

## Lệnh Redis nào đặt key kèm thời hạn?
- [x] SET key value EX 60
- [ ] PUT key 60
- [ ] SETTTL value
- [ ] GET key EX 60
> EX đặt TTL theo giây.

## Trong cache-aside, khi cache miss thì ai đọc DB?
- [x] Ứng dụng đọc DB rồi ghi vào cache
- [ ] Redis tự đọc DB
- [ ] DB đẩy sang Redis
- [ ] Client trình duyệt
> Ứng dụng điều phối cả hai.

## Sau khi cập nhật DB, cách invalidation phổ biến là?
- [x] Xóa key cache liên quan
- [ ] Chờ mãi
- [ ] Tắt Redis
- [ ] Tăng pool DB
> Lần đọc sau sẽ nạp dữ liệu mới.

## Cache stampede là gì?
- [x] Key hết hạn, nhiều request cùng đổ vào DB
- [ ] Redis hết RAM
- [ ] Cache trả sai kiểu
- [ ] Key bị trùng tên
> Chống bằng lock, TTL lệch ngẫu nhiên hoặc làm mới sớm.

## Thêm jitter vào TTL để làm gì?
- [x] Tránh nhiều key hết hạn cùng lúc
- [ ] Mã hóa dữ liệu
- [ ] Giảm kích thước value
- [ ] Tăng tốc mạng
> Rải đều thời điểm hết hạn.

## Vượt rate limit nên trả mã nào?
- [x] 429 Too Many Requests
- [ ] 401
- [ ] 500
- [ ] 302
> Có thể kèm header Retry-After.

## Retry an toàn cần điều kiện gì?
- [x] Thao tác idempotent, có giới hạn và backoff
- [ ] Retry vô hạn ngay lập tức
- [ ] Chỉ retry lỗi 400
- [ ] Không đặt timeout
> Retry bừa làm sự cố nặng thêm.

## Vì sao mọi lời gọi mạng cần timeout?
- [x] Tránh tài nguyên bị giữ vô hạn khi bên kia treo
- [ ] Để log đẹp hơn
- [ ] Bắt buộc của C#
- [ ] Để tăng cache hit
> Chờ vô hạn dẫn tới lỗi dây chuyền.
