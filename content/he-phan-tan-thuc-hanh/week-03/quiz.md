---
title: Test tuần 3: Nhất quán, thời gian và đồng thuận
---

## Vì sao không nên đo thời gian xử lý bằng hiệu hai UtcNow?
- [x] Giờ tường có thể bị chỉnh, nhảy lùi hoặc tiến
- [ ] UtcNow chậm hơn Stopwatch hàng nghìn lần
- [ ] UtcNow chỉ chính xác tới ngày
- [ ] UtcNow không dùng được trong async
> Dùng đồng hồ đơn điệu như Stopwatch.

## Rủi ro của "ai ghi sau thắng" theo thời gian là gì?
- [x] Âm thầm mất dữ liệu khi đồng hồ lệch
- [ ] Ghi hai lần tốn dung lượng
- [ ] Không đọc được dữ liệu
- [ ] Phải dừng hệ thống
> Máy có đồng hồ nhanh hơn luôn thắng dù ghi trước.

## N = 3, W = 2, R = 2 đảm bảo điều gì?
- [x] Tập đọc luôn có ít nhất một bản đã nhận lượt ghi gần nhất
- [ ] Chịu được 2 máy chết
- [ ] Không bao giờ có xung đột
- [ ] Đọc nhanh hơn R = 1
> Vì W + R > N nên hai tập giao nhau.

## Cụm đồng thuận 5 nút chịu được tối đa mấy nút chết?
- [x] 2
- [ ] 1
- [ ] 3
- [ ] 4
> Cần đa số là 3 nút còn sống.

## Vì sao khóa có thời hạn chưa đủ cho tính đúng đắn?
- [x] Tiến trình bị treo quá hạn rồi vẫn tiếp tục ghi
- [ ] Redis không hỗ trợ thời hạn
- [ ] Thời hạn luôn bằng 0
- [ ] Khóa không nhả được
> Cần fencing token để nơi lưu trữ từ chối lượt ghi cũ.

## Nhả khóa Redis bằng DEL mà không kiểm tra chủ gây lỗi gì?
- [x] Có thể nhả nhầm khóa đang thuộc về người khác
- [ ] Redis bị xóa toàn bộ
- [ ] Khóa không bao giờ hết hạn
- [ ] Không có lỗi nào
> Khóa của mình có thể đã hết hạn và người khác đã lấy.

## Mức CQRS nào phù hợp cho đa số dự án?
- [x] Cùng database, tách lớp ghi và truy vấn đọc trả DTO
- [ ] Kho đọc riêng cho mọi màn hình
- [ ] Event sourcing toàn hệ thống
- [ ] Mỗi bảng một service
> Chỉ lên mức cao hơn khi có số liệu chứng minh.

## Trong event sourcing, UNIQUE (thực thể, phiên bản) có vai trò gì?
- [x] Phát hiện hai người cùng ghi tiếp một phiên bản
- [ ] Tăng tốc truy vấn báo cáo
- [ ] Mã hóa sự kiện
- [ ] Xóa sự kiện cũ
> Đó là khóa lạc quan của chuỗi sự kiện.
