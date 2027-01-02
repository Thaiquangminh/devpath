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
- [ ] Giao dịch song song được chạy lần lượt nên không bao giờ xung đột
- [ ] Mọi giao dịch đọc cùng một ảnh chụp cho tới khi nó kết thúc
- [ ] Ràng buộc được kiểm tra sau khi mọi giao dịch song song đã xong
> Mức cô lập quyết định mức độ các giao dịch ‘thấy’ nhau.

## Durability nghĩa là?
- [x] Đã COMMIT thì dữ liệu được lưu bền, không mất khi sập nguồn
- [ ] Đã COMMIT thì mọi replica đều đã nhận được dữ liệu đó
- [ ] Đã ghi xong câu lệnh thì dữ liệu còn lại dù chưa COMMIT
- [ ] Đã COMMIT thì không giao dịch nào sửa dòng đó được nữa
> Nhờ WAL (write-ahead log) trong PostgreSQL.

## ROLLBACK làm gì?
- [x] Hủy mọi thay đổi của giao dịch hiện tại
- [ ] Hoàn tác riêng câu lệnh cuối cùng của giao dịch
- [ ] Hủy thay đổi của cả giao dịch đã commit trước đó
- [ ] Hủy thay đổi nhưng vẫn giữ các khóa đã lấy
> Dữ liệu trở lại trạng thái trước BEGIN.

## Dirty read là hiện tượng nào?
- [x] Đọc được dữ liệu của giao dịch khác chưa COMMIT
- [ ] Đọc cùng một dòng hai lần ra hai giá trị đã commit
- [ ] Thấy thêm dòng mới đã commit giữa hai lần đọc
- [ ] Đọc bản đã commit cũ trong khi phiên khác đang sửa
> PostgreSQL không bao giờ cho dirty read (kể cả READ UNCOMMITTED).

## Mức cô lập mặc định của PostgreSQL là?
- [x] READ COMMITTED
- [ ] REPEATABLE READ
- [ ] READ UNCOMMITTED
- [ ] SERIALIZABLE
> Mỗi câu lệnh thấy snapshot của dữ liệu đã commit tại thời điểm câu lệnh bắt đầu.

## Non-repeatable read là gì?
- [x] Đọc cùng một dòng hai lần trong một giao dịch nhưng giá trị khác nhau
- [ ] Đọc dòng mà giao dịch khác đã sửa nhưng chưa commit
- [ ] Chạy lại một điều kiện thì thấy có thêm dòng mới
- [ ] Đọc hai dòng khác nhau ra hai giá trị mâu thuẫn
> Do giao dịch khác đã UPDATE và COMMIT giữa hai lần đọc.

## Phantom read là gì?
- [x] Cùng một điều kiện truy vấn, lần sau xuất hiện thêm/mất dòng
- [ ] Đọc lại cùng một dòng thấy giá trị cột đã bị đổi
- [ ] Thấy dòng do giao dịch khác chèn mà chưa commit
- [ ] Hai giao dịch sửa hai dòng khác nhau dựa trên cùng điều kiện
> Tập dòng thỏa điều kiện thay đổi do INSERT/DELETE của giao dịch khác.

## Mức cô lập nào nghiêm ngặt nhất?
- [x] SERIALIZABLE
- [ ] REPEATABLE READ
- [ ] READ COMMITTED
- [ ] SNAPSHOT
> SERIALIZABLE cho kết quả như thể các giao dịch chạy tuần tự.

## Deadlock xảy ra khi?
- [x] Hai giao dịch giữ khóa và chờ khóa của nhau
- [ ] Một giao dịch chờ khóa lâu hơn `lock_timeout` đã đặt
- [ ] Nhiều giao dịch cùng xếp hàng chờ một khóa duy nhất
- [ ] Một giao dịch mở quá lâu khiến VACUUM không dọn được
> PostgreSQL phát hiện và hủy một trong hai giao dịch.

## SELECT ... FOR UPDATE dùng để?
- [x] Khóa các dòng được chọn để giao dịch khác không sửa tới khi kết thúc
- [ ] Khóa cả bảng để giao dịch khác không đọc được cho tới khi xong
- [ ] Đọc dòng mới nhất, kể cả phần giao dịch khác chưa commit
- [ ] Khóa dòng để giao dịch khác không đọc được bằng SELECT thường
> Thường dùng để tránh lost update khi đọc rồi mới ghi.

## SAVEPOINT có tác dụng gì?
- [x] Tạo điểm để ROLLBACK một phần giao dịch
- [ ] Commit phần đã chạy để giữ lại dù phần sau bị lỗi
- [ ] Lưu trạng thái giao dịch để mở lại sau khi mất kết nối
- [ ] Tạo ảnh chụp mới để đọc dữ liệu giao dịch khác vừa commit
> ROLLBACK TO SAVEPOINT hủy phần sau điểm đó, giao dịch vẫn tiếp tục.

## MVCC trong PostgreSQL có lợi ích chính nào?
- [x] Đọc không chặn ghi, ghi không chặn đọc
- [ ] Ghi không chặn ghi, kể cả khi hai bên sửa cùng một dòng
- [ ] Đọc luôn thấy dữ liệu mới nhất, kể cả phần chưa commit
- [ ] Dòng cũ được dọn ngay khi giao dịch sửa nó commit
> Mỗi dòng có nhiều phiên bản; mỗi giao dịch thấy phiên bản phù hợp snapshot.

## Chuyển tiền giữa hai tài khoản nên làm thế nào?
- [x] Đặt cả hai UPDATE trong cùng một giao dịch
- [ ] Hai UPDATE ở hai giao dịch, lỗi thì chạy lại câu thứ hai
- [ ] Một giao dịch cho câu trừ, câu cộng chạy sau khi commit
- [ ] Đặt mỗi UPDATE sau một SAVEPOINT rồi commit riêng
> Atomicity đảm bảo trừ và cộng cùng thành công hoặc cùng thất bại.

## Chữ A trong ACID (Atomicity) đảm bảo gì?
- [x] Hoặc mọi thay đổi thành công, hoặc không gì cả
- [ ] Dữ liệu đã commit không bị mất khi hệ thống sập
- [ ] Giao dịch song song không thấy trạng thái dở dang của nhau
- [ ] Dữ liệu sau giao dịch thỏa mọi ràng buộc đã khai báo
> Atomicity là tính nguyên tử của transaction.

## Chữ D trong ACID (Durability) đảm bảo gì?
- [x] Đã commit thì không mất dù hệ thống sập
- [ ] Ghi hết hoặc không ghi gì khi lỗi xảy ra giữa chừng
- [ ] Dữ liệu vẫn đọc được liên tục khi một máy bị sập
- [ ] Đã chạy xong câu lệnh thì dữ liệu còn, dù chưa commit
> PostgreSQL dùng WAL để đảm bảo điều này.

## Sau khi một câu lệnh lỗi trong transaction PostgreSQL thì sao?
- [x] Transaction bị aborted cho tới khi ROLLBACK
- [ ] Câu lỗi bị bỏ qua, các câu sau vẫn chạy bình thường
- [ ] PostgreSQL tự ROLLBACK rồi mở giao dịch mới cho các câu sau
- [ ] COMMIT lúc này vẫn lưu các câu chạy trước câu lỗi
> Mọi lệnh sau đó đều bị từ chối, trừ khi dùng savepoint.

## Vì sao không nên gọi HTTP bên ngoài khi đang mở transaction?
- [x] Giữ khóa và kết nối lâu, dễ nghẽn
- [ ] Lời gọi HTTP sẽ bị chạy lại khi database phải rollback
- [ ] Kết nối bị trả về pool trong lúc đang chờ HTTP
- [ ] Lời gọi HTTP làm PostgreSQL hạ mức cách ly của giao dịch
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
- [ ] Lost update
- [ ] Phantom read
> Có giao dịch khác commit ở giữa hai lần đọc.

## Ở mức Serializable, ứng dụng cần chuẩn bị điều gì?
- [x] Retry khi gặp lỗi 40001
- [ ] Lấy `FOR UPDATE` cho mọi dòng trước khi đọc
- [ ] Đặt `lock_timeout` để không bao giờ bị lỗi `40001`
- [ ] Bắt lỗi `23505` rồi chạy lại riêng câu lệnh lỗi
> Lỗi serialization failure là bình thường ở mức này.

## Deadlock là gì?
- [x] Hai giao dịch chờ khóa của nhau, không ai đi tiếp
- [ ] Một giao dịch chờ khóa của giao dịch mở quá lâu
- [ ] Nhiều giao dịch xếp hàng sau cùng một dòng đang bị khóa
- [ ] Hai giao dịch cùng ghi đè một dòng và mất một thay đổi
> PostgreSQL phát hiện và hủy một bên (40P01).

## Cách giảm deadlock khi cập nhật nhiều dòng là gì?
- [x] Luôn khóa các dòng theo cùng một thứ tự
- [ ] Dùng Serializable để hai bên không còn phải lấy khóa
- [ ] Đặt `lock_timeout` ngắn để vòng chờ không hình thành
- [ ] Chia mỗi dòng cập nhật sang một câu trong cùng giao dịch
> Thứ tự nhất quán loại bỏ vòng chờ.

## SELECT ... FOR UPDATE SKIP LOCKED hữu ích cho việc gì?
- [x] Nhiều worker lấy việc từ hàng đợi
- [ ] Báo cáo cần đọc đủ mọi dòng, kể cả dòng đang khóa
- [ ] Trang sửa hồ sơ cần báo ngay khi có người đang sửa
- [ ] Chuyển tiền cần khóa đủ cả hai tài khoản
> Worker bỏ qua dòng đang bị worker khác giữ.

## Muốn xem phiên nào đang chờ khóa, xem view nào?
- [x] pg_stat_activity và pg_locks
- [ ] pg_stat_user_tables và pg_stats
- [ ] pg_stat_statements và pg_indexes
- [ ] pg_stat_database và pg_constraint
> Hai view này cho biết ai đang chờ và ai đang giữ.

## Optimistic concurrency phát hiện xung đột bằng cách nào?
- [x] UPDATE kèm điều kiện version, 0 dòng là xung đột
- [ ] Lấy `FOR UPDATE` khi mở form, ai đến sau sẽ nhận lỗi
- [ ] Đọc lại version ngay trước khi ghi rồi ghi đè giá trị mới
- [ ] So `updated_at` do đồng hồ của client gửi lên
> Không khóa trước, chỉ kiểm tra lúc ghi.

## Khi nào nên chọn pessimistic thay vì optimistic?
- [x] Tranh chấp cao trên cùng dữ liệu
- [ ] Người dùng mở form rất lâu
- [ ] Hầu như không ai sửa trùng
- [ ] Chỉ có thao tác đọc
> Khóa trước tránh phải retry liên tục.

## Lost update xảy ra khi nào?
- [x] Hai bên cùng đọc, tính rồi ghi đè lên nhau
- [ ] Server sập trước khi giao dịch kịp commit
- [ ] Một bên đọc dữ liệu bên kia chưa commit
- [ ] Hai bên khóa hai dòng theo thứ tự ngược nhau
> Lần ghi sau xóa mất thay đổi của lần ghi trước.

## Câu lệnh nào trừ tồn kho an toàn khi có nhiều request?
- [x] UPDATE p SET qty = qty - 1 WHERE id = $1 AND qty > 0
- [ ] SELECT qty rồi UPDATE p SET qty = giá trị tính ở code
- [ ] UPDATE p SET qty = qty - 1 WHERE id = $1
- [ ] SELECT qty ... WHERE qty > 0 rồi UPDATE p SET qty = qty - 1
> Kiểm tra và trừ trong cùng một câu lệnh nguyên tử.

## Idempotency-Key nên được tạo thế nào?
- [x] Client sinh một lần cho mỗi thao tác logic
- [ ] Client sinh key mới cho mỗi lần retry
- [ ] Client dùng một key cho suốt phiên đăng nhập
- [ ] Server sinh key khi nhận được request
> Retry phải gửi lại đúng key cũ.

## Vì sao "kiểm tra key rồi mới chèn" trong code không đủ?
- [x] Hai request song song cùng thấy chưa có
- [ ] Câu SELECT không thấy dòng đã commit ở kết nối khác
- [ ] Chỉ số duy nhất bị tắt trong lúc đang SELECT
- [ ] Lần retry luôn tới một instance không có dữ liệu
> Để UNIQUE constraint phân xử race condition.

## DbContext nên có lifetime nào trong web API?
- [x] Scoped, mỗi request một instance
- [ ] Singleton, dùng chung toàn ứng dụng
- [ ] Transient, mỗi lần tiêm một instance
- [ ] Một instance cho mỗi người dùng
> DbContext không thread-safe và nên sống ngắn.

## AsNoTracking() phù hợp khi nào?
- [x] Truy vấn chỉ đọc, không sửa entity
- [ ] Truy vấn lấy entity để sửa rồi SaveChanges
- [ ] Khi muốn khóa dòng trong lúc đang đọc
- [ ] Khi cần concurrency token phát hiện ghi đè
> Bỏ tracking để đỡ tốn RAM và CPU.

## Nguyên nhân hay gặp làm cạn connection pool là gì?
- [x] Giữ kết nối quá lâu hoặc không dispose
- [ ] Đọc quá nhiều dòng trong một truy vấn AsNoTracking
- [ ] Đăng ký DbContext với lifetime scoped trong web API
- [ ] Truyền CancellationToken vào truy vấn đang chạy
> Pool có giới hạn, kết nối không trả về thì request sau phải chờ.

## Kho còn 1 món, hai người cùng mua. Câu nào bảo đảm không bán âm?
- [x] `UPDATE ... SET qty = qty - 1 WHERE qty >= 1`
- [ ] `SELECT qty` rồi `UPDATE ... SET qty = 0`
- [ ] `SELECT qty` trong Repeatable Read rồi báo đã bán
- [ ] `UPDATE ... SET qty = qty - 1`
> Điều kiện và phép trừ nằm trong cùng một câu; kiểm số dòng bị sửa.

## Transaction gọi cổng thanh toán mất 3 giây trong khi giữ khóa dòng. Vấn đề chính?
- [ ] PostgreSQL tự commit transaction sau đúng một giây chờ
- [ ] Mức cách ly bị đổi thành Serializable
- [ ] Lời gọi HTTP sẽ được rollback cùng dữ liệu
- [x] Giữ khóa và kết nối lâu, người khác phải chờ
> Transaction nên ngắn; việc gọi ngoài đưa ra khỏi nó.

## Ứng dụng nhận lỗi `40P01`. Ngoài việc thử lại, nên xem xét gì?
- [x] Thứ tự lấy khóa giữa các đoạn code
- [ ] Collation của cơ sở dữ liệu
- [ ] Số cột trong câu `SELECT`
- [ ] Kiểu dữ liệu của khóa chính
> Deadlock do vòng chờ; khóa theo cùng một thứ tự thì hết.

## Trang sửa hồ sơ được mở lâu rồi mới lưu, hiếm khi hai người sửa cùng lúc. Chọn gì?
- [ ] `FOR UPDATE` suốt lúc mở trang
- [x] Cột `version` (optimistic)
- [ ] Advisory lock theo người dùng
- [ ] Mức Serializable cho mọi request
> Không giữ khóa khi người dùng đang nghĩ; phát hiện xung đột lúc lưu.

## Nút "Thanh toán" bị bấm hai lần do mạng chậm. Biện pháp đúng ở server?
- [ ] Cho server chờ 5 giây trước khi xử lý mỗi request
- [ ] Khóa nút bằng JavaScript là đủ
- [ ] Chạy request ở Repeatable Read
- [x] Idempotency key kèm ràng buộc duy nhất
> Client có thể gửi lại bất cứ lúc nào; server phải nhận ra cùng một thao tác.

## Muốn bỏ một bước phụ bị lỗi mà vẫn giữ phần chính của transaction. Dùng gì?
- [ ] `ROLLBACK` rồi `COMMIT`
- [ ] `SET lock_timeout`
- [ ] `COMMIT` hai lần
- [x] `SAVEPOINT` và `ROLLBACK TO`
> Savepoint cho phép quay lại một điểm giữa transaction.

## Báo cáo đọc nhiều lần trong một transaction cần số liệu nhất quán. Mức nào hợp?
- [ ] Read Uncommitted
- [ ] Autocommit từng câu
- [x] Repeatable Read
- [ ] Read Committed
> Repeatable Read giữ một ảnh chụp cho cả transaction.

## Đọc một dòng đang bị phiên khác `UPDATE` chưa commit bằng `SELECT` thường. Kết quả?
- [x] Đọc ngay được giá trị đã commit trước đó
- [ ] Chờ tới khi phiên kia commit mới đọc được
- [ ] Báo lỗi `55P03` ngay lập tức
- [ ] Đọc được giá trị mới chưa commit
> Nhờ MVCC, đọc thường không bị chặn và không thấy dữ liệu dở dang.

## Gọi API thanh toán thành công rồi transaction rollback. Kết quả?
- [ ] Cổng thanh toán tự hoàn tiền cho khách
- [ ] Rollback hủy luôn cả lời gọi bên ngoài
- [x] Tiền đã trừ nhưng database không ghi nhận
- [ ] Database giữ lại riêng dòng thanh toán
> Hiệu ứng ngoài database không rollback được.

## Mức nào của PostgreSQL chặn được write skew?
- [x] Serializable
- [ ] Repeatable Read
- [ ] Read Committed
- [ ] Read Uncommitted
> Repeatable Read vẫn cho write skew.

## `FOR UPDATE SKIP LOCKED` khác `NOWAIT` ở đâu?
- [ ] Một bên khóa bảng, một bên chỉ khóa dòng
- [x] Một bên bỏ qua dòng khóa, một bên báo lỗi
- [ ] Một bên chờ lâu hơn, một bên chờ ngắn hơn
- [ ] Một bên dùng cho đọc, một bên dùng cho ghi
> Cả hai đều không chờ.

## Vì sao nên khóa dòng theo thứ tự cố định?
- [ ] Giúp PostgreSQL bỏ qua việc khóa
- [ ] Cho phép đọc dữ liệu chưa commit
- [ ] Làm transaction dùng ít bộ nhớ hơn
- [x] Không tạo được vòng chờ lẫn nhau
> Deadlock cần một chu trình chờ.

## Người dùng mở form 10 phút rồi lưu. Vì sao không dùng `FOR UPDATE` suốt?
- [x] Giữ khóa và kết nối quá lâu cho một người
- [ ] `FOR UPDATE` tự hết hiệu lực sau một phút
- [ ] Khóa dòng làm người khác không đọc được
- [ ] Chỉ dùng được cho bảng không có index
> Dùng version lạc quan.

## Tiến trình chết khi đang giữ khóa dòng. Khóa ra sao?
- [ ] Giữ mãi tới khi khởi động lại server
- [ ] Chuyển sang cho phiên đang chờ lâu nhất commit
- [x] Được nhả khi transaction bị hủy
- [ ] Chỉ nhả khi quản trị viên chạy `VACUUM`
> Mất kết nối thì server rollback, dù có thể trễ một lúc.

## `ON CONFLICT DO NOTHING` không trả dòng nào. Nghĩa là?
- [ ] Transaction đã bị hủy
- [ ] Câu lệnh bị lỗi cú pháp
- [ ] Bảng đang bị khóa toàn bộ
- [x] Đã có bản ghi trùng khóa
> Dùng kết quả này để biết ai là người đến trước.

## Thử lại lỗi `40001` nên kèm gì?
- [ ] Đổi sang mức cô lập thấp hơn
- [x] Giới hạn số lần và chờ ngẫu nhiên
- [ ] Chỉ chạy lại câu lệnh cuối cùng
- [ ] Lặp vô hạn cho tới khi thành công
> Chạy lại cả transaction.
