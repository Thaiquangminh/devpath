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
- [ ] Tăng tốc cả đọc lẫn ghi
- [ ] Chỉ làm chậm đọc
- [ ] Không ảnh hưởng gì
> Mỗi lần ghi phải cập nhật cả index.

## Có index (a, b). Truy vấn nào tận dụng index này tốt nhất?
- [x] WHERE a = 1 AND b = 2
- [ ] WHERE b = 2
- [ ] WHERE b = 2 ORDER BY c
- [ ] Không truy vấn nào
> Quy tắc leftmost prefix: cần dùng cột đầu (a) của index.

## Cột có selectivity cao nghĩa là?
- [x] Có nhiều giá trị khác nhau, mỗi giá trị lọc ra ít dòng
- [ ] Có ít giá trị khác nhau
- [ ] Chứa nhiều NULL
- [ ] Là khóa ngoại
> Selectivity cao thì index hiệu quả (ví dụ email, mã khách).

## Khi nào PostgreSQL có thể chọn Seq Scan dù đã có index?
- [x] Khi bảng nhỏ hoặc điều kiện lọc ra phần lớn số dòng
- [ ] Khi bảng có khóa chính
- [ ] Khi chạy ORDER BY
- [ ] Không bao giờ
> Đọc tuần tự rẻ hơn khi phải lấy phần lớn bảng.

## WHERE UPPER(c_name) = 'ABC' làm vấn đề gì với index thường trên c_name?
- [x] Index thường không dùng được; cần functional index trên UPPER(c_name)
- [ ] Không ảnh hưởng
- [ ] Index chạy nhanh hơn
- [ ] Gây lỗi cú pháp
> Áp hàm lên cột làm mất khả năng dùng index trên cột gốc.

## LIKE '%abc' có dùng B-tree index thông thường để tìm nhanh được không?
- [x] Không, vì ký tự đại diện đứng đầu
- [ ] Có, luôn luôn
- [ ] Có, nếu bảng nhỏ
- [ ] Chỉ có với Hash index
> B-tree chỉ hiệu quả với tiền tố cố định như LIKE 'abc%'.

## “Index Only Scan” xảy ra khi nào?
- [x] Mọi cột truy vấn cần đều nằm trong index (covering)
- [ ] Khi dùng SELECT *
- [ ] Khi bảng không có khóa chính
- [ ] Khi index là UNIQUE
> Không cần đọc heap nếu index đã chứa đủ cột và visibility map phù hợp.

## Khai báo ràng buộc UNIQUE sẽ có tác dụng phụ nào?
- [x] PostgreSQL tự tạo một unique index
- [ ] Tự tạo khóa ngoại
- [ ] Tự tạo view
- [ ] Không có gì
> UNIQUE được thi hành bằng unique index.

## EXPLAIN ANALYZE khác EXPLAIN ở điểm nào?
- [x] Thực thi câu lệnh thật và đo thời gian/số dòng thực tế
- [ ] Chỉ ước lượng, không chạy
- [ ] Chỉ dùng cho UPDATE
- [ ] Xóa cache
> Chú ý: với UPDATE/DELETE nên bọc trong transaction rồi ROLLBACK.

## Partial index là gì?
- [x] Index chỉ xây trên các dòng thỏa một điều kiện WHERE
- [ ] Index trên một nửa số cột
- [ ] Index tạm thời
- [ ] Index chỉ đọc
> Ví dụ CREATE INDEX ... WHERE status = 'O' giúp index nhỏ và nhanh.

## Nhược điểm chính của việc tạo quá nhiều index là?
- [x] Tốn dung lượng và làm chậm thao tác ghi
- [ ] Làm sai kết quả truy vấn
- [ ] Không thể tạo khóa chính
- [ ] Làm mất dữ liệu
> Chỉ index những gì thật sự cần.

## Hash index phù hợp nhất cho kiểu điều kiện nào?
- [x] So sánh bằng (=)
- [ ] Khoảng (BETWEEN)
- [ ] ORDER BY
- [ ] LIKE 'abc%'
> Hash chỉ hỗ trợ so sánh bằng, không hỗ trợ khoảng hay sắp xếp.

## Nên ưu tiên đánh index cho loại cột nào?
- [x] Cột hay xuất hiện trong WHERE, JOIN (kể cả khóa ngoại)
- [ ] Cột hiếm khi truy vấn
- [ ] Cột chỉ có 2 giá trị trên bảng khổng lồ
- [ ] Mọi cột của bảng
> PostgreSQL không tự tạo index cho khóa ngoại – bạn phải tự tạo.

## Cái giá phải trả khi thêm index là gì?
- [x] Ghi chậm hơn và tốn thêm dung lượng
- [ ] Đọc theo khóa chính bị chậm đi
- [ ] Bảng không còn nhận giá trị NULL
- [ ] Transaction phải chạy tuần tự
> Mỗi INSERT/UPDATE/DELETE phải cập nhật cả index.

## Ràng buộc nào tự động tạo index trong PostgreSQL?
- [x] PRIMARY KEY và UNIQUE
- [ ] FOREIGN KEY và CHECK
- [ ] NOT NULL và DEFAULT
- [ ] Mọi ràng buộc đều tạo
> FOREIGN KEY không tự tạo index, thường phải thêm tay.

## B-tree hỗ trợ tốt mẫu LIKE nào (với collation hoặc opclass phù hợp)?
- [x] 'abc%'
- [ ] '%abc'
- [ ] '%abc%'
- [ ] '_%abc'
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
- [ ] Chỉ (created_at)
- [ ] Chỉ (id, owner_id)
> Cột lọc bằng = đặt trước, cột khoảng đặt sau.

## Khi đã có index (a, b), index riêng trên (a) thường ra sao?
- [x] Thừa, vì (a, b) đã phục vụ lọc theo a
- [ ] Bắt buộc, nếu không (a, b) không chạy
- [ ] Giúp ghi dữ liệu nhanh hơn đáng kể
- [ ] Cần để ràng buộc khóa ngoại hoạt động
> Index chồng lấn làm ghi chậm mà ít lợi ích.

## Selectivity nói lên điều gì?
- [x] Tỷ lệ số dòng khớp điều kiện
- [ ] Số cột được SELECT ra
- [ ] Số index có trên bảng
- [ ] Số kết nối đang đọc bảng
> Điều kiện càng ít dòng khớp thì index càng có lợi.

## Khi nào Seq Scan có thể rẻ hơn dùng index?
- [x] Bảng nhỏ hoặc phải lấy phần lớn số dòng
- [ ] Bảng rất lớn và chỉ lấy đúng một dòng
- [ ] Điều kiện lọc theo khóa chính duy nhất
- [ ] Truy vấn chỉ cần cột đã có trong index
> Nhảy tới từng dòng qua index đắt hơn đọc liền một mạch.

## Bitmap Heap Scan hoạt động thế nào?
- [x] Gom vị trí từ index rồi đọc heap theo trang
- [ ] Đọc toàn bảng rồi nén kết quả thành bitmap
- [ ] Chỉ đọc index mà không chạm tới bảng
- [ ] Tạo bitmap index mới lưu trên đĩa
> Phù hợp khi số dòng khớp ở mức vừa.

## Điều kiện để có Index Only Scan hiệu quả là gì?
- [x] Cột cần có trong index và bảng đã VACUUM
- [ ] Bảng không có khóa chính và không có NULL
- [ ] Truy vấn phải có LIMIT và OFFSET
- [ ] Index phải là loại Hash duy nhất
> Visibility map cho phép khỏi đọc heap.

## Planner ước lượng sai số dòng do thống kê cũ, nên làm gì?
- [x] Chạy ANALYZE trên bảng
- [ ] Xóa hết index của bảng
- [ ] Tăng số kết nối tối đa
- [ ] Đổi sang Serializable
> ANALYZE cập nhật thống kê cho planner.

## EXPLAIN khác EXPLAIN ANALYZE ở điểm nào?
- [x] EXPLAIN ANALYZE chạy thật câu lệnh và đo
- [ ] EXPLAIN chạy thật, còn ANALYZE chỉ dự đoán
- [ ] EXPLAIN ANALYZE chỉ cập nhật thống kê
- [ ] Hai lệnh cho kết quả giống hệt nhau
> Cẩn thận khi dùng với lệnh ghi.

## Một node có actual time 2 ms và loops=500 thì tốn khoảng bao lâu?
- [x] 1000 ms
- [ ] 2 ms
- [ ] 250 ms
- [ ] 502 ms
> Thời gian báo cho một lần chạy, phải nhân với loops.

## Trong BUFFERS, "shared hit" nghĩa là gì?
- [x] Trang được tìm thấy trong cache của PostgreSQL
- [ ] Trang phải đọc từ ngoài vào shared buffers
- [ ] Trang bị hai transaction cùng khóa
- [ ] Trang bị ghi đè khi chạy truy vấn
> "read" mới là phải đọc từ ngoài cache.

## Muốn EXPLAIN ANALYZE một câu UPDATE mà không đổi dữ liệu, làm thế nào?
- [x] Bọc trong BEGIN rồi ROLLBACK
- [ ] Thêm LIMIT 0 vào câu UPDATE
- [ ] Chạy VACUUM ngay sau đó
- [ ] Đặt transaction là Serializable
> Câu lệnh chạy thật nên cần hủy transaction.

## Danh sách 100 mèo, mỗi mèo gọi thêm 1 query lấy chủ. Tổng bao nhiêu query?
- [x] 101
- [ ] 100
- [ ] 2
- [ ] 200
> 1 query lấy danh sách cộng N query con.

## Cách nào xử lý N+1 khi chỉ cần vài cột của dữ liệu liên quan?
- [x] Projection bằng Select trong một truy vấn
- [ ] Bật lazy loading cho mọi quan hệ
- [ ] Tăng kích thước connection pool
- [ ] Gọi từng query trong Task.WhenAll
> Projection lấy đúng cột cần trong một lần đi về.

## Vì sao OFFSET lớn làm phân trang chậm?
- [x] DB vẫn phải đọc qua rồi bỏ các dòng đó
- [ ] DB phải tạo lại index ở mỗi trang
- [ ] DB khóa toàn bộ bảng khi có OFFSET
- [ ] DB gửi hết các dòng bỏ qua về client
> Chi phí tăng theo độ sâu của trang.

## Keyset pagination cần điều kiện nào về thứ tự sắp xếp?
- [x] Khóa sắp xếp duy nhất và ổn định
- [ ] Sắp xếp theo cột cho phép NULL
- [ ] Sắp xếp ngẫu nhiên ở mỗi trang
- [ ] Không cần sắp xếp gì cả
> Thêm id làm tie-breaker để không sót hay lặp dòng.
