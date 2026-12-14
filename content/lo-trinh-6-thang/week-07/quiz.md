---
title: Test tuần 7: Concurrency, background jobs và xử lý hàng loạt
---

## Task.WhenAll phù hợp khi nào?
- [x] Các tác vụ I/O độc lập chạy đồng thời
- [ ] Tác vụ phụ thuộc tuần tự
- [ ] Dùng chung một DbContext
- [ ] Vòng lặp CPU nhỏ
> DbContext không cho chạy song song.

## Công cụ nào giới hạn số tác vụ async chạy cùng lúc?
- [x] SemaphoreSlim
- [ ] Thread.Sleep
- [ ] GC.Collect
- [ ] lock quanh await
> SemaphoreSlim có WaitAsync.

## Vì sao đưa việc gửi email sang background job?
- [x] Request trả nhanh và retry được
- [ ] Email không cần gửi
- [ ] Giảm số bảng
- [ ] Bỏ được xác thực
> Tách việc chậm khỏi đường phản hồi.

## Trong ASP.NET Core, tiến trình nền dài hạn thường kế thừa gì?
- [x] BackgroundService
- [ ] Controller
- [ ] DbContext
- [ ] Middleware
> Ghi đè ExecuteAsync và tôn trọng CancellationToken.

## Xử lý 1 triệu dòng nên làm thế nào?
- [x] Chia lô nhỏ, lưu vị trí đã xử lý
- [ ] Nạp hết vào RAM
- [ ] Một giao dịch dài nhiều giờ
- [ ] Mỗi dòng một kết nối mới
> Lô nhỏ giúp chạy tiếp khi lỗi.

## Presigned URL của S3 dùng để làm gì?
- [x] Cho client tải trực tiếp trong thời gian giới hạn
- [ ] Công khai cả bucket
- [ ] Lưu mật khẩu
- [ ] Nén ảnh
> File không đi qua API.

## Xử lý file lớn để ít tốn bộ nhớ?
- [x] Dùng stream
- [ ] ReadAllBytes
- [ ] Đổi sang base64
- [ ] Lưu vào session
> Stream xử lý từng phần.

## Job có thể chạy lại thì cần gì?
- [x] Idempotent
- [ ] Chạy nhanh hơn 1ms
- [ ] Không ghi log
- [ ] Dùng biến static
> Chạy hai lần không được gây hậu quả hai lần.
