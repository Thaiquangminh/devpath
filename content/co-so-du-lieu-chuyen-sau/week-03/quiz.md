---
title: Test tuần 3: Transaction, khóa và độ bền
---

## Ở Read Committed, mẫu đọc ra rồi ghi số tuyệt đối gây ra gì?
- [x] Mất cập nhật khi hai người làm cùng lúc
- [ ] Deadlock khi hai người làm cùng lúc
- [ ] Đọc thấy dữ liệu chưa commit
- [ ] Lỗi 40001 và phải thử lại
> Dùng cập nhật tương đối có điều kiện hoặc FOR UPDATE. Không có lỗi nào được báo, nên khó phát hiện.

## Write skew là gì?
- [x] Hai transaction đọc chung, ghi hai dòng khác nhau và cùng phá một quy tắc
- [ ] Hai transaction cùng ghi một dòng, người sau đè lên người trước
- [ ] Một transaction đọc hai lần cùng điều kiện và thấy thêm dòng mới
- [ ] Hai transaction khóa chéo hai dòng và cùng chờ nhau mãi
> Chỉ Serializable hoặc khóa rõ ràng mới chặn được. Đè lên nhau là lost update; thấy thêm dòng là phantom.

## Nhận lỗi 40001 thì ứng dụng nên làm gì?
- [x] Chạy lại cả transaction từ đầu
- [ ] Thử lại câu lệnh vừa bị lỗi
- [ ] Báo người dùng dữ liệu bị hỏng
- [ ] Tăng thời gian chờ khóa
> Quyết định trước đó dựa trên ảnh chụp đã cũ. Transaction đã bị hủy nên không chạy tiếp riêng một câu được.

## ALTER TABLE rất nhanh vẫn có thể làm đứng hệ thống vì sao?
- [x] Nó chờ khóa và mọi truy vấn sau phải xếp hàng phía sau
- [ ] Nó sửa danh mục hệ thống nên khóa cả database
- [ ] Nó viết lại bảng sau khi đã báo xong
- [ ] Nó làm thống kê mất hiệu lực nên mọi kế hoạch đều chậm
> Đặt lock_timeout trước khi chạy. Phần chạy vẫn nhanh, cái hại nằm ở lúc chờ.

## SKIP LOCKED dùng để làm gì?
- [x] Nhiều worker lấy việc mà không trùng và không chờ nhau
- [ ] Đọc cả những dòng chưa commit để không phải chờ
- [ ] Báo lỗi ngay khi gặp dòng đang bị khóa
- [ ] Bỏ qua khóa để cập nhật dòng gấp
> Dòng đang bị người khác giữ thì bỏ qua, lấy dòng kế tiếp. Báo lỗi ngay là `NOWAIT`.

## Vì sao ghi WAL trước nhanh hơn ghi thẳng trang dữ liệu?
- [x] Ghi tuần tự một chỗ và gộp được nhiều commit
- [ ] WAL nằm trong RAM nên không phải chờ đĩa
- [ ] WAL được nén nhỏ hơn trang dữ liệu
- [ ] WAL ghi song song trên nhiều ổ đĩa
> Trang dữ liệu nằm rải rác, ghi sau khi rảnh. WAL vẫn phải `fsync` xuống đĩa ở mỗi commit.

## VACUUM thường có trả chỗ cho hệ điều hành không?
- [x] Hầu như không, chỗ được dùng lại trong bảng
- [ ] Có, trả lại ngay sau khi dọn xong
- [ ] Có, nhưng chỉ khi chạy tay thay vì tự động
- [ ] Không, trừ khi chạy kèm `ANALYZE`
> VACUUM FULL trả chỗ nhưng khóa cả bảng. Ngoại lệ duy nhất là các trang trống nằm đúng cuối file.

## Điều gì chặn VACUUM dọn dòng chết trên cả database?
- [x] Một transaction mở quá lâu
- [ ] Một bảng không có khóa chính
- [ ] Một index đang bị phình to
- [ ] Một truy vấn đang chờ khóa dòng
> Ảnh chụp cũ nhất quyết định mốc được dọn. Chờ khóa một lúc không sao; điều đáng ngại là ảnh chụp cũ sống lâu.

## Người dùng mở form 20 phút rồi lưu, muốn phát hiện ai đã sửa trước. Dùng?
- [x] Khóa lạc quan bằng cột version
- [ ] `FOR UPDATE` khi mở form
- [ ] Mức Repeatable Read
- [ ] `updated_at` ghi lúc lưu
> Không giữ khóa khi chờ người. Chỉ ghi `updated_at` mà không so với lúc mở form thì vẫn đè lên nhau.

## Read Committed chụp ảnh khi nào?
- [x] Mỗi câu lệnh
- [ ] Lúc `BEGIN`
- [ ] Câu lệnh đầu tiên
- [ ] Lúc commit
> Nên hai `SELECT` có thể khác nhau. Chụp một lần ở câu lệnh đầu là Repeatable Read.

## `SELECT` có bị `UPDATE` đang chạy chặn không?
- [x] Không, đọc phiên bản cũ
- [ ] Có, tới khi `UPDATE` commit
- [ ] Có, nếu cùng đọc dòng đó
- [ ] Không, đọc luôn bản mới
> MVCC cho đọc và ghi không chặn nhau. Bản mới chưa commit thì không ai khác thấy được.

## Lệnh nào chặn cả `SELECT`?
- [x] `ALTER TABLE` thêm cột
- [ ] `CREATE INDEX` thường
- [ ] `VACUUM` thường
- [ ] `UPDATE` cả bảng
> Nó lấy `ACCESS EXCLUSIVE`. `CREATE INDEX` thường chặn ghi nhưng vẫn cho đọc.

## Tránh DDL treo cả hệ thống vì chờ khóa bằng gì?
- [x] `lock_timeout` ngắn rồi thử lại
- [ ] `statement_timeout` thật dài
- [ ] Chạy DDL trong nhiều phiên
- [ ] `deadlock_timeout` ngắn
> Bỏ cuộc sớm để hàng đợi không dồn. `deadlock_timeout` chỉ dò vòng chờ, mà đây chỉ là một hàng dài.

## Commit trả về thành công khi nào với cấu hình mặc định?
- [x] WAL đã xuống đĩa
- [ ] Trang dữ liệu đã xuống đĩa
- [ ] WAL đã vào bộ nhớ đệm
- [ ] Replica đã nhận WAL
> Trang dữ liệu ghi sau. WAL mới vào bộ nhớ đệm mà đã báo là `synchronous_commit = off`.

## `fsync = off` trên production gây?
- [x] Có thể hỏng cả database
- [ ] Mất vài commit cuối
- [ ] Ghi chậm hơn trước
- [ ] Replica bị ngắt
> Khác hẳn `synchronous_commit = off`. Chỉ mất vài commit cuối là khi tắt `synchronous_commit`.

## Transaction ID gần cạn 2 tỉ mà không freeze thì sao?
- [x] Database ngừng nhận ghi
- [ ] Bộ đếm tự quay về 0
- [ ] Dòng cũ tự bị xóa
- [ ] Chuyển sang id 64 bit
> Cần VACUUM đóng băng dòng cũ. Nếu cứ quay về 0 thì dòng cũ thành “tương lai” và biến mất, nên nó dừng trước.

## `idle in transaction` kéo dài ảnh hưởng gì?
- [x] VACUUM không dọn được
- [ ] `SELECT` thường bị chặn
- [ ] WAL không được ghi
- [ ] Thống kê bị xóa
> Ảnh chụp cũ giữ dòng chết. `SELECT` thường chỉ bị chặn nếu phiên đó giữ khóa của lệnh đổi cấu trúc.

## Cần dọn bloat mà không khóa bảng lâu. Công cụ?
- [x] `pg_repack`
- [ ] `VACUUM FULL`
- [ ] `CLUSTER`
- [ ] `ANALYZE`
> Chép lại bảng với khóa ngắn. `VACUUM FULL` thu gọn được nhưng khóa bảng suốt lúc chạy.

## Hai người đặt cùng phòng, quy tắc “không có dòng nào trùng”. Chặn chắc?
- [x] Ràng buộc loại trừ
- [ ] `SELECT ... FOR UPDATE` trước
- [ ] `UNIQUE (phong, gio_bat_dau)`
- [ ] Cột `version` trên bảng đặt
> Không có dòng thì không khóa được. `UNIQUE` theo giờ bắt đầu không thấy hai lịch lệch giờ mà chồng nhau.

## CDC đọc thay đổi từ đâu?
- [x] WAL
- [ ] Trigger
- [ ] Bảng `pg_stat`
- [ ] Cột `updated_at`
> Giải mã logic từ nhật ký ghi. Dò theo `updated_at` bỏ sót dòng bị xóa và các lần đổi ở giữa.

## Chuyển tiền bằng hai câu `UPDATE` tương đối trong một transaction Read Committed. Còn thiếu gì để số dư không âm?
- [x] Điều kiện `balance >= $x` và kiểm tra số dòng
- [ ] Mức cô lập Serializable, nếu không sẽ sai
- [ ] Khóa cả bảng tài khoản trước khi trừ
- [ ] Đọc số dư trước bằng `SELECT` thường
> Cập nhật tương đối đã không bị mất. Chỉ còn phải chặn trừ quá tay, bằng điều kiện trong chính câu lệnh hoặc `CHECK (balance >= 0)`.

## Hai phiên chờ nhau đã 5 phút mà không có lỗi `40P01`. Kết luận?
- [x] Không phải deadlock, chỉ là chờ khóa thường
- [ ] PostgreSQL chưa kịp phát hiện deadlock
- [ ] Deadlock chỉ được báo khi một bên commit
- [ ] Tính năng phát hiện deadlock đang bị tắt
> Deadlock được phát hiện sau khoảng 1 giây. Chờ lâu nghĩa là có người giữ khóa mà chưa xong; dùng `pg_blocking_pids` để tìm.

## Mức cô lập cao nhất (Serializable) có làm mọi transaction chạy lần lượt không?
- [x] Không, chúng chạy song song và có thể bị hủy
- [ ] Có, nên thông lượng chỉ bằng một kết nối
- [ ] Có, nhưng chỉ với transaction có ghi
- [ ] Không, nó khóa mọi dòng đã đọc
> PostgreSQL theo dõi phụ thuộc và hủy bên gây xung đột với lỗi `40001`. Vì vậy ứng dụng phải có mã thử lại.

## Báo cáo 20 phút chạy trên máy chính bằng Repeatable Read. Ai chịu ảnh hưởng?
- [x] Bảng cập nhật nhiều, vì dòng chết dồn lại
- [ ] Mọi lệnh ghi, vì báo cáo giữ khóa dòng
- [ ] Không ai, vì báo cáo chỉ đọc
- [ ] Mọi lệnh đọc, vì chung một ảnh chụp
> Chỉ đọc không chặn ai, nhưng ảnh chụp cũ cản VACUUM suốt 20 phút. Báo cáo nặng nên chạy ở replica riêng.

## Kiểm tra "không trùng giờ" bằng `SELECT` rồi `INSERT` trong transaction. Hai người đặt cùng lúc vẫn trùng. Vì sao `FOR UPDATE` không cứu?
- [x] Chưa có dòng nào tồn tại để khóa
- [ ] `FOR UPDATE` chỉ khóa khi ở Serializable
- [ ] `INSERT` bỏ qua mọi khóa dòng
- [ ] `FOR UPDATE` hết hiệu lực sau câu lệnh
> Khóa dòng chỉ khóa được dòng đang có. Ràng buộc `EXCLUDE` kiểm tra cả dòng do người khác vừa chèn.

## Đặt `max_slot_wal_keep_size = 50GB`, slot CDC ngừng đọc quá lâu. Điều gì xảy ra?
- [x] Slot mất hiệu lực, phải đồng bộ lại từ đầu
- [ ] Database ngừng nhận ghi tới khi slot đọc tiếp
- [ ] WAL cũ được nén lại để slot đọc sau
- [ ] Slot tự nhảy tới vị trí mới, không mất gì
> Đây là đánh đổi có chủ đích: hy sinh một bản dẫn xuất để máy chính không đầy đĩa. Vẫn phải cảnh báo trước khi chạm mức.

## Job xóa theo lô 10.000 dòng nhưng đặt **tất cả** các lô trong một transaction. Mất lợi ích nào?
- [x] Dòng chết không dọn được cho tới khi xong
- [ ] Mỗi lô phải quét lại cả bảng từ đầu
- [ ] Index không được dùng khi xóa theo lô
- [ ] Không mất gì, vì vẫn chia nhỏ từng lô
> Phải commit sau **từng lô** thì khóa mới nhả, VACUUM mới dọn được và replica mới kịp theo.

## `last_autovacuum` của bảng là 3 tuần trước, bảng có 2% dòng chết. Có cần lo?
- [x] Chưa, tỉ lệ dòng chết còn thấp
- [ ] Có, autovacuum phải chạy hằng ngày
- [ ] Có, chắc chắn có transaction chặn nó
- [ ] Chưa, vì bảng sẽ tự dọn khi đọc
> Autovacuum chạy theo **lượng** dòng chết, không theo lịch. Xem kèm tuổi transaction id và tốc độ tăng của dòng chết.
