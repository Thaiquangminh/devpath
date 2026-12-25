---
title: Test tuần 4: Hệ điều hành, mạng, cache và bảo mật
---

## count++ từ nhiều luồng ra kết quả sai vì sao?
- [x] Nó gồm đọc, cộng, ghi nên các luồng chen vào giữa được
- [ ] Vì kiểu int không dùng được trong đa luồng
- [ ] Vì CPU cộng sai
- [ ] Vì GC di chuyển biến
> Dùng Interlocked.Increment hoặc lock.

## Ứng dụng chạy 3 máy, dùng lock của C# để tránh gửi email trùng. Kết quả?
- [x] Không hiệu quả vì lock chỉ có tác dụng trong một tiến trình
- [ ] Hiệu quả trên cả 3 máy
- [ ] Gây deadlock giữa 3 máy
- [ ] Chỉ hiệu quả khi dùng async
> Cần khóa ở nơi dùng chung như database hoặc Redis.

## CORS là cơ chế do ai thực thi?
- [x] Trình duyệt
- [ ] Máy chủ database
- [ ] Hệ điều hành
- [ ] Load balancer
> curl và lời gọi giữa các server không bị ảnh hưởng.

## HTTP/3 chạy trên giao thức nào?
- [x] QUIC, dựa trên UDP
- [ ] TCP
- [ ] ICMP
- [ ] WebSocket
> Nhờ vậy mất một gói không chặn các luồng khác.

## Trong cache-aside, khi cập nhật dữ liệu nên làm gì với cache?
- [x] Ghi database rồi xóa khóa trong cache
- [ ] Chỉ ghi vào cache
- [ ] Xóa toàn bộ cache
- [ ] Không làm gì và bỏ TTL
> Lần đọc sau sẽ nạp lại; TTL là lưới an toàn.

## Transactional outbox giải quyết vấn đề gì?
- [x] Lưu database thành công nhưng gửi thông điệp thất bại
- [ ] Hàng đợi quá dài
- [ ] Cache hết hạn cùng lúc
- [ ] Truy vấn thiếu index
> Thông điệp được ghi cùng transaction rồi gửi sau.

## Vì sao không dùng SHA-256 trần để băm mật khẩu?
- [x] Quá nhanh nên kẻ tấn công thử được rất nhiều mật khẩu
- [ ] Vì giải ngược được
- [ ] Vì tạo mã quá dài
- [ ] Vì không dùng được trong .NET
> Cần thuật toán chậm có chủ đích và salt riêng cho từng người.

## Đổi id trên URL và xem được đơn hàng của người khác là lỗi gì?
- [x] IDOR, thiếu kiểm tra quyền sở hữu
- [ ] CSRF
- [ ] XSS
- [ ] SSRF
> Đăng nhập chưa đủ; phải kiểm tra tài nguyên thuộc về ai.
