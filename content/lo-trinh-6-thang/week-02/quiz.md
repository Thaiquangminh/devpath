---
title: Test tuần 2: Index và cách PostgreSQL thực thi truy vấn
---

## Loại index mặc định khi CREATE INDEX trong PostgreSQL là gì?
- [x] B-tree
- [ ] Hash
- [ ] GIN
- [ ] BRIN
> Nếu không chỉ định USING, PostgreSQL tạo B-tree.

## Tạo index ảnh hưởng thế nào đến hiệu năng?
- [x] Tăng tốc đọc nhưng làm chậm INSERT/UPDATE/DELETE
- [ ] Tăng tốc đọc, còn INSERT giữ nguyên, chỉ UPDATE và DELETE chậm hơn
- [ ] Tăng tốc đọc lẫn UPDATE và DELETE, chỉ INSERT bị chậm đi
- [ ] Tăng tốc đọc; ghi chỉ chậm khi cột có index bị đổi giá trị
> Mỗi lần ghi phải cập nhật cả index.

## Có index (a, b). Truy vấn nào tận dụng index này tốt nhất?
- [x] WHERE a = 1 AND b = 2
- [ ] WHERE b = 2
- [ ] WHERE a = 1 OR b = 2
- [ ] WHERE b = 2 ORDER BY a
> Quy tắc leftmost prefix: cần dùng cột đầu (a) của index.

## Cột có selectivity cao nghĩa là?
- [x] Có nhiều giá trị khác nhau, mỗi giá trị lọc ra ít dòng
- [ ] Có ít giá trị khác nhau nên mỗi giá trị khớp rất nhiều dòng
- [ ] Thứ tự giá trị khớp với thứ tự vật lý của dòng trên đĩa
- [ ] Được truy vấn chọn ra nhiều hơn các cột khác trong bảng
> Selectivity cao thì index hiệu quả (ví dụ email, mã khách).

## Khi nào PostgreSQL có thể chọn Seq Scan dù đã có index?
- [x] Khi bảng nhỏ hoặc điều kiện lọc ra phần lớn số dòng
- [ ] Khi điều kiện lọc theo cột không phải khóa chính của bảng
- [ ] Khi truy vấn có ORDER BY trên chính cột đã đánh index
- [ ] Khi index được tạo sau lúc dữ liệu đã nạp vào bảng
> Đọc tuần tự rẻ hơn khi phải lấy phần lớn bảng.

## WHERE UPPER(c_name) = 'ABC' làm vấn đề gì với index thường trên c_name?
- [x] Index thường không dùng được; cần functional index trên UPPER(c_name)
- [ ] Index vẫn dùng được vì PostgreSQL tự so không phân biệt hoa thường
- [ ] Index dùng được sau khi chạy ANALYZE cho cột c_name
- [ ] Index không dùng được; cần đổi nó sang opclass text_pattern_ops
> Áp hàm lên cột làm mất khả năng dùng index trên cột gốc.

## LIKE '%abc' có dùng B-tree index thông thường để tìm nhanh được không?
- [x] Không, vì ký tự đại diện đứng đầu
- [ ] Được, nếu index tạo với text_pattern_ops
- [ ] Được, nếu index sắp theo thứ tự DESC
- [ ] Được, nếu cột dùng collation "C"
> B-tree chỉ hiệu quả với tiền tố cố định như LIKE 'abc%'.

## “Index Only Scan” xảy ra khi nào?
- [x] Mọi cột truy vấn cần đều nằm trong index (covering)
- [ ] Khi mọi cột trong WHERE đều là cột đầu của một index
- [ ] Khi truy vấn trả đúng một dòng theo một unique index
- [ ] Khi index đủ nhỏ để nằm trọn trong bộ nhớ đệm
> Không cần đọc heap nếu index đã chứa đủ cột và visibility map phù hợp.

## Khai báo ràng buộc UNIQUE sẽ có tác dụng phụ nào?
- [x] PostgreSQL tự tạo một unique index
- [ ] PostgreSQL tự đặt cột đó thành NOT NULL
- [ ] PostgreSQL tự tạo một hash index cho cột đó
- [ ] PostgreSQL chỉ kiểm tra trùng khi COMMIT
> UNIQUE được thi hành bằng unique index.

## EXPLAIN ANALYZE khác EXPLAIN ở điểm nào?
- [x] Thực thi câu lệnh thật và đo thời gian/số dòng thực tế
- [ ] Ước lượng chính xác hơn nhờ lấy mẫu lại bảng nhưng không chạy câu lệnh
- [ ] Chạy câu lệnh trong transaction tự rollback nên dữ liệu không đổi
- [ ] Cập nhật thống kê của bảng rồi mới in ra plan ước lượng
> Chú ý: với UPDATE/DELETE nên bọc trong transaction rồi ROLLBACK.

## Partial index là gì?
- [x] Index chỉ xây trên các dòng thỏa một điều kiện WHERE
- [ ] Index chỉ xây trên một số cột đầu của một index nhiều cột
- [ ] Index chỉ xây trên một phần độ dài của mỗi giá trị chuỗi
- [ ] Index chỉ xây cho một partition của bảng đã được chia
> Ví dụ CREATE INDEX ... WHERE status = 'O' giúp index nhỏ và nhanh.

## Nhược điểm chính của việc tạo quá nhiều index là?
- [x] Tốn dung lượng và làm chậm thao tác ghi
- [ ] Làm truy vấn đọc trả sai kết quả
- [ ] Chiếm hết work_mem khi sắp xếp
- [ ] Khóa bảng mỗi lần chạy SELECT
> Chỉ index những gì thật sự cần.

## Hash index phù hợp nhất cho kiểu điều kiện nào?
- [x] So sánh bằng (=)
- [ ] Khoảng giá trị (BETWEEN)
- [ ] Sắp xếp (ORDER BY)
- [ ] Tiền tố (LIKE 'abc%')
> Hash chỉ hỗ trợ so sánh bằng, không hỗ trợ khoảng hay sắp xếp.

## Nên ưu tiên đánh index cho loại cột nào?
- [x] Cột hay xuất hiện trong WHERE, JOIN (kể cả khóa ngoại)
- [ ] Cột chỉ xuất hiện trong danh sách SELECT của truy vấn
- [ ] Cột được cập nhật thường xuyên nhất của bảng
- [ ] Cột có ít giá trị khác nhau trên bảng rất lớn
> PostgreSQL không tự tạo index cho khóa ngoại – bạn phải tự tạo.

## Cái giá phải trả khi thêm index là gì?
- [x] Ghi chậm hơn và tốn thêm dung lượng
- [ ] Đọc theo các cột khác bị chậm đi
- [ ] Mỗi dòng dữ liệu trên bảng phình ra
- [ ] Lệnh ghi phải khóa toàn bộ bảng
> Mỗi INSERT/UPDATE/DELETE phải cập nhật cả index.

## Ràng buộc nào tự động tạo index trong PostgreSQL?
- [x] PRIMARY KEY và UNIQUE
- [ ] FOREIGN KEY và UNIQUE
- [ ] PRIMARY KEY và FOREIGN KEY
- [ ] UNIQUE và CHECK
> FOREIGN KEY không tự tạo index, thường phải thêm tay.

## B-tree hỗ trợ tốt mẫu LIKE nào (với collation hoặc opclass phù hợp)?
- [x] 'abc%'
- [ ] '%abc'
- [ ] '%abc%'
- [ ] '_abc%'
> Chỉ khi biết tiền tố thì mới định vị được trong cây.

## Với index (a, b), điều kiện nào được hưởng lợi kém nhất?
- [x] WHERE b = ?
- [ ] WHERE a = ?
- [ ] WHERE a = ? AND b = ?
- [ ] WHERE a = ? ORDER BY b
> Quy tắc tiền tố bên trái: thiếu a thì khó thu hẹp phạm vi.

## Truy vấn WHERE owner_id = ? AND created_at > ? nên dùng index nào?
- [x] (owner_id, created_at)
- [ ] (created_at, owner_id)
- [ ] (created_at) INCLUDE (owner_id)
- [ ] Hai index (owner_id) và (created_at)
> Cột lọc bằng = đặt trước, cột khoảng đặt sau.

## Khi đã có index (a, b), index riêng trên (a) thường ra sao?
- [x] Thừa, vì (a, b) đã phục vụ lọc theo a
- [ ] Cần giữ, vì (a, b) không lọc được khi thiếu điều kiện trên b
- [ ] Cần giữ, vì khóa ngoại trên a đòi index đúng một cột
- [ ] Index (b) mới là thứ thừa, vì (a, b) đã chứa cột b
> Index chồng lấn làm ghi chậm mà ít lợi ích.

## Selectivity nói lên điều gì?
- [x] Tỷ lệ số dòng khớp điều kiện
- [ ] Tỷ lệ số trang đọc từ cache
- [ ] Tỷ lệ số cột nằm trong index
- [ ] Tỷ lệ số lần truy vấn dùng index
> Điều kiện càng ít dòng khớp thì index càng có lợi.

## Khi nào Seq Scan có thể rẻ hơn dùng index?
- [x] Bảng nhỏ hoặc phải lấy phần lớn số dòng
- [ ] Bảng lớn nhưng chỉ lấy vài dòng rải rác
- [ ] Điều kiện lọc theo khóa chính duy nhất
- [ ] Truy vấn chỉ cần các cột đã có trong index
> Nhảy tới từng dòng qua index đắt hơn đọc liền một mạch.

## Bitmap Heap Scan hoạt động thế nào?
- [x] Gom vị trí từ index rồi đọc heap theo trang
- [ ] Đọc heap theo đúng thứ tự khóa trong index, mỗi dòng một lần
- [ ] Chỉ đọc index rồi trả kết quả, không chạm tới bảng
- [ ] Dùng một bitmap index đã lưu sẵn trên đĩa để lọc dòng
> Phù hợp khi số dòng khớp ở mức vừa.

## Điều kiện để có Index Only Scan hiệu quả là gì?
- [x] Cột cần có trong index và bảng đã VACUUM
- [ ] Cột cần có trong index và bảng vừa được ANALYZE
- [ ] Cột trong WHERE có index, các cột khác đọc từ bảng
- [ ] Cột cần có trong index và truy vấn có LIMIT
> Visibility map cho phép khỏi đọc heap.

## Planner ước lượng sai số dòng do thống kê cũ, nên làm gì?
- [x] Chạy ANALYZE trên bảng
- [ ] Chạy REINDEX cho bảng
- [ ] Chạy VACUUM FULL cho bảng
- [ ] Hạ random_page_cost
> ANALYZE cập nhật thống kê cho planner.

## EXPLAIN khác EXPLAIN ANALYZE ở điểm nào?
- [x] EXPLAIN ANALYZE chạy thật câu lệnh và đo
- [ ] EXPLAIN ANALYZE dùng thống kê mới hơn để ước lượng
- [ ] EXPLAIN ANALYZE chạy ANALYZE bảng rồi mới lập plan
- [ ] EXPLAIN chạy thật, còn EXPLAIN ANALYZE thì rollback
> Cẩn thận khi dùng với lệnh ghi.

## Một node có actual time 2 ms và loops=500 thì tốn khoảng bao lâu?
- [x] 1000 ms
- [ ] 2 ms
- [ ] 250 ms
- [ ] 502 ms
> Thời gian báo cho một lần chạy, phải nhân với loops.

## Trong BUFFERS, "shared hit" nghĩa là gì?
- [x] Trang được tìm thấy trong cache của PostgreSQL
- [ ] Trang được đọc từ đĩa hoặc cache của hệ điều hành
- [ ] Trang được nhiều truy vấn đang cùng khóa chung
- [ ] Trang đã bị sửa và đang chờ ghi xuống đĩa
> "read" mới là phải đọc từ ngoài cache.

## Muốn EXPLAIN ANALYZE một câu UPDATE mà không đổi dữ liệu, làm thế nào?
- [x] Bọc trong BEGIN rồi ROLLBACK
- [ ] Thêm WHERE false vào câu UPDATE
- [ ] Dùng EXPLAIN ANALYZE, vì nó không ghi
- [ ] Đặt transaction_read_only rồi chạy
> Câu lệnh chạy thật nên cần hủy transaction.

## Danh sách 100 mèo, mỗi mèo gọi thêm 1 query lấy chủ. Tổng bao nhiêu query?
- [x] 101
- [ ] 100
- [ ] 2
- [ ] 200
> 1 query lấy danh sách cộng N query con.

## Cách nào xử lý N+1 khi chỉ cần vài cột của dữ liệu liên quan?
- [x] Projection bằng Select trong một truy vấn
- [ ] Bật lazy loading
- [ ] Include cả entity liên quan
- [ ] Gọi các query bằng Task.WhenAll
> Projection lấy đúng cột cần trong một lần đi về.

## Vì sao OFFSET lớn làm phân trang chậm?
- [x] DB vẫn phải đọc qua rồi bỏ các dòng đó
- [ ] DB phải sắp xếp lại toàn bảng ở mỗi trang dù có index
- [ ] DB khóa các dòng bị bỏ qua cho tới khi trả xong trang
- [ ] DB gửi các dòng bị bỏ qua về ứng dụng rồi mới lọc
> Chi phí tăng theo độ sâu của trang.

## Keyset pagination cần điều kiện nào về thứ tự sắp xếp?
- [x] Khóa sắp xếp duy nhất và ổn định
- [ ] Cột sắp xếp cho phép NULL
- [ ] Cột sắp xếp là khóa chính
- [ ] Mọi cột sắp cùng tăng dần
> Thêm id làm tie-breaker để không sót hay lặp dòng.

## Trang "mèo mới nhất của trạm" chậm dần khi dữ liệu lớn. Bước đầu tiên đúng?
- [x] Chạy `EXPLAIN (ANALYZE, BUFFERS)` câu đó
- [ ] Tạo ngay index trên cột created_at
- [ ] Thêm cache cho trang ở tầng ứng dụng
- [ ] Chạy VACUUM FULL cho bảng mèo
> Đo trước để biết đang đọc bao nhiêu trang và ở node nào, rồi mới đoán cách sửa.

## Truy vấn `WHERE owner_id = $1 AND created_at >= $2 ORDER BY created_at`. Index nên là?
- [x] `(owner_id, created_at)`
- [ ] `(created_at) INCLUDE (owner_id)`
- [ ] `(owner_id) WHERE created_at IS NOT NULL`
- [ ] `(created_at, owner_id)`
> Cột so bằng trước, rồi tới cột vừa sắp xếp vừa so khoảng.

## Endpoint có số câu SQL tăng theo số dòng trả về. Tên lỗi và hướng sửa?
- [ ] Phình bảng, chạy `VACUUM` thường xuyên
- [x] N+1, lấy dữ liệu con bằng ít câu hơn
- [ ] Lệch thống kê, chạy `ANALYZE`
- [ ] Deadlock, khóa theo cùng một thứ tự
> Số câu phụ thuộc số dòng là dấu hiệu N+1.

## Plan đoán `rows=1` nhưng thật là 50.000, rồi chọn Nested Loop. Nên sửa gì trước?
- [ ] Số tiến trình chạy song song
- [x] Ước lượng số dòng, bắt đầu từ thống kê
- [ ] Thứ tự cột trong `SELECT`
- [ ] Thời gian của node gốc trên cùng
> Chọn sai cách join là hệ quả; nguyên nhân là ước lượng sai.

## Script xuất 1 triệu dòng theo từng trang chạy càng lúc càng chậm. Đổi gì?
- [ ] Tăng kích thước trang lên gấp mười lần
- [ ] Bỏ `ORDER BY` để đọc nhanh hơn
- [x] Phân trang theo mốc khóa thay vì `OFFSET`
- [ ] Thêm `count(*)` trước mỗi trang
> `OFFSET` phải đọc rồi bỏ mọi dòng trước đó; keyset nhảy thẳng tới mốc.

## Thêm index giúp một báo cáo chạy mỗi tháng nhanh hơn, nhưng bảng nhận hàng nghìn lần ghi mỗi giây. Cân nhắc đúng?
- [ ] Báo cáo tháng luôn đáng được tối ưu trước
- [x] Giá ghi trả liên tục, lợi ích chỉ mỗi tháng
- [ ] Index chỉ tốn chi phí vào lúc được đọc
- [ ] Index không ảnh hưởng tới lệnh `INSERT`
> Phải so tổng cái giá với tổng lợi ích theo tần suất.

## `WHERE name LIKE '%mi%'` trên bảng lớn. Index nào có cơ hội giúp?
- [ ] B-tree `(name text_pattern_ops)`
- [ ] B-tree `(lower(name))`
- [ ] B-tree `(name)`
- [x] GIN với `pg_trgm`
> Tìm đoạn ở giữa chuỗi cần index trigram; từ khóa quá ngắn thì index cũng kém hiệu quả.

## Sau khi nạp lượng lớn dữ liệu, truy vấn tiếp theo trong script chạy rất chậm. Thiếu gì?
- [ ] Một lần khởi động lại server
- [x] Một lần `ANALYZE` cho bảng vừa nạp
- [ ] Một lần `VACUUM FULL` cho cả database
- [ ] Một lần `REINDEX` cho mọi index
> Bảng mới chưa có thống kê nên planner đoán theo hằng số mặc định.

## `WHERE a = 1 OR b = 2`, có index riêng trên `a` và `b`. PostgreSQL có thể?
- [x] Kết hợp hai index bằng BitmapOr
- [ ] Cần đúng một index ghép `(a, b)`
- [ ] Chỉ dùng index đầu tiên được tạo
- [ ] Không bao giờ dùng index khi có OR
> Index ghép `(a, b)` không phục vụ tốt nhánh chỉ có `b`.

## Index Only Scan vẫn phải đọc bảng khi nào?
- [x] Trang chưa được đánh dấu mọi người đều thấy
- [ ] Câu có `ORDER BY` trên cột nằm trong index
- [ ] Kết quả trả về nhiều hơn một trăm dòng
- [ ] Index được tạo với từ khóa `CONCURRENTLY`
> Visibility map do vacuum cập nhật.

## Điều kiện `lower(email) = 'a@x.vn'` cần index nào?
- [ ] Index thường trên cột `email`
- [ ] Partial index `WHERE email IS NOT NULL`
- [ ] Hash index trên cột `email`
- [x] Index trên biểu thức `lower(email)`
> Index phải khớp đúng biểu thức trong điều kiện.

## Một truy vấn nhanh với tham số này, chậm với tham số khác. Vì sao có thể?
- [ ] Tham số chuỗi luôn làm mất index của cột
- [ ] Kết nối mới không dùng được index cũ
- [ ] PostgreSQL chỉ lưu index cho tham số đầu
- [x] Phân bố lệch làm số dòng khớp khác xa nhau
> Một plan không hợp cho mọi giá trị.

## Loại sắp xếp nào không cần `work_mem`?
- [x] Đọc theo thứ tự sẵn có của index
- [ ] Quicksort trên tập kết quả nhỏ
- [ ] External merge ghi tạm ra đĩa
- [ ] Top-N heapsort khi có `LIMIT`
> Index đã giữ thứ tự nên không phải sắp.

## Kiểm N+1 trong test tự động bằng gì?
- [ ] Đo thời gian chạy trên máy CI
- [x] Đếm số câu SQL khi số dòng tăng
- [ ] So kết quả JSON với bản mẫu
- [ ] Kiểm xem index đã được tạo chưa
> Thời gian dao động; số câu thì xác định.

## Khi nào nên giữ `OFFSET`?
- [ ] Đồng bộ toàn bộ bảng sang hệ thống khác
- [ ] Dữ liệu lớn và đang được chèn liên tục
- [ ] Cuộn vô hạn trên bảng hàng triệu dòng
- [x] Dữ liệu nhỏ và cần nhảy tới trang bất kỳ
> Đơn giản là đủ khi chi phí nhỏ.

## Thêm index để sửa truy vấn chậm, bước xác nhận đúng?
- [ ] Chờ một tuần xem có ai còn phàn nàn không
- [ ] Xem `cost` ước lượng có nhỏ hơn hay không
- [ ] Kiểm tra index có trong danh sách của bảng
- [x] Xem plan thật có dùng nó và giảm thời gian
> Tạo xong chưa chắc được dùng.
