---
title: Test tuần 20: System design case 2: chat realtime
---

## Chat hai chiều thời gian thực thường dùng?
- [x] WebSocket
- [ ] Tải lại trang
- [ ] FTP
- [ ] Cron
> SignalR hỗ trợ sẵn trong .NET.

## Server-Sent Events gửi theo chiều nào?
- [x] Server tới client
- [ ] Client tới server
- [ ] Hai chiều
- [ ] Giữa hai DB
> Phù hợp thông báo một chiều.

## Scale WebSocket nhiều instance cần gì?
- [x] Backplane để chuyển message giữa instance
- [ ] Một instance duy nhất
- [ ] Tắt load balancer
- [ ] Lưu kết nối trong DB rồi poll mỗi phút
> Ví dụ Redis backplane.

## Chống tin nhắn trùng khi client gửi lại?
- [x] clientMessageId có unique constraint
- [ ] So nội dung giống nhau
- [ ] Chặn gửi lại
- [ ] Dùng giờ máy client
> Hai tin giống chữ vẫn có thể hợp lệ.

## Thứ tự tin trong một phòng nên dựa vào?
- [x] Số thứ tự do server cấp
- [ ] Đồng hồ điện thoại
- [ ] Độ dài tin
- [ ] Tên người gửi
> Server là nguồn chuẩn.

## Lúc nào báo "đã gửi" cho người gửi?
- [x] Sau khi đã lưu bền
- [ ] Ngay khi bấm nút
- [ ] Khi người nhận đọc
- [ ] Không bao giờ
> Tránh mất tin đã báo thành công.

## Người nhận offline thì?
- [x] Lưu tin, gửi push, đồng bộ khi kết nối lại
- [ ] Bỏ tin
- [ ] Giữ trong RAM mãi
- [ ] Báo lỗi 500
> Client hỏi tin sau số thứ tự cuối.

## Tải lịch sử chat nên phân trang kiểu?
- [x] Cursor theo số thứ tự
- [ ] Offset rất lớn
- [ ] Tải hết
- [ ] Ngẫu nhiên
> Ổn định khi tin mới đến.
