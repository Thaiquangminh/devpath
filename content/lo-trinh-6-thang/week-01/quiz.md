---
title: Test tuần 1: Nền tảng SQL và PostgreSQL
---

## Mệnh đề nào lọc các dòng TRƯỚC khi gom nhóm?
- [x] WHERE
- [ ] HAVING
- [ ] GROUP BY
- [ ] FILTER
> WHERE lọc từng dòng trước GROUP BY; HAVING lọc nhóm sau khi gom.

## HAVING được dùng để làm gì?
- [x] Lọc các nhóm sau GROUP BY (thường dùng với hàm tổng hợp)
- [ ] Lọc từng dòng trước khi GROUP BY gom chúng lại
- [ ] Lọc các dòng đi vào riêng một hàm tổng hợp
- [ ] Lọc kết quả sau khi ORDER BY đã sắp xếp
> HAVING áp dụng lên kết quả tổng hợp, ví dụ HAVING COUNT(*) > 5.

## Biểu thức NULL = NULL trong SQL trả về gì?
- [x] NULL (không xác định)
- [ ] TRUE
- [ ] FALSE
- [ ] Báo lỗi kiểu
> So sánh với NULL luôn cho NULL (unknown), không phải TRUE.

## Cách đúng để lọc các dòng có giá trị rỗng (NULL) ở cột email?
- [x] WHERE email IS NULL
- [ ] WHERE email = NULL
- [ ] WHERE email IN (NULL)
- [ ] WHERE email = ''
> Chỉ dùng IS NULL / IS NOT NULL để kiểm tra NULL.

## SELECT DISTINCT c_mktsegment FROM customer; làm gì?
- [x] Trả về mỗi giá trị c_mktsegment một lần, loại bỏ trùng
- [ ] Trả về các giá trị chỉ xuất hiện đúng một lần
- [ ] Đếm số khách hàng của mỗi c_mktsegment
- [ ] Trả về mỗi khách hàng một lần, bỏ khách trùng tên
> DISTINCT chỉ loại trùng trong kết quả, không đổi dữ liệu bảng.

## Nếu không ghi ASC/DESC thì ORDER BY mặc định sắp xếp thế nào?
- [x] Tăng dần (ASC)
- [ ] Giảm dần (DESC)
- [ ] Theo thứ tự khóa chính của bảng
- [ ] Theo thứ tự dòng được chèn vào
> Mặc định là ASC.

## LIMIT 5 OFFSET 10 nghĩa là gì?
- [x] Bỏ qua 10 dòng đầu, lấy 5 dòng tiếp theo
- [ ] Lấy 5 dòng đầu rồi bỏ tiếp 10 dòng sau đó
- [ ] Lấy từ dòng thứ 5 đến hết dòng thứ 10
- [ ] Bỏ qua 5 dòng đầu, lấy 10 dòng tiếp theo
> OFFSET bỏ qua N dòng, LIMIT là số dòng lấy ra.

## INNER JOIN trả về những dòng nào?
- [x] Chỉ các dòng khớp điều kiện ở cả hai bảng
- [ ] Mọi dòng bảng trái, kèm dòng khớp ở bảng phải
- [ ] Mọi dòng của cả hai bảng, khớp hoặc không khớp
- [ ] Mỗi dòng bảng trái đúng một lần nếu có dòng khớp
> INNER JOIN chỉ giữ cặp dòng thỏa điều kiện ON.

## LEFT JOIN khác INNER JOIN ở điểm nào?
- [x] Giữ mọi dòng bảng trái, cột bảng phải là NULL nếu không khớp
- [ ] Giữ mọi dòng bảng phải, cột bảng trái là NULL nếu không khớp
- [ ] Chỉ giữ các dòng bảng trái không khớp với bảng phải
- [ ] Giữ mỗi dòng bảng trái đúng một lần dù khớp nhiều dòng
> LEFT JOIN bảo toàn bảng bên trái.

## COUNT(*) và COUNT(cot) khác nhau thế nào?
- [x] COUNT(cot) bỏ qua các giá trị NULL, COUNT(*) đếm mọi dòng
- [ ] COUNT(cot) đếm số giá trị khác nhau, COUNT(*) đếm mọi dòng
- [ ] COUNT(*) bỏ qua dòng toàn NULL, COUNT(cot) đếm mọi dòng
- [ ] COUNT(cot) đếm NULL như số 0, COUNT(*) đếm mọi dòng
> COUNT(col) chỉ đếm giá trị khác NULL.

## Kiểu dữ liệu nào phù hợp nhất để lưu số tiền cần chính xác tuyệt đối?
- [x] NUMERIC(12,2)
- [ ] REAL
- [ ] DOUBLE PRECISION
- [ ] NUMERIC(12,0)
> NUMERIC lưu chính xác; FLOAT/REAL có sai số làm tròn nhị phân.

## PRIMARY KEY tương đương với tổ hợp ràng buộc nào?
- [x] UNIQUE + NOT NULL
- [ ] UNIQUE + CHECK
- [ ] UNIQUE + DEFAULT
- [ ] UNIQUE + REFERENCES
> Khóa chính phải duy nhất và không NULL.

## WHERE c_name LIKE 'A%' lọc ra những tên nào?
- [x] Bắt đầu bằng chữ A
- [ ] Kết thúc bằng chữ A hoặc chữ a
- [ ] Bắt đầu bằng chữ A hoặc chữ a
- [ ] Chứa chữ A ở vị trí bất kỳ
> % là ký tự đại diện cho chuỗi bất kỳ; 'A%' = bắt đầu bằng A.

## Thứ tự thực thi logic của một câu SELECT là?
- [x] FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY
- [ ] FROM → WHERE → GROUP BY → SELECT → HAVING → ORDER BY
- [ ] FROM → GROUP BY → WHERE → HAVING → SELECT → ORDER BY
- [ ] SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY
> Vì vậy alias khai báo ở SELECT không dùng được trong WHERE.

## Trong quan hệ 1-N giữa owners và cats, khóa ngoại nên đặt ở đâu?
- [x] Ở bảng cats, cột owner_id
- [ ] Ở bảng owners, cột cat_id
- [ ] Ở cả hai bảng, mỗi bên một cột
- [ ] Ở bảng trung gian owner_cats
> Khóa ngoại nằm ở phía "nhiều".

## Quan hệ nhiều-nhiều giữa user và mèo được xin nhận nuôi cần gì?
- [x] Bảng trung gian chứa hai khóa ngoại
- [ ] Cột mảng id mèo đặt trong bảng users
- [ ] Khóa ngoại cat_id đặt trong bảng users
- [ ] Khóa ngoại user_id đặt trong bảng cats
> N-N được tách thành hai quan hệ 1-N qua bảng trung gian.

## Khi nào quan hệ 1-1 thường được tách thành hai bảng?
- [x] Dữ liệu tùy chọn hoặc nhạy cảm cần tách riêng
- [ ] Khi một dòng ở bảng này ứng với nhiều dòng bảng kia
- [ ] Khi hai nhóm cột luôn được đọc cùng nhau
- [ ] Khi một cột lặp lại cùng giá trị ở nhiều dòng
> 1-1 hiếm, chủ yếu vì bảo mật hoặc dữ liệu tùy chọn.

## Khi khảo sát hệ thống có sẵn, bước đầu để tìm thực thể là gì?
- [x] Đọc màn hình, API, code và gạch chân danh từ
- [ ] Liệt kê các bảng hiện có và coi mỗi bảng là một thực thể
- [ ] Liệt kê các endpoint và coi mỗi endpoint là một thực thể
- [ ] Vẽ ERD theo cảm nhận rồi mới đối chiếu với hệ thống
> Danh từ nghiệp vụ thường ứng với thực thể.

## WHERE age_months <> 12 xử lý dòng có age_months NULL thế nào?
- [x] Loại dòng đó vì kết quả so sánh là unknown
- [ ] Giữ dòng đó vì NULL được xem là khác 12
- [ ] Báo lỗi vì không so sánh được số với NULL
- [ ] Coi NULL là 0 rồi giữ dòng đó lại
> Mọi so sánh với NULL đều cho unknown, WHERE chỉ giữ TRUE.

## Trong PostgreSQL, ORDER BY col DESC mặc định đặt NULL ở đâu?
- [x] Ở đầu kết quả
- [ ] Ở cuối kết quả
- [ ] Ở vị trí như giá trị 0
- [ ] Ở vị trí theo thứ tự chèn
> ASC đặt NULL cuối, DESC đặt NULL đầu; đổi bằng NULLS FIRST/LAST.

## Toán tử ILIKE khác LIKE ở điểm nào?
- [x] Không phân biệt chữ hoa và chữ thường
- [ ] Cho phép dùng biểu thức chính quy thay cho `%` và `_`
- [ ] Bỏ qua dấu tiếng Việt khi so hai chuỗi
- [ ] Tự bỏ khoảng trắng đầu và cuối trước khi so
> ILIKE là phần mở rộng của PostgreSQL, so khớp không phân biệt hoa thường.

## LIMIT 10 không kèm ORDER BY cho kết quả thế nào?
- [x] 10 dòng bất kỳ, thứ tự không đảm bảo
- [ ] 10 dòng được chèn vào bảng sớm nhất
- [ ] 10 dòng có khóa chính nhỏ nhất
- [ ] 10 dòng được cập nhật gần đây nhất
> Không có ORDER BY thì database trả theo cách tiện nhất cho nó.

## SELECT DISTINCT trên cột có nhiều giá trị NULL trả về gì?
- [x] NULL chỉ xuất hiện một lần
- [ ] Mỗi dòng NULL một lần vì NULL khác NULL
- [ ] Không có NULL vì DISTINCT bỏ chúng đi
- [ ] Lỗi vì NULL không so sánh được với nhau
> DISTINCT coi các NULL là giống nhau.

## Muốn tìm mèo chưa có chủ bằng JOIN thì làm thế nào?
- [x] LEFT JOIN owners rồi lọc o.id IS NULL
- [ ] INNER JOIN owners rồi lọc o.id IS NULL
- [ ] LEFT JOIN owners rồi lọc o.id = NULL
- [ ] LEFT JOIN owners với o.id IS NULL đặt trong ON
> Đây là anti-join: giữ dòng bên trái không có cặp.

## Với LEFT JOIN, đặt điều kiện của bảng phải vào WHERE gây ra điều gì?
- [x] Dòng không có cặp bị loại, thành như INNER JOIN
- [ ] Mọi dòng bảng trái vẫn giữ, cột bảng phải thành NULL
- [ ] Các dòng bảng phải không khớp được thêm vào kết quả
- [ ] Điều kiện chỉ áp dụng cho các dòng đã khớp ở ON
> Muốn giữ dòng bảng trái thì đặt điều kiện đó ở ON.

## Tại sao SUM(shipping_fee) sai sau khi JOIN orders với order_items?
- [x] Phí ship lặp lại theo số dòng hàng của đơn
- [ ] SUM bỏ qua các giá trị phí ship trùng nhau
- [ ] JOIN làm phí ship của các dòng sau thành NULL
- [ ] Đơn không có dòng hàng bị tính phí hai lần
> Nhân bản dòng: tổng hợp bảng con trước rồi mới JOIN.

## Scalar subquery là gì?
- [x] Truy vấn con trả đúng một giá trị
- [ ] Truy vấn con trả về đúng một cột nhiều dòng
- [ ] Truy vấn con trả về một bảng dùng trong FROM
- [ ] Truy vấn con tham chiếu cột của truy vấn ngoài
> Scalar subquery dùng được như một hằng số.

## Vì sao NOT IN (subquery) có thể trả về rỗng ngoài ý muốn?
- [x] Subquery có NULL làm điều kiện không bao giờ đúng
- [ ] NOT IN chỉ so với dòng đầu tiên subquery trả về
- [ ] Subquery trả giá trị trùng làm điều kiện bị đảo
- [ ] Cột bên ngoài có NULL làm mọi dòng khác bị loại
> Dùng NOT EXISTS để tránh bẫy NULL.

## CTE được viết bằng từ khóa nào và dùng để làm gì?
- [x] WITH, đặt tên cho bước trung gian
- [ ] VIEW, lưu định nghĩa truy vấn trong database
- [ ] TEMP, tạo bảng tạm sống hết phiên làm việc
- [ ] LATERAL, cho truy vấn con đọc cột bên ngoài
> CTE giúp truy vấn nhiều bước dễ đọc từ trên xuống.

## Vì sao nên dùng timestamptz cho thời điểm xảy ra sự kiện?
- [x] Lưu mốc theo UTC, hiển thị đúng theo múi giờ
- [ ] Lưu kèm tên múi giờ gốc của người nhập
- [ ] Lưu đúng chữ số giờ địa phương người nhập thấy
- [ ] Tự đổi theo luật giờ mới cho lịch hẹn tương lai
> timestamptz biểu diễn một thời điểm tuyệt đối.

## Số điện thoại nên lưu kiểu gì?
- [x] Chuỗi
- [ ] Số nguyên bigint
- [ ] Số numeric(15,0)
- [ ] Số nguyên integer
> Số 0 đầu và dấu + sẽ mất nếu lưu dạng số.

## Trong PostgreSQL, text so với varchar(n) về hiệu năng thế nào?
- [x] Gần như không khác nhau
- [ ] text chậm hơn vì luôn được lưu ngoài dòng
- [ ] varchar(n) nhanh hơn vì độ dài cố định
- [ ] varchar(n) đánh index được còn text thì không
> Chỉ dùng varchar(n) khi có giới hạn nghiệp vụ.

## Cột UNIQUE trong PostgreSQL xử lý NULL mặc định ra sao?
- [x] Cho phép nhiều dòng NULL
- [ ] Chỉ cho một dòng NULL
- [ ] Không cho dòng NULL nào
- [ ] Coi NULL như chuỗi rỗng khi so trùng
> NULL không được coi là bằng nhau trong ràng buộc UNIQUE mặc định.

## Tùy chọn ON DELETE CASCADE nghĩa là gì?
- [x] Xóa dòng cha thì xóa luôn các dòng con
- [ ] Xóa dòng con thì xóa luôn dòng cha
- [ ] Chặn xóa dòng cha khi còn dòng con
- [ ] Xóa dòng cha thì đặt khóa ngoại về NULL
> CASCADE lan việc xóa từ cha xuống con.

## Trạm A có 2 mèo, trạm B chưa có con nào. Cần báo cáo hiện cả B với số 0. Viết thế nào?
- [ ] `shelters LEFT JOIN cats`, đếm bằng `count(*)`
- [ ] `shelters INNER JOIN cats`, đếm bằng `count(*)`
- [x] `shelters LEFT JOIN cats`, đếm bằng `count(cats.id)`
- [ ] `cats LEFT JOIN shelters`, đếm bằng `count(shelters.id)`
> Phải giữ bảng trạm ở bên trái và đếm cột của bảng mèo để trạm trống ra 0.

## `SELECT avg(score) FROM enrollments` với các điểm 8, NULL, 6 cho kết quả?
- [ ] Khoảng 4,67
- [ ] 8
- [x] 7
- [ ] NULL
> `AVG` bỏ qua NULL: (8 + 6) / 2 = 7.

## Một người dùng gửi hai request đăng ký cùng email, cùng lúc. Lớp nào chặn chắc chắn?
- [ ] Cache danh sách email trong bộ nhớ của ứng dụng
- [ ] Nút đăng ký bị khóa ở trình duyệt sau lần bấm đầu
- [ ] Câu `SELECT` kiểm tra trùng trong code trước khi chèn
- [x] Ràng buộc `UNIQUE` trong database
> Hai request có thể cùng qua bước kiểm tra; chỉ database bảo đảm không trùng.

## Vì sao khóa ngoại ở bảng con thường cần index riêng trong PostgreSQL?
- [ ] Thiếu index thì khóa ngoại không kiểm tra được dữ liệu khi chèn
- [x] PostgreSQL không tự tạo, và xóa dòng cha phải dò bảng con
- [ ] Không có index thì không join được hai bảng với nhau
- [ ] Index là nơi PostgreSQL lưu luật `ON DELETE` của khóa ngoại
> Ràng buộc vẫn đúng khi thiếu index, nhưng xóa cha và join theo cột đó chậm.

## `WHERE id NOT IN (SELECT owner_id FROM cats)` trả rỗng dù rõ ràng có chủ chưa có mèo. Vì sao?
- [ ] Bảng `cats` chưa có index trên `owner_id`
- [ ] Subquery thiếu `ORDER BY` nên so sánh sai thứ tự
- [x] Có con mèo mang `owner_id` là NULL
- [ ] `NOT IN` không dùng được với cột kiểu số nguyên
> Một NULL trong danh sách khiến điều kiện không bao giờ đúng; dùng `NOT EXISTS`.

## Lịch sử nơi ở của mèo lưu ở `cat_stays`, đồng thời giữ `cats.shelter_id`. Điều kiện bắt buộc?
- [x] Cập nhật cả hai trong cùng một transaction
- [ ] Không được đặt khóa ngoại cho `cats.shelter_id`
- [ ] Xóa dòng cũ trong `cat_stays` mỗi lần chuyển trạm
- [ ] Hai bảng phải dùng chung một khóa chính
> Một sự thật nằm ở hai nơi thì hai nơi phải đổi cùng nhau, nếu không sẽ lệch.

## Muốn lấy đơn trong ngày 5/3 trên cột `timestamptz` mà không sót đơn lúc 23:59:59.5. Viết thế nào?
- [ ] `= '2026-03-05'`
- [ ] `BETWEEN '2026-03-05' AND '2026-03-05 23:59:59'`
- [x] `>=` đầu ngày 5/3 và `<` đầu ngày 6/3
- [ ] `BETWEEN '2026-03-05' AND '2026-03-05'`
> Khoảng nửa mở bao trọn ngày mà không cần đoán giá trị cuối cùng.

## Sau khi thêm join với bảng ảnh, tổng tiền đơn tăng gấp nhiều lần. Nguyên nhân?
- [x] Mỗi đơn bị lặp theo số ảnh trước khi cộng
- [ ] Database chạy lại truy vấn một lần cho mỗi ảnh và cộng dồn
- [ ] `sum` cộng cả mã ảnh vào cột tiền của đơn
- [ ] Join làm cột tiền đổi sang kiểu số thực nên sai số lớn
> Join một-nhiều nhân dòng của bảng "một"; gộp bảng con trước khi join.

## `WHERE status <> 'sick'` và cột `status` cho phép NULL. Để giữ cả dòng NULL, dùng gì?
- [x] `status IS DISTINCT FROM 'sick'`
- [ ] `status != 'sick' AND status IS NULL`
- [ ] `NOT (status = 'sick')`
- [ ] `status NOT IN ('sick', NULL)`
> `IS DISTINCT FROM` coi NULL là một giá trị so được.

## `LEFT JOIN` rồi `WHERE phai.id IS NULL` dùng để làm gì?
- [ ] Tìm dòng bên phải có khóa bị thiếu
- [x] Tìm dòng bên trái không có dòng khớp
- [ ] Giữ dòng có khóa ngoại bên trái là NULL
- [ ] Loại dòng trùng nhau sau phép join
> Gọi là anti-join.

## `UNION` khác `UNION ALL` ở điểm nào đáng chú ý?
- [ ] `UNION` cho phép hai bên khác số cột
- [x] `UNION` bỏ dòng trùng nên tốn công hơn
- [ ] `UNION ALL` tự sắp xếp kết quả trả về
- [ ] `UNION ALL` bỏ dòng trùng nên chậm hơn
> Không cần bỏ trùng thì dùng `UNION ALL`.

## Xóa toàn bộ dòng test nhưng lỡ quên `WHERE`. Thói quen nào cứu được?
- [ ] Chạy `SELECT` sau khi đã xóa để kiểm
- [ ] Viết câu `DELETE` trên một dòng duy nhất
- [ ] Thêm `LIMIT 10` vào sau câu `DELETE`
- [x] Chạy trong giao dịch và xem số dòng trước
> PostgreSQL không có `DELETE ... LIMIT`; `ROLLBACK` được trước khi commit.

## Bảng `orders` lưu `customer_name` thay vì `customer_id`. Vấn đề lớn nhất?
- [ ] Chuỗi chiếm chỗ nên bảng đầy nhanh
- [ ] Không sắp xếp được đơn theo khách hàng
- [ ] Không đếm được số đơn của mỗi người
- [x] Trùng tên và đổi tên làm mất liên kết
> Khóa phải ổn định và duy nhất.

## `count(c.id)` sau `owners LEFT JOIN cats` cho chủ không có mèo ra mấy?
- [ ] Không có dòng
- [x] 0
- [ ] NULL
- [ ] 1
> Cột bên phải là NULL nên không được đếm.

## Cần lần khám mới nhất của mỗi mèo kèm cả bác sĩ khám. Cách nào gọn trong PostgreSQL?
- [ ] `max(ngay), max(bac_si)` gom theo mã mèo
- [x] `DISTINCT ON (cat_id)` kèm `ORDER BY` phù hợp
- [ ] `GROUP BY cat_id` và chọn thêm cột bác sĩ
- [ ] `ORDER BY ngay DESC LIMIT 1` trên cả bảng
> `max` từng cột có thể ghép hai dòng khác nhau.

## Dữ liệu "quan hệ bạn bè giữa người dùng" là kiểu nào?
- [x] Nhiều-nhiều tự tham chiếu, cần bảng nối
- [ ] Một-một, tách thêm một bảng hồ sơ bạn bè
- [ ] Một-nhiều, thêm cột `friend_id` vào user
- [ ] Không cần bảng, lưu mảng tên vào user
> Mỗi người có nhiều bạn, mỗi bạn cũng vậy.
