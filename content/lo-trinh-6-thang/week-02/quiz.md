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
