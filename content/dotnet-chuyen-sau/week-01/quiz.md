---
title: Test tuần 1: Runtime và bộ nhớ
---

## Vì sao các request đầu tiên sau khi triển khai thường chậm?
- [x] Mã còn ở Tier 0, các pool và cache chưa nóng
- [ ] GC chỉ chạy lúc khởi động
- [ ] Kestrel giới hạn tốc độ lúc đầu
- [ ] C# được thông dịch hoàn toàn
> Làm nóng trước khi báo readiness giúp giảm hiện tượng này.

## Chi phí của một lần GC chủ yếu tỉ lệ với gì?
- [x] Số đối tượng còn sống phải đi qua
- [ ] Số đối tượng đã chết
- [ ] Số dòng mã
- [ ] Số request đang chờ
> Rác chết sớm rất rẻ; cache lớn sống lâu mới đắt.

## Container bị diệt với mã 137 và không có OutOfMemoryException. Điều gì có khả năng nhất?
- [x] Tổng bộ nhớ tiến trình vượt giới hạn của container
- [ ] Ứng dụng tự thoát bình thường
- [ ] Lỗi cú pháp cấu hình
- [ ] Database từ chối kết nối
> Bộ nhớ ngoài heap như stack luồng và bộ đệm native cũng được tính.

## Span khác Memory ở điểm nào?
- [x] Span không giữ được qua await và không làm trường của class
- [ ] Span chậm hơn Memory
- [ ] Span chỉ dùng cho chuỗi
- [ ] Memory luôn chép dữ liệu
> Span là ref struct, chỉ sống trên stack.

## Mảng mượn từ ArrayPool cần lưu ý gì?
- [x] Có thể dài hơn yêu cầu và còn dữ liệu cũ
- [ ] Luôn được xóa sạch
- [ ] Luôn đúng kích thước yêu cầu
- [ ] Tự trả về pool khi hết phạm vi
> Phải tự Return trong finally và chỉ dùng phần đã ghi.

## Hai kết quả benchmark chênh nhau ít hơn sai số thì kết luận gì?
- [x] Coi như bằng nhau
- [ ] Bản nhỏ hơn chắc chắn nhanh hơn
- [ ] Benchmark bị hỏng
- [ ] Cần đổi ngôn ngữ
> Chọn bản dễ đọc hơn.

## Hàm chiếm 10% thời gian request, làm nhanh gấp đôi thì request giảm bao nhiêu?
- [x] Khoảng 5%
- [ ] 50%
- [ ] 10%
- [ ] 20%
> 0,9 + 0,1/2 = 0,95.

## Native AOT phù hợp nhất với trường hợp nào?
- [x] Hàm serverless hoặc công cụ dòng lệnh cần khởi động nhanh
- [ ] Ứng dụng nạp plugin động lúc chạy
- [ ] Ứng dụng dựa nhiều vào reflection
- [ ] Mọi API đang dùng MVC và EF Core
> AOT không nạp được assembly động và hạn chế reflection.
