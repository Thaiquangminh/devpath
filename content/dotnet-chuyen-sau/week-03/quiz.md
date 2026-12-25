---
title: Test tuần 3: Chẩn đoán ứng dụng đang chạy
---

## Việc nên làm trước khi khởi động lại một API đang treo?
- [x] Lấy dump hoặc stack của một máy để giữ bằng chứng
- [ ] Xóa log cũ
- [ ] Tăng số bản sao lên gấp 10
- [ ] Nâng cấp .NET
> Khởi động lại làm mất toàn bộ trạng thái cần để tìm nguyên nhân.

## Dấu hiệu đáng tin của rò rỉ bộ nhớ trong .NET?
- [x] Heap sau mỗi lần dọn gen 2 vẫn tăng đều khi tải ổn định
- [ ] Bộ nhớ tiến trình cao hơn 500 MB
- [ ] Gen 0 chạy nhiều lần
- [ ] Có dùng IMemoryCache
> Bộ nhớ cao có thể chỉ vì GC chưa cần trả lại.

## Lệnh nào cho biết ai đang giữ một đối tượng?
- [x] gcroot
- [ ] dumpheap -stat
- [ ] dotnet-counters
- [ ] syncblk
> gcroot in chuỗi tham chiếu từ gốc tới đối tượng.

## Trong flame graph CPU nên tìm gì?
- [x] Khối có bề ngang rộng
- [ ] Khối cao nhất
- [ ] Khối màu đỏ
- [ ] Khối ở dưới cùng
> Bề ngang là tỉ lệ thời gian CPU.

## Hàm async treo mà mọi stack luồng đều sạch thì dùng lệnh nào?
- [x] dumpasync
- [ ] clrstack -all
- [ ] syncblk
- [ ] dumpheap -stat
> Hàm async đang chờ không giữ luồng nào.

## ReDoS là gì?
- [x] Biểu thức chính quy quay lui bùng nổ khi gặp chuỗi độc hại
- [ ] Tấn công làm đầy ổ đĩa log
- [ ] Rò rỉ kết nối database
- [ ] Lỗi khi tuần tự hóa JSON
> Dùng NonBacktracking, giới hạn độ dài và thời gian.

## Vì sao không gắn user_id làm nhãn metric?
- [x] Tạo quá nhiều chuỗi thời gian
- [ ] Metric không nhận chuỗi
- [ ] Làm chậm GC
- [ ] Vi phạm cú pháp OpenTelemetry
> Mỗi tổ hợp nhãn là một chuỗi riêng; để id ở trace và log.

## Một cảnh báo gọi người trực dậy phải thỏa điều gì?
- [x] Cần người xử lý ngay và phản ánh ảnh hưởng tới người dùng
- [ ] CPU vượt 50%
- [ ] Có bất kỳ dòng log lỗi nào
- [ ] Xuất hiện ít nhất mỗi ngày một lần
> Cảnh báo không cần hành động làm người trực quen bỏ qua.
