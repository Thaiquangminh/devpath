---
title: Test tuần 2: Lưu trữ, index và bộ tối ưu
---

## UPDATE trong PostgreSQL thực chất làm gì?
- [x] Ghi một phiên bản dòng mới và đánh dấu bản cũ hết hạn
- [ ] Sửa giá trị ngay tại chỗ và ghi bản cũ vào vùng undo
- [ ] Xóa hẳn dòng cũ rồi chèn dòng mới vào cuối bảng
- [ ] Ghi thay đổi vào WAL, bảng được sửa khi checkpoint
> Bản cũ thành dòng chết chờ VACUUM. Vùng undo là cách của Oracle và InnoDB.

## Điều kiện để UPDATE được HOT?
- [x] Không đổi cột có index và trang còn chỗ
- [ ] Không đổi khóa chính và bảng có `VACUUM`
- [ ] Chỉ đổi một cột và dòng nhỏ hơn 2 kB
- [ ] Trang còn chỗ và không ai đang đọc dòng
> Khi đó index không phải sửa. Có người đọc cũng không sao vì họ vẫn thấy phiên bản cũ.

## Truy vấn lọc a bằng một giá trị và sắp xếp theo b nên có index nào?
- [x] (a, b)
- [ ] (b, a)
- [ ] (a) và (b)
- [ ] (b)
> Bằng trước, sắp xếp sau. Hai index riêng thì lọc được theo `a` nhưng vẫn phải sắp xếp lại theo `b`.

## Vì sao điều kiện date(created_at) = ngày không dùng được index trên created_at?
- [x] Cột bị bọc trong hàm
- [ ] Kiểu `date` và `timestamptz` không so được
- [ ] So sánh bằng cần index kiểu hash
- [ ] Index chưa được `ANALYZE` lại
> Viết thành khoảng nửa mở trên chính cột đó. Index chứa giá trị gốc, không chứa kết quả của hàm.

## Bộ tối ưu quét cả bảng dù có index khi điều kiện khớp 90% dòng. Đánh giá?
- [x] Hợp lý, vì đọc tuần tự rẻ hơn nhảy từng dòng
- [ ] Thống kê sai, vì có index thì phải được dùng
- [ ] Cần `SET enable_seqscan = off` để dùng index
- [ ] Cần thêm `INCLUDE` để planner chọn lại index
> Index chỉ lợi khi lấy phần nhỏ của bảng. Tắt quét tuần tự chỉ hợp khi thử nghiệm, không phải cách sửa.

## BRIN hợp với bảng nào?
- [x] Bảng rất lớn ghi theo thứ tự thời gian
- [ ] Bảng nhỏ được cập nhật liên tục
- [ ] Bảng rất lớn có khóa UUID v4
- [ ] Bảng rất lớn tìm theo từng email
> Nó cần thứ tự vật lý tương quan với giá trị. Bảng lớn thôi chưa đủ: giá trị ngẫu nhiên thì khối nào cũng khớp.

## Dấu hiệu quan trọng nhất cần tìm trong EXPLAIN ANALYZE?
- [x] Số dòng đoán lệch xa số dòng thật
- [ ] Có nút `Seq Scan` trong kế hoạch
- [ ] `cost` tổng lớn hơn 10.000
- [ ] Có nhiều hơn ba nút join
> Đoán sai số dòng là gốc của phần lớn kế hoạch tệ. Seq Scan nhiều khi là lựa chọn đúng.

## Nên ưu tiên sửa truy vấn nào?
- [x] Truy vấn có tổng thời gian lớn nhất
- [ ] Truy vấn có lần chạy lâu nhất
- [ ] Truy vấn có nhiều phép join nhất
- [ ] Truy vấn có trung bình cao nhất
> Nhanh nhưng chạy hàng triệu lần vẫn đáng sửa hơn. Trung bình cao nhưng ít chạy thì máy chủ gần như không nhẹ đi.

## Một dòng 50 byte được đọc. Database nạp tối thiểu?
- [x] Một trang 8 KB
- [ ] Đúng dòng 50 byte đó
- [ ] Một khối đĩa 512 byte
- [ ] Cả đoạn bảng 1 GB
> Trang là đơn vị đọc ghi. 1 GB là kích thước mỗi file của bảng, không phải đơn vị đọc.

## Index `(a, b)` thay được index nào?
- [x] `(a)`
- [ ] `(b)`
- [ ] `(b, a)`
- [ ] `(a, c)`
> Cột đầu dùng được một mình. Tìm theo `b` mà không có `a` thì phải đi gần hết index.

## Index Only Scan vẫn đọc heap nhiều. Nguyên nhân hay gặp?
- [x] Visibility map chưa cập nhật
- [ ] Index thiếu cột trong `SELECT`
- [ ] Index đang bị phình
- [ ] `shared_buffers` quá nhỏ
> VACUUM đánh dấu trang ai cũng thấy. Thiếu cột thì planner đã chọn Index Scan thường.

## Truy vấn chỉ cần thêm `total` để khỏi vào bảng. Dùng?
- [x] `INCLUDE (total)`
- [ ] Index riêng trên `(total)`
- [ ] Đưa `total` lên cột đầu
- [ ] `WHERE total IS NOT NULL`
> Cột kèm không tham gia tìm kiếm. Đưa `total` lên đầu làm index hết phục vụ điều kiện tìm.

## Bảng có 12 index, ghi chậm. Việc hợp lý?
- [x] Bỏ index không được dùng
- [ ] Chạy `REINDEX` cả 12 index
- [ ] Gộp cả 12 thành một index
- [ ] Chuyển hết sang index hash
> Mỗi index là một lần ghi thêm. `REINDEX` làm index gọn lại nhưng số lần ghi mỗi dòng vẫn vậy.

## `WHERE lower(email) = $1` cần index nào?
- [x] Index trên `lower(email)`
- [ ] Index trên `email`
- [ ] Index trên `(email, lower)`
- [ ] Index hash trên `email`
> Expression index khớp biểu thức. Index trên `email` giữ chữ hoa thường như gốc nên không khớp.

## JSONB chỉ truy vấn bằng `@>`. Operator class gọn?
- [x] `jsonb_path_ops`
- [ ] `jsonb_ops`
- [ ] `gin_trgm_ops`
- [ ] `text_pattern_ops`
> Nhỏ và nhanh cho phép chứa. `jsonb_ops` cũng chạy được `@>` nhưng lớn hơn vì phục vụ thêm toán tử `?`.

## Đọc `EXPLAIN` nên bắt đầu từ đâu?
- [x] Nút sâu nhất, đi ra ngoài
- [ ] Dòng trên cùng, đi xuống
- [ ] Nút có `cost` cao nhất
- [ ] Nút có nhiều dòng nhất
> Dòng thụt sâu nhất chạy trước. Dòng trên cùng là bước cuối trả kết quả.

## `cost` trong kế hoạch là gì?
- [x] Ước tính theo đơn vị quy ước
- [ ] Thời gian chạy tính bằng mili giây
- [ ] Số trang thật đã đọc từ đĩa
- [ ] Phần trăm CPU sẽ sử dụng
> Chỉ `actual time` mới là đo. Số trang thật nằm ở `BUFFERS`.

## SSD mà planner ngại index. Tham số?
- [x] `random_page_cost`
- [ ] `work_mem`
- [ ] `maintenance_work_mem`
- [ ] `checkpoint_timeout`
> Đặt gần 1.1 cho SSD. Mặc định 4.0 giả định đĩa quay, đọc ngẫu nhiên đắt gấp bốn đọc tuần tự.

## `work_mem = 256MB` toàn cục với 200 kết nối. Rủi ro?
- [x] Hết bộ nhớ
- [ ] Hết số kết nối
- [ ] Đầy đĩa vì file tạm
- [ ] Checkpoint quá dày
> Cấp cho mỗi thao tác của mỗi truy vấn. File tạm sinh ra khi `work_mem` quá nhỏ, ngược với trường hợp này.

## Vừa nạp 10 triệu dòng, truy vấn chậm bất thường. Chạy gì?
- [x] `ANALYZE`
- [ ] `REINDEX`
- [ ] `VACUUM FULL`
- [ ] `CHECKPOINT`
> Thống kê chưa kịp cập nhật. Bảng vừa nạp chưa có dòng chết nên `VACUUM FULL` không dọn được gì.

## Bảng chỉ thêm, không bao giờ sửa hay xóa. `fillfactor` nên đặt?
- [x] 100, giữ mặc định
- [ ] 80, để có chỗ cho HOT
- [ ] 50, để chèn nhanh hơn
- [ ] 10, để ít tranh trang
> Chừa chỗ chỉ có ích cho phiên bản mới của dòng đã có. Không cập nhật thì mỗi trang trống 20% là phí đĩa và bộ đệm.

## Hai index `(a)` và `(b)`, truy vấn `WHERE a = 1 AND b = 2`. PostgreSQL có thể làm gì?
- [x] Ghép hai index bằng `BitmapAnd`
- [ ] Chỉ dùng được đúng một index
- [ ] Phải quét cả bảng vì thiếu index ghép
- [ ] Tự tạo index ghép trong bộ nhớ
> Ghép được, nhưng index `(a, b)` thường rẻ hơn vì đi thẳng tới đúng dòng. Khi một điều kiện đã lọc rất mạnh, bộ tối ưu có thể chỉ dùng một index.

## Truy vấn `ORDER BY created_at DESC LIMIT 20` có index `(created_at)` tăng dần. Có cần index `DESC` riêng?
- [x] Không, B-tree đọc ngược được
- [ ] Có, vì index chỉ đọc xuôi
- [ ] Có, nếu không sẽ phải sắp xếp lại
- [ ] Không, vì `LIMIT` không dùng index
> Hướng chỉ quan trọng khi trộn chiều, ví dụ `(a ASC, b DESC)`: đọc xuôi hay ngược một index cùng chiều đều không ra thứ tự đó.

## Truy vấn trả 10 dòng, `Buffers: shared hit=120000`, chạy 90 ms. Nhìn nhận thế nào?
- [x] Đọc gần 1 GB trong RAM, đáng sửa
- [ ] Tốt, vì mọi thứ đều nằm trong bộ đệm
- [ ] Tốt, vì `read` bằng 0
- [ ] Đáng lo, vì bộ đệm sắp tràn
> 120.000 × 8 KB ≈ 940 MB phải đi qua cho 10 dòng. Hôm nay nằm trong RAM; ngày mai dữ liệu lớn hơn là thành đọc đĩa.

## Trên máy phát triển với 200 dòng, bộ tối ưu chọn Seq Scan dù có index. Kết luận?
- [x] Bình thường, bảng vừa một hai trang
- [ ] Index bị hỏng, phải `REINDEX`
- [ ] Truy vấn viết sai nên không dùng index
- [ ] Phải tắt `enable_seqscan` trên production
> Đọc hai trang nhanh hơn đi qua cây rồi vào bảng. Muốn xem kế hoạch thật thì phải nạp dữ liệu cỡ thật.

## Xếp `pg_stat_statements` theo thời gian trung bình cao nhất. Dễ bỏ sót loại nào?
- [x] Truy vấn 2 ms chạy hàng triệu lần
- [ ] Báo cáo 30 giây chạy mỗi đêm
- [ ] Truy vấn thiếu index trên bảng lớn
- [ ] Truy vấn chỉ chạy đúng một lần
> Tổng thời gian = số lần × trung bình. Truy vấn nhỏ nhưng dày thường chiếm phần lớn tải của database.

## Cột `ma_don` toàn giá trị khác nhau, dài 200 ký tự, chỉ tìm bằng `=`. Index nào đáng cân nhắc ngoài B-tree?
- [x] Hash
- [ ] BRIN
- [ ] GIN
- [ ] GiST
> Hash chỉ lưu mã băm 4 byte nên nhỏ hơn nhiều khi khóa dài. Đổi lại không hỗ trợ khoảng, sắp xếp hay `UNIQUE`.

## Sửa truy vấn nhanh hơn 20 lần bằng một index mới, tuần sau job nạp dữ liệu chậm gấp đôi. Liên hệ?
- [x] Mỗi dòng ghi phải cập nhật thêm index
- [ ] Index mới làm thống kê bị sai
- [ ] Job nạp đọc nhầm sang index mới
- [ ] Hai việc này không thể liên quan
> Index là đánh đổi đọc lấy ghi. Với nạp hàng loạt có thể bỏ index trước rồi tạo lại, nếu bảng chưa phục vụ ai.
