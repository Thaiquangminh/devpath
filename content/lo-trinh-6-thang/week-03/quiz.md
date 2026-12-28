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

## Chữ A trong ACID (Atomicity) đảm bảo gì?
- [x] Hoặc mọi thay đổi thành công, hoặc không gì cả
- [ ] Dữ liệu đã commit không bao giờ bị mất
- [ ] Giao dịch song song không thấy dở dang của nhau
- [ ] Mọi truy vấn đều chạy dưới một giây
> Atomicity là tính nguyên tử của transaction.

## Chữ D trong ACID (Durability) đảm bảo gì?
- [x] Đã commit thì không mất dù hệ thống sập
- [ ] Giao dịch luôn chạy đúng thứ tự gửi
- [ ] Ràng buộc được kiểm tra trước khi đọc
- [ ] Giao dịch dài tự động bị hủy
> PostgreSQL dùng WAL để đảm bảo điều này.

## Sau khi một câu lệnh lỗi trong transaction PostgreSQL thì sao?
- [x] Transaction bị aborted cho tới khi ROLLBACK
- [ ] Câu lỗi bị bỏ qua, các câu sau chạy bình thường
- [ ] Transaction tự động được COMMIT
- [ ] Kết nối bị đóng ngay lập tức
> Mọi lệnh sau đó đều bị từ chối, trừ khi dùng savepoint.

## Vì sao không nên gọi HTTP bên ngoài khi đang mở transaction?
- [x] Giữ khóa và kết nối lâu, dễ nghẽn
- [ ] HTTP sẽ tự rollback transaction
- [ ] PostgreSQL chặn mọi lời gọi mạng
- [ ] Isolation level bị hạ xuống
> Độ trễ bên ngoài kéo dài thời gian giữ khóa.

## Isolation level mặc định của PostgreSQL là gì?
- [x] Read Committed
- [ ] Read Uncommitted
- [ ] Repeatable Read
- [ ] Serializable
> Mỗi câu lệnh thấy dữ liệu đã commit trước khi nó bắt đầu.

## Đọc cùng một dòng hai lần trong một transaction ra hai giá trị là hiện tượng gì?
- [x] Non-repeatable read
- [ ] Dirty read
- [ ] Deadlock
- [ ] Phantom read
> Có giao dịch khác commit ở giữa hai lần đọc.

## Ở mức Serializable, ứng dụng cần chuẩn bị điều gì?
- [x] Retry khi gặp lỗi 40001
- [ ] Tắt mọi index của bảng
- [ ] Tự khóa toàn bộ database
- [ ] Bỏ hết ràng buộc UNIQUE
> Lỗi serialization failure là bình thường ở mức này.

## Deadlock là gì?
- [x] Hai giao dịch chờ khóa của nhau, không ai đi tiếp
- [ ] Một truy vấn chạy quá lâu do thiếu index nên bị hủy giữa chừng
- [ ] Connection pool hết kết nối rảnh
- [ ] Giao dịch đọc dữ liệu chưa commit
> PostgreSQL phát hiện và hủy một bên (40P01).

## Cách giảm deadlock khi cập nhật nhiều dòng là gì?
- [x] Luôn khóa các dòng theo cùng một thứ tự
- [ ] Luôn khóa theo thứ tự ngẫu nhiên
- [ ] Giữ transaction mở lâu hơn
- [ ] Hạ mức isolation xuống Read Uncommitted
> Thứ tự nhất quán loại bỏ vòng chờ.

## SELECT ... FOR UPDATE SKIP LOCKED hữu ích cho việc gì?
- [x] Nhiều worker lấy việc từ hàng đợi
- [ ] Đọc báo cáo tổng hợp cả bảng
- [ ] Xóa dữ liệu trùng lặp
- [ ] Cập nhật thống kê planner
> Worker bỏ qua dòng đang bị worker khác giữ.

## Muốn xem phiên nào đang chờ khóa, xem view nào?
- [x] pg_stat_activity và pg_locks
- [ ] pg_indexes và pg_views
- [ ] pg_tables và pg_type
- [ ] pg_stats và pg_constraint
> Hai view này cho biết ai đang chờ và ai đang giữ.

## Optimistic concurrency phát hiện xung đột bằng cách nào?
- [x] UPDATE kèm điều kiện version, 0 dòng là xung đột
- [ ] Khóa dòng ngay lúc người dùng mở form và giữ tới khi bấm lưu
- [ ] Khóa cả bảng trước mỗi lần cập nhật
- [ ] So sánh thời gian đồng hồ của client
> Không khóa trước, chỉ kiểm tra lúc ghi.

## Khi nào nên chọn pessimistic thay vì optimistic?
- [x] Tranh chấp cao trên cùng dữ liệu
- [ ] Người dùng mở form rất lâu
- [ ] Hầu như không ai sửa trùng
- [ ] Chỉ có thao tác đọc
> Khóa trước tránh phải retry liên tục.

## Lost update xảy ra khi nào?
- [x] Hai bên cùng đọc, tính rồi ghi đè lên nhau
- [ ] Server bị sập đúng lúc giao dịch chưa kịp commit xuống đĩa
- [ ] Index chưa được cập nhật kịp
- [ ] Client mất mạng khi đang đọc
> Lần ghi sau xóa mất thay đổi của lần ghi trước.

## Câu lệnh nào trừ tồn kho an toàn khi có nhiều request?
- [x] UPDATE p SET qty = qty - 1 WHERE id = $1 AND qty > 0
- [ ] SELECT qty rồi UPDATE p SET qty = giá trị tính ở code
- [ ] DELETE dòng rồi INSERT lại với số lượng mới
- [ ] UPDATE p SET qty = 0 WHERE id = $1
> Kiểm tra và trừ trong cùng một câu lệnh nguyên tử.

## Idempotency-Key nên được tạo thế nào?
- [x] Client sinh một lần cho mỗi thao tác logic
- [ ] Client sinh key mới ở mỗi lần retry
- [ ] Server dùng chung một key cho mọi request
- [ ] Lấy từ địa chỉ IP của client
> Retry phải gửi lại đúng key cũ.

## Vì sao "kiểm tra key rồi mới chèn" trong code không đủ?
- [x] Hai request song song cùng thấy chưa có
- [ ] Database không cho đọc trước khi chèn
- [ ] Key kiểu uuid không so sánh được
- [ ] Câu SELECT sẽ tự tạo ra key
> Để UNIQUE constraint phân xử race condition.

## DbContext nên có lifetime nào trong web API?
- [x] Scoped, mỗi request một instance
- [ ] Singleton, dùng chung toàn app
- [ ] Static, tạo lúc khởi động
- [ ] Một instance cho mỗi người dùng
> DbContext không thread-safe và nên sống ngắn.

## AsNoTracking() phù hợp khi nào?
- [x] Truy vấn chỉ đọc, không sửa entity
- [ ] Khi cần SaveChanges ngay sau đó
- [ ] Khi muốn khóa dòng để cập nhật
- [ ] Khi cần phát hiện xung đột ghi
> Bỏ tracking để đỡ tốn RAM và CPU.

## Nguyên nhân hay gặp làm cạn connection pool là gì?
- [x] Giữ kết nối quá lâu hoặc không dispose
- [ ] Dùng AsNoTracking cho truy vấn đọc
- [ ] Truyền CancellationToken vào truy vấn
- [ ] Đặt DbContext với lifetime scoped
> Pool có giới hạn, kết nối không trả về thì request sau phải chờ.
