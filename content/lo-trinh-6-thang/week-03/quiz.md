---
title: Test tuần 3: Transaction, concurrency và dữ liệu đúng
---

## Chữ “A” trong ACID là gì?
- [x] Atomicity – hoặc làm hết hoặc không làm gì
- [ ] Availability
- [ ] Accuracy
- [ ] Authorization
> Atomicity: giao dịch là một khối không chia cắt.

## Tính Isolation đảm bảo điều gì?
- [x] Các giao dịch chạy đồng thời không làm lộ trạng thái dở dang cho nhau
- [ ] Dữ liệu không bao giờ mất
- [ ] Dữ liệu luôn đúng kiểu
- [ ] Giao dịch luôn nhanh
> Mức cô lập quyết định mức độ các giao dịch ‘thấy’ nhau.

## Durability nghĩa là?
- [x] Đã COMMIT thì dữ liệu được lưu bền, không mất khi sập nguồn
- [ ] Dữ liệu được mã hóa
- [ ] Giao dịch không thể ROLLBACK
- [ ] Bảng không thể bị xóa
> Nhờ WAL (write-ahead log) trong PostgreSQL.

## ROLLBACK làm gì?
- [x] Hủy mọi thay đổi của giao dịch hiện tại
- [ ] Lưu các thay đổi
- [ ] Xóa bảng
- [ ] Khóa bảng
> Dữ liệu trở lại trạng thái trước BEGIN.

## Dirty read là hiện tượng nào?
- [x] Đọc được dữ liệu của giao dịch khác chưa COMMIT
- [ ] Đọc cùng một dòng hai lần ra khác nhau
- [ ] Thấy thêm dòng mới giữa hai lần đọc
- [ ] Đọc dữ liệu bị hỏng đĩa
> PostgreSQL không bao giờ cho dirty read (kể cả READ UNCOMMITTED).

## Mức cô lập mặc định của PostgreSQL là?
- [x] READ COMMITTED
- [ ] READ UNCOMMITTED
- [ ] REPEATABLE READ
- [ ] SERIALIZABLE
> Mỗi câu lệnh thấy snapshot của dữ liệu đã commit tại thời điểm câu lệnh bắt đầu.

## Non-repeatable read là gì?
- [x] Đọc cùng một dòng hai lần trong một giao dịch nhưng giá trị khác nhau
- [ ] Đọc dữ liệu chưa commit
- [ ] Thấy thêm dòng mới
- [ ] Không đọc được dòng
> Do giao dịch khác đã UPDATE và COMMIT giữa hai lần đọc.

## Phantom read là gì?
- [x] Cùng một điều kiện truy vấn, lần sau xuất hiện thêm/mất dòng
- [ ] Đọc dữ liệu chưa commit
- [ ] Đọc cùng dòng ra giá trị khác
- [ ] Đọc dữ liệu đã xóa vật lý
> Tập dòng thỏa điều kiện thay đổi do INSERT/DELETE của giao dịch khác.

## Mức cô lập nào nghiêm ngặt nhất?
- [x] SERIALIZABLE
- [ ] READ COMMITTED
- [ ] READ UNCOMMITTED
- [ ] REPEATABLE READ
> SERIALIZABLE cho kết quả như thể các giao dịch chạy tuần tự.

## Deadlock xảy ra khi?
- [x] Hai giao dịch giữ khóa và chờ khóa của nhau
- [ ] Một giao dịch chạy quá lâu
- [ ] Bảng quá lớn
- [ ] Thiếu index
> PostgreSQL phát hiện và hủy một trong hai giao dịch.

## SELECT ... FOR UPDATE dùng để?
- [x] Khóa các dòng được chọn để giao dịch khác không sửa tới khi kết thúc
- [ ] Cập nhật dữ liệu
- [ ] Tạo index
- [ ] Sao chép bảng
> Thường dùng để tránh lost update khi đọc rồi mới ghi.

## SAVEPOINT có tác dụng gì?
- [x] Tạo điểm để ROLLBACK một phần giao dịch
- [ ] Commit một phần
- [ ] Tạo bản sao lưu
- [ ] Khóa bảng
> ROLLBACK TO SAVEPOINT hủy phần sau điểm đó, giao dịch vẫn tiếp tục.

## MVCC trong PostgreSQL có lợi ích chính nào?
- [x] Đọc không chặn ghi, ghi không chặn đọc
- [ ] Không cần COMMIT
- [ ] Không bao giờ deadlock
- [ ] Không cần index
> Mỗi dòng có nhiều phiên bản; mỗi giao dịch thấy phiên bản phù hợp snapshot.

## Chuyển tiền giữa hai tài khoản nên làm thế nào?
- [x] Đặt cả hai UPDATE trong cùng một giao dịch
- [ ] Chạy hai UPDATE riêng, không cần giao dịch
- [ ] Chạy UPDATE thứ hai trước
- [ ] Chỉ dùng SELECT
> Atomicity đảm bảo trừ và cộng cùng thành công hoặc cùng thất bại.
