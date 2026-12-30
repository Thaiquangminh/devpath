---
title: Test tuần 4: Vận hành database
---

## Thêm cột có giá trị mặc định là hằng số trên bảng lớn thì sao?
- [x] Tức thì, nhưng vẫn cần khóa trong chốc lát
- [ ] Viết lại cả bảng trong lúc giữ khóa mạnh
- [ ] Tức thì và không cần khóa nào
- [ ] Tức thì, nhưng dòng cũ nhận NULL
> Default thay đổi theo từng dòng như gen_random_uuid mới phải viết lại. Phải viết lại là hành vi trước PostgreSQL 11.

## Vì sao dùng NOT VALID rồi VALIDATE?
- [x] Bước quét dữ liệu cũ không chặn đọc ghi
- [ ] Dữ liệu cũ sai được sửa cho đúng
- [ ] Hai lệnh chạy nhanh hơn một lệnh
- [ ] Dòng mới chưa bị kiểm tới khi validate
> Dòng mới bị kiểm tra ngay từ bước đầu. Tổng thời gian không ngắn hơn, chỉ là khóa nhẹ hơn trong lúc quét.

## PITR cần những gì?
- [x] Một bản sao gốc và toàn bộ WAL từ lúc đó
- [ ] Một bản `pg_dump` và toàn bộ WAL từ lúc đó
- [ ] Một replica đang chạy và log truy vấn
- [ ] Hai bản `pg_dump` trước và sau thời điểm
> Phát lại WAL tới đúng thời điểm mong muốn. `pg_dump` là dữ liệu logic nên WAL không phát lại lên nó được.

## Có người xóa nhầm bảng, nên khôi phục ở đâu?
- [x] Ra máy khác rồi lấy riêng bảng đó về
- [ ] Đè lên máy chính về trước lúc xóa
- [ ] Trên replica, vì ở đó còn bảng
- [ ] Vào một schema khác của máy chính
> Đè lên là mất mọi thứ ghi sau thời điểm đó. PITR làm trên cả cụm nên không khôi phục riêng vào một schema được.

## Split brain là gì?
- [x] Hai máy cùng tưởng mình là máy chính và cùng nhận ghi
- [ ] Một máy chính chia dữ liệu cho hai replica bị lệch nhau
- [ ] Hai transaction cùng ghi một dòng trên một máy
- [ ] Replica mất kết nối nên phục vụ dữ liệu cũ
> Phải cô lập máy cũ trước khi thăng cấp máy mới. Replica cũ chỉ đọc trễ; nguy hiểm là khi cả hai cùng nhận ghi.

## Lý do tốt nhất để phân vùng theo thời gian?
- [x] Xóa dữ liệu cũ tức thì bằng cách bỏ cả phân vùng
- [ ] Mọi truy vấn nhanh hơn vì bảng nhỏ đi
- [ ] Ghi nhanh hơn vì chia ra nhiều máy
- [ ] Ràng buộc duy nhất kiểm nhanh hơn
> Truy vấn không lọc theo cột phân vùng còn chậm hơn. Phân vùng vẫn nằm trên một máy, chia ra nhiều máy là sharding.

## 20 pod dùng Npgsql với cấu hình pool mặc định có thể mở bao nhiêu kết nối?
- [x] Tới 2.000
- [ ] Tới 100
- [ ] Tới 200
- [ ] Tới 20
> Mặc định Maximum Pool Size là 100 cho mỗi pod. 100 là giới hạn của mỗi pool, mà mỗi pod có pool riêng.

## PgBouncer chế độ transaction không dùng được với gì?
- [x] SET theo phiên và advisory lock theo phiên
- [ ] `SET LOCAL` và khóa theo transaction
- [ ] Transaction có nhiều câu lệnh
- [ ] Truy vấn có tham số `$1`
> Mỗi transaction có thể chạy trên một kết nối thật khác nhau. `SET LOCAL` và `pg_advisory_xact_lock` chính là cách thay thế đúng.

## Đổi `int` sang `bigint` trên bảng lớn bằng `ALTER COLUMN TYPE` thì sao?
- [x] Viết lại cả bảng và khóa lâu
- [ ] Tức thì vì `bigint` rộng hơn `int`
- [ ] Chạy nền, không chặn đọc ghi
- [ ] Báo lỗi nếu cột là khóa chính
> Cần cột mới và chép theo lô. Nới `varchar` thì tức thì, còn `int` sang `bigint` đổi số byte lưu trên đĩa.

## Mã mới ghi cả hai cột. Bước tiếp theo?
- [x] Chép dữ liệu cũ theo lô
- [ ] Chuyển đọc sang cột mới
- [ ] Bỏ cột cũ
- [ ] Đặt `NOT NULL` cho cột mới
> Rồi mới chuyển đọc. Chuyển đọc ngay thì các dòng cũ chưa chép sẽ hiện trống.

## RTO là gì?
- [x] Được ngừng bao lâu
- [ ] Được mất bao nhiêu dữ liệu
- [ ] Bao lâu sao lưu một lần
- [ ] Bao lâu phát hiện sự cố
> RPO mới nói về dữ liệu. Phát hiện chậm cũng ăn vào RTO, nhưng nó không phải định nghĩa.

## `pg_dump` khi ứng dụng đang ghi cho kết quả gì?
- [x] Ảnh nhất quán lúc bắt đầu
- [ ] Ảnh nhất quán lúc kết thúc
- [ ] Mỗi bảng ở một thời điểm
- [ ] Lỗi, vì phải ngừng ghi trước
> Nó dùng một snapshot. Ghi vẫn chạy bình thường, chỉ là phần ghi sau lúc bắt đầu không có trong file.

## Bản sao lưu để cùng tài khoản với production. Rủi ro?
- [x] Bị xóa cùng khi tài khoản bị chiếm
- [ ] Khôi phục chậm hơn khác tài khoản
- [ ] Không sao lưu được khi đang ghi
- [ ] Bản sao bị lệch phiên bản
> Tách tài khoản hoặc vùng. Cùng tài khoản thì khôi phục còn nhanh hơn, cái giá là chung số phận.

## Muốn có đường lùi khi ai đó chạy lệnh phá hủy, ngoài sao lưu?
- [x] Replica cố ý trễ
- [ ] Replica đồng bộ
- [ ] Thêm index dự phòng
- [ ] Bật `synchronous_commit`
> Có thời gian dừng trước khi lệnh tới. Replica đồng bộ nhận lệnh phá hủy ngay lập tức.

## Replica tăng sức gì?
- [x] Đọc
- [ ] Ghi
- [ ] Cả đọc lẫn ghi
- [ ] Dung lượng lưu trữ
> Mọi máy vẫn phải ghi toàn bộ. Dung lượng cũng không tăng, vì máy nào cũng giữ bản đầy đủ.

## Streaming replication khác logical ở điểm nào?
- [x] Chép nguyên cả cụm ở mức vật lý
- [ ] Chạy được giữa hai phiên bản lớn
- [ ] Chép được sequence nhưng bỏ cấu trúc
- [ ] Cho phép ghi ở cả hai đầu
> Logical mới chọn được bảng. Chạy khác phiên bản là lợi thế của logical.

## PgBouncer chế độ transaction trả kết nối khi nào?
- [x] Sau mỗi transaction
- [ ] Khi khách ngắt kết nối
- [ ] Sau mỗi câu lệnh
- [ ] Khi hết `idle_timeout`
> Vì vậy trạng thái phiên không giữ được. Khi khách ngắt là chế độ session, sau mỗi câu là chế độ statement.

## Trước khi chia shard nên thử gì trước?
- [x] Sửa truy vấn, index, cache, máy lớn hơn
- [ ] Thêm replica để chia lượt ghi
- [ ] Chuyển sang NoSQL có sẵn sharding
- [ ] Tăng `max_connections` thật cao
> Shard rất đắt để vận hành. Đổi sang NoSQL vẫn phải thiết kế lại truy vấn, không rẻ hơn.

## Truy vấn không lọc theo cột phân vùng thì sao?
- [x] Phải tìm mọi phân vùng
- [ ] Báo lỗi thiếu điều kiện
- [ ] Chỉ tìm phân vùng mới nhất
- [ ] Tìm trên index chung
> Không có pruning. PostgreSQL không có index chung cho cả bảng phân vùng.

## `timeout` kết nối liên tục, database CPU thấp. Nghi gì?
- [x] Pool cạn do giữ kết nối lâu
- [ ] Thiếu index nên quét cả bảng
- [ ] `shared_buffers` quá nhỏ
- [ ] Autovacuum chạy quá nhiều
> Kết nối bị chiếm mà không làm việc. Quét cả bảng thì CPU hoặc đĩa của database phải cao.
