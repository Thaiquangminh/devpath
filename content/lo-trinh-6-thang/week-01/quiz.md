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

## Trong quan hệ 1-N giữa owners và cats, khóa ngoại nên đặt ở đâu?
- [x] Ở bảng cats, cột owner_id
- [ ] Ở bảng owners, cột cat_id
- [ ] Ở cả hai bảng, mỗi bên một cột
- [ ] Ở một bảng trung gian riêng
> Khóa ngoại nằm ở phía "nhiều".

## Quan hệ nhiều-nhiều giữa user và mèo được xin nhận nuôi cần gì?
- [x] Bảng trung gian chứa hai khóa ngoại
- [ ] Cột danh sách id mèo trong bảng users
- [ ] Khóa ngoại cat_id đặt trong bảng users
- [ ] Gộp users và cats thành một bảng
> N-N được tách thành hai quan hệ 1-N qua bảng trung gian.

## Khi nào quan hệ 1-1 thường được tách thành hai bảng?
- [x] Dữ liệu tùy chọn hoặc nhạy cảm cần tách riêng
- [ ] Khi bảng có hơn năm cột cần đọc cùng lúc
- [ ] Khi muốn mọi truy vấn chạy nhanh gấp đôi
- [ ] Khi bảng chưa có khóa chính nào
> 1-1 hiếm, chủ yếu vì bảo mật hoặc dữ liệu tùy chọn.

## Khi khảo sát hệ thống có sẵn, bước đầu để tìm thực thể là gì?
- [x] Đọc màn hình, API, code và gạch chân danh từ
- [ ] Tạo index cho mọi cột đang có
- [ ] Viết lại toàn bộ code truy cập dữ liệu
- [ ] Đổi tên tất cả bảng cho thống nhất
> Danh từ nghiệp vụ thường ứng với thực thể.

## WHERE age_months <> 12 xử lý dòng có age_months NULL thế nào?
- [x] Loại dòng đó vì kết quả so sánh là unknown
- [ ] Giữ dòng đó vì NULL được xem là một giá trị khác 12
- [ ] Báo lỗi do so sánh với NULL
- [ ] Coi NULL là 0 rồi giữ dòng
> Mọi so sánh với NULL đều cho unknown, WHERE chỉ giữ TRUE.

## Trong PostgreSQL, ORDER BY col DESC mặc định đặt NULL ở đâu?
- [x] Ở đầu kết quả
- [ ] Ở cuối kết quả
- [ ] Lẫn ngẫu nhiên
- [ ] Bị loại khỏi kết quả
> ASC đặt NULL cuối, DESC đặt NULL đầu; đổi bằng NULLS FIRST/LAST.

## Toán tử ILIKE khác LIKE ở điểm nào?
- [x] Không phân biệt chữ hoa và chữ thường
- [ ] Chỉ khớp chính xác toàn chuỗi
- [ ] Cho phép dùng biểu thức chính quy đầy đủ
- [ ] Bỏ qua mọi khoảng trắng trong chuỗi
> ILIKE là phần mở rộng của PostgreSQL, so khớp không phân biệt hoa thường.

## LIMIT 10 không kèm ORDER BY cho kết quả thế nào?
- [x] 10 dòng bất kỳ, thứ tự không đảm bảo
- [ ] 10 dòng chèn vào bảng sớm nhất
- [ ] 10 dòng có khóa chính nhỏ nhất
- [ ] 10 dòng mới được cập nhật nhất
> Không có ORDER BY thì database trả theo cách tiện nhất cho nó.

## SELECT DISTINCT trên cột có nhiều giá trị NULL trả về gì?
- [x] NULL chỉ xuất hiện một lần
- [ ] Mỗi dòng NULL một lần
- [ ] Không có NULL nào
- [ ] Lỗi không so sánh được
> DISTINCT coi các NULL là giống nhau.

## Muốn tìm mèo chưa có chủ bằng JOIN thì làm thế nào?
- [x] LEFT JOIN owners rồi lọc o.id IS NULL
- [ ] INNER JOIN owners rồi lọc o.id IS NULL
- [ ] LEFT JOIN owners rồi lọc o.id = NULL
- [ ] CROSS JOIN owners rồi lọc o.id IS NULL
> Đây là anti-join: giữ dòng bên trái không có cặp.

## Với LEFT JOIN, đặt điều kiện của bảng phải vào WHERE gây ra điều gì?
- [x] Dòng không có cặp bị loại, thành như INNER JOIN
- [ ] Mọi dòng bảng trái vẫn được giữ, chỉ cột bảng phải thành NULL
- [ ] Bảng phải được giữ toàn bộ dòng
- [ ] Kết quả trở thành tích Descartes
> Muốn giữ dòng bảng trái thì đặt điều kiện đó ở ON.

## Tại sao SUM(shipping_fee) sai sau khi JOIN orders với order_items?
- [x] Phí ship lặp lại theo số dòng hàng của đơn
- [ ] SUM bỏ qua các đơn chỉ có một dòng hàng
- [ ] JOIN làm phí ship bị đổi thành NULL
- [ ] SUM tự loại các giá trị giống nhau
> Nhân bản dòng: tổng hợp bảng con trước rồi mới JOIN.

## Scalar subquery là gì?
- [x] Truy vấn con trả đúng một giá trị
- [ ] Truy vấn con trả về một bảng nhiều cột
- [ ] Truy vấn con chỉ chạy được trong FROM
- [ ] Truy vấn con tự gọi chính nó
> Scalar subquery dùng được như một hằng số.

## Vì sao NOT IN (subquery) có thể trả về rỗng ngoài ý muốn?
- [x] Subquery có NULL làm điều kiện không bao giờ đúng
- [ ] NOT IN chỉ so sánh với đúng dòng đầu tiên mà subquery trả về
- [ ] NOT IN không dùng được với cột số nguyên
- [ ] Subquery luôn bị giới hạn 100 dòng
> Dùng NOT EXISTS để tránh bẫy NULL.

## CTE được viết bằng từ khóa nào và dùng để làm gì?
- [x] WITH, đặt tên cho bước trung gian
- [ ] VIEW, lưu bảng tạm vĩnh viễn
- [ ] TEMP, tạo index tạm thời
- [ ] USING, ghép hai bảng cùng cột
> CTE giúp truy vấn nhiều bước dễ đọc từ trên xuống.

## Vì sao nên dùng timestamptz cho thời điểm xảy ra sự kiện?
- [x] Lưu mốc theo UTC, hiển thị đúng theo múi giờ
- [ ] Lưu kèm tên múi giờ gốc của người nhập
- [ ] Tốn ít dung lượng hơn kiểu date
- [ ] Tự cập nhật khi dòng bị sửa
> timestamptz biểu diễn một thời điểm tuyệt đối.

## Số điện thoại nên lưu kiểu gì?
- [x] Chuỗi
- [ ] Số nguyên bigint
- [ ] Số numeric
- [ ] Số thực double
> Số 0 đầu và dấu + sẽ mất nếu lưu dạng số.

## Trong PostgreSQL, text so với varchar(n) về hiệu năng thế nào?
- [x] Gần như không khác nhau
- [ ] text chậm hơn nhiều lần
- [ ] varchar không tạo index được
- [ ] text không so sánh được
> Chỉ dùng varchar(n) khi có giới hạn nghiệp vụ.

## Cột UNIQUE trong PostgreSQL xử lý NULL mặc định ra sao?
- [x] Cho phép nhiều dòng NULL
- [ ] Chỉ cho một dòng NULL
- [ ] Không cho NULL nào
- [ ] Đổi NULL thành chuỗi rỗng
> NULL không được coi là bằng nhau trong ràng buộc UNIQUE mặc định.

## Tùy chọn ON DELETE CASCADE nghĩa là gì?
- [x] Xóa dòng cha thì xóa luôn các dòng con
- [ ] Xóa dòng con thì xóa luôn dòng cha
- [ ] Chặn xóa dòng cha khi còn dòng con
- [ ] Xóa dòng cha thì đặt khóa ngoại về NULL
> CASCADE lan việc xóa từ cha xuống con.
