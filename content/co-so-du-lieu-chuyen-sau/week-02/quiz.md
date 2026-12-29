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
