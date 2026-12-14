---
title: Test tuần 1: Nền tảng SQL và PostgreSQL
---

## Mệnh đề nào lọc các dòng TRƯỚC khi gom nhóm?
- [x] WHERE
- [ ] HAVING
- [ ] ORDER BY
- [ ] LIMIT
> WHERE lọc từng dòng trước GROUP BY; HAVING lọc nhóm sau khi gom.

## HAVING được dùng để làm gì?
- [x] Lọc các nhóm sau GROUP BY (thường dùng với hàm tổng hợp)
- [ ] Lọc từng dòng trước khi gom nhóm
- [ ] Sắp xếp kết quả
- [ ] Giới hạn số dòng trả về
> HAVING áp dụng lên kết quả tổng hợp, ví dụ HAVING COUNT(*) > 5.

## Biểu thức NULL = NULL trong SQL trả về gì?
- [x] NULL (không xác định)
- [ ] TRUE
- [ ] FALSE
- [ ] Báo lỗi
> So sánh với NULL luôn cho NULL (unknown), không phải TRUE.

## Cách đúng để lọc các dòng có giá trị rỗng (NULL) ở cột email?
- [x] WHERE email IS NULL
- [ ] WHERE email = NULL
- [ ] WHERE email == NULL
- [ ] WHERE email = ''  (luôn đúng với NULL)
> Chỉ dùng IS NULL / IS NOT NULL để kiểm tra NULL.

## SELECT DISTINCT c_mktsegment FROM customer; làm gì?
- [x] Trả về mỗi giá trị c_mktsegment một lần, loại bỏ trùng
- [ ] Đếm số segment
- [ ] Xóa các dòng trùng khỏi bảng
- [ ] Sắp xếp theo c_mktsegment
> DISTINCT chỉ loại trùng trong kết quả, không đổi dữ liệu bảng.

## Nếu không ghi ASC/DESC thì ORDER BY mặc định sắp xếp thế nào?
- [x] Tăng dần (ASC)
- [ ] Giảm dần (DESC)
- [ ] Ngẫu nhiên
- [ ] Theo thứ tự chèn
> Mặc định là ASC.

## LIMIT 5 OFFSET 10 nghĩa là gì?
- [x] Bỏ qua 10 dòng đầu, lấy 5 dòng tiếp theo
- [ ] Lấy 10 dòng, bỏ 5 dòng
- [ ] Lấy dòng thứ 5 đến thứ 10
- [ ] Lấy 15 dòng
> OFFSET bỏ qua N dòng, LIMIT là số dòng lấy ra.

## INNER JOIN trả về những dòng nào?
- [x] Chỉ các dòng khớp điều kiện ở cả hai bảng
- [ ] Tất cả dòng bảng trái
- [ ] Tất cả dòng của cả hai bảng
- [ ] Tích Descartes của hai bảng
> INNER JOIN chỉ giữ cặp dòng thỏa điều kiện ON.

## LEFT JOIN khác INNER JOIN ở điểm nào?
- [x] Giữ mọi dòng bảng trái, cột bảng phải là NULL nếu không khớp
- [ ] Giữ mọi dòng bảng phải
- [ ] Chỉ giữ dòng không khớp
- [ ] Không cần điều kiện ON
> LEFT JOIN bảo toàn bảng bên trái.

## COUNT(*) và COUNT(cot) khác nhau thế nào?
- [x] COUNT(cot) bỏ qua các giá trị NULL, COUNT(*) đếm mọi dòng
- [ ] Hoàn toàn giống nhau
- [ ] COUNT(*) bỏ qua NULL
- [ ] COUNT(cot) đếm cả NULL
> COUNT(col) chỉ đếm giá trị khác NULL.

## Kiểu dữ liệu nào phù hợp nhất để lưu số tiền cần chính xác tuyệt đối?
- [x] NUMERIC(12,2)
- [ ] REAL
- [ ] DOUBLE PRECISION
- [ ] FLOAT
> NUMERIC lưu chính xác; FLOAT/REAL có sai số làm tròn nhị phân.

## PRIMARY KEY tương đương với tổ hợp ràng buộc nào?
- [x] UNIQUE + NOT NULL
- [ ] UNIQUE + CHECK
- [ ] NOT NULL + DEFAULT
- [ ] FOREIGN KEY + UNIQUE
> Khóa chính phải duy nhất và không NULL.

## WHERE c_name LIKE 'A%' lọc ra những tên nào?
- [x] Bắt đầu bằng chữ A
- [ ] Kết thúc bằng chữ A
- [ ] Chứa chữ A ở bất kỳ đâu
- [ ] Đúng bằng 'A%'
> % là ký tự đại diện cho chuỗi bất kỳ; 'A%' = bắt đầu bằng A.

## Thứ tự thực thi logic của một câu SELECT là?
- [x] FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY
- [ ] SELECT → FROM → WHERE → GROUP BY → ORDER BY
- [ ] WHERE → FROM → SELECT → GROUP BY → HAVING
- [ ] FROM → SELECT → WHERE → HAVING → GROUP BY
> Vì vậy alias khai báo ở SELECT không dùng được trong WHERE.
