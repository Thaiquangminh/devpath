---
title: Test tuần 3: Transaction, khóa và độ bền
---

## Ở Read Committed, mẫu đọc ra rồi ghi số tuyệt đối gây ra gì?
- [x] Mất cập nhật khi hai người làm cùng lúc
- [ ] Deadlock luôn luôn
- [ ] Lỗi cú pháp
- [ ] Dirty read
> Dùng cập nhật tương đối có điều kiện hoặc FOR UPDATE.

## Write skew là gì?
- [x] Hai transaction đọc chung, ghi hai dòng khác nhau và cùng phá một quy tắc
- [ ] Hai transaction ghi cùng một dòng
- [ ] Đọc dữ liệu chưa commit
- [ ] Index bị lệch
> Chỉ Serializable hoặc khóa rõ ràng mới chặn được.

## Nhận lỗi 40001 thì ứng dụng nên làm gì?
- [x] Chạy lại cả transaction từ đầu
- [ ] Chạy lại câu lệnh cuối
- [ ] Bỏ qua
- [ ] Tăng RAM
> Quyết định trước đó dựa trên ảnh chụp đã cũ.

## ALTER TABLE rất nhanh vẫn có thể làm đứng hệ thống vì sao?
- [x] Nó chờ khóa và mọi truy vấn sau phải xếp hàng phía sau
- [ ] Nó luôn chép lại bảng
- [ ] Nó tắt WAL
- [ ] Nó xóa bộ đệm
> Đặt lock_timeout trước khi chạy.

## SKIP LOCKED dùng để làm gì?
- [x] Nhiều worker lấy việc mà không trùng và không chờ nhau
- [ ] Bỏ qua mọi khóa khi ghi
- [ ] Đọc dữ liệu chưa commit
- [ ] Tránh dùng index
> Dòng đang bị người khác giữ thì bỏ qua, lấy dòng kế tiếp.

## Vì sao ghi WAL trước nhanh hơn ghi thẳng trang dữ liệu?
- [x] Ghi tuần tự một chỗ và gộp được nhiều commit
- [ ] WAL nằm trong RAM
- [ ] WAL không cần fsync
- [ ] WAL được nén trước
> Trang dữ liệu nằm rải rác, ghi sau khi rảnh.

## VACUUM thường có trả chỗ cho hệ điều hành không?
- [x] Hầu như không, chỗ được dùng lại trong bảng
- [ ] Luôn trả hết
- [ ] Chỉ khi có index
- [ ] Chỉ khi tắt autovacuum
> VACUUM FULL trả chỗ nhưng khóa cả bảng.

## Điều gì chặn VACUUM dọn dòng chết trên cả database?
- [x] Một transaction mở quá lâu
- [ ] Có quá nhiều index
- [ ] Bảng không có khóa chính
- [ ] Dùng SSD
> Ảnh chụp cũ nhất quyết định mốc được dọn.
