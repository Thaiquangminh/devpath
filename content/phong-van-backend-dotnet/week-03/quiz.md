---
title: Test tuần 3: Cơ sở dữ liệu
---

## Lương 50, 40, 40, 30 xếp giảm dần. dense_rank của người lương 30 là bao nhiêu?
- [x] 3
- [ ] 4
- [ ] 2
- [ ] 5
> `rank` và `row_number` cho 4; `dense_rank` không bỏ số nên cho 3.

## Vì sao NOT IN với truy vấn con có NULL trả về rỗng?
- [x] So sánh với NULL cho kết quả không xác định nên không dòng nào thỏa
- [ ] NULL được coi là khớp với mọi giá trị nên mọi dòng bị loại
- [ ] Truy vấn con dừng ở dòng NULL đầu tiên nên danh sách thành rỗng
- [ ] NULL bị bỏ qua trong danh sách nên không còn gì để so sánh
> `x NOT IN (1, NULL)` thành `x <> 1 AND x <> NULL`, vế sau là không biết. Dùng `NOT EXISTS` để tránh.

## Index (user_id, created_at) giúp tốt nhất cho truy vấn nào?
- [x] WHERE user_id = 5 ORDER BY created_at DESC LIMIT 20
- [ ] `WHERE created_at > '2026-01-01' ORDER BY user_id LIMIT 20`
- [ ] `WHERE user_id > 5 ORDER BY created_at DESC LIMIT 20`
- [ ] `WHERE user_id = 5 OR created_at > '2026-01-01'`
> Cột so bằng đứng trước, cột sắp xếp đứng sau. Khi `user_id` là một khoảng thì `created_at` không còn sẵn thứ tự.

## EXPLAIN ANALYZE khác EXPLAIN ở điểm nào?
- [x] Chạy thật câu lệnh và cho số liệu thực tế
- [ ] Cập nhật thống kê bảng trước rồi mới lập kế hoạch
- [ ] Hiện thêm các kế hoạch khác đã bị loại
- [ ] Ước lượng kỹ hơn bằng cách đọc thử một mẫu dòng
> Nó chạy thật nên cẩn thận với `UPDATE`, `DELETE`. Cập nhật thống kê là lệnh `ANALYZE` đứng riêng.

## Mức cô lập mặc định của PostgreSQL là gì?
- [x] Read Committed
- [ ] Repeatable Read
- [ ] Serializable
- [ ] Read Uncommitted
> Mỗi câu lệnh thấy bản chụp mới tại lúc nó bắt đầu. Repeatable Read là mặc định của MySQL InnoDB.

## Cách phòng deadlock hiệu quả nhất khi chuyển tiền giữa hai tài khoản?
- [x] Luôn khóa các tài khoản theo cùng một thứ tự
- [ ] Khóa tài khoản gửi trước, tài khoản nhận sau
- [ ] Dùng mức Serializable cho cả giao dịch
- [ ] Đặt `lock_timeout` ngắn rồi thử lại
> Cùng thứ tự thì không thể hình thành vòng chờ. Khóa bên gửi trước thì hai chiều chuyển ngược nhau vẫn tạo vòng; timeout chỉ xử lý sau khi đã kẹt.

## Bản sao đọc bất đồng bộ dễ gây vấn đề gì?
- [x] Người dùng vừa ghi xong có thể đọc thấy dữ liệu cũ
- [ ] Lệnh ghi phải chờ bản sao xác nhận nên chậm đi
- [ ] Hai người ghi vào hai bản sao rồi xung đột nhau
- [ ] Bản sao trả về dữ liệu chưa commit ở máy chính
> Độ trễ sao chép; xử lý bằng cách đọc máy chính ngay sau khi ghi. Chờ xác nhận là đặc điểm của sao chép đồng bộ.

## Khóa phân mảnh tốt cần đặc điểm nào?
- [x] Chia tải đều và có mặt trong hầu hết truy vấn
- [ ] Tăng dần theo thời gian để dễ thêm mảnh
- [ ] Ít giá trị khác nhau để dễ quản lý
- [ ] Là khóa chính, dù ít truy vấn nào lọc theo nó
> Khóa theo thời gian dồn mọi lượt ghi vào một mảnh. Khóa chia đều nhưng không có trong truy vấn thì lần nào cũng phải hỏi mọi mảnh.

## Tìm phòng không có nhân viên, cột khóa ngoại có thể NULL. Viết an toàn?
- [x] `NOT EXISTS`
- [ ] `NOT IN` với truy vấn con
- [ ] `LEFT JOIN` rồi `count(*) = 0`
- [ ] `<> ALL` với truy vấn con
> `NOT IN` và `<> ALL` gặp NULL đều trả rỗng; `count(*)` sau `LEFT JOIN` ít nhất là 1.

## Lọc nhóm có hơn 5 đơn thì đặt điều kiện ở đâu?
- [x] `HAVING`
- [ ] `WHERE`
- [ ] `ON`
- [ ] `FILTER`
> `WHERE` chạy trước khi gộp nhóm nên chưa có số đếm. `FILTER` chỉ chọn dòng nào được tính vào hàm gộp.

## So doanh thu với ngày liền trước trong cùng truy vấn. Hàm nào?
- [x] `lag`
- [ ] `lead`
- [ ] `first_value`
- [ ] `dense_rank`
> `lag` lấy giá trị dòng trước, `lead` lấy dòng sau.

## `SELECT` dùng bí danh cột trong `WHERE` cùng cấp thì lỗi. Vì sao?
- [x] `WHERE` được xử lý trước `SELECT`
- [ ] Bí danh chỉ thấy được trong truy vấn con
- [ ] Bí danh phải viết trong dấu nháy kép
- [ ] Bí danh chỉ dùng được với hàm gộp
> Theo thứ tự logic, lúc `WHERE` chạy thì bí danh chưa có. `ORDER BY` chạy sau `SELECT` nên dùng được.

## `ORDER BY created_at DESC LIMIT 20` theo một user. Index hợp?
- [x] `(user_id, created_at DESC)`
- [ ] `(created_at DESC, user_id)`
- [ ] `(user_id)`
- [ ] `(created_at DESC)`
> Lọc và sắp cùng một index: tới đúng user rồi đọc 20 dòng đầu. Đảo thứ tự cột thì phải lội qua đơn của mọi người.

## `WHERE lower(email) = 'a@x.com'` không dùng index trên `email`. Sửa?
- [x] Index trên `lower(email)`
- [ ] Index hash trên `email`
- [ ] Index B-tree với `text_pattern_ops`
- [ ] Index một phần `WHERE email IS NOT NULL`
> Hàm quanh cột cần index biểu thức. Mọi index trên `email` đều lưu giá trị gốc, không phải giá trị đã viết thường.

## `EXPLAIN ANALYZE` một câu `UPDATE` trên production cần lưu ý gì?
- [x] Câu lệnh được chạy thật
- [ ] Số liệu chỉ là ước lượng
- [ ] Thống kê của bảng bị ghi lại
- [ ] Kế hoạch được lưu vào cache
> Muốn đo an toàn thì bọc trong transaction rồi rollback, và nhớ rằng khóa vẫn bị giữ trong lúc đó.

## Trong InnoDB, mỗi bảng có mấy clustered index?
- [x] Một
- [ ] Tối đa hai
- [ ] Mỗi index một cái
- [ ] Không, trừ khi khai báo
> Dữ liệu chỉ sắp được theo một cách. Không khai báo khóa chính thì InnoDB tự chọn khóa duy nhất hoặc tạo khóa ẩn.

## Trong PostgreSQL, Read Uncommitted hoạt động như mức nào?
- [x] Read Committed
- [ ] Đọc bẩn
- [ ] Repeatable Read
- [ ] Snapshot
> PostgreSQL chấp nhận cú pháp này nhưng không bao giờ đọc bẩn.

## MVCC đem lại điều gì nổi bật nhất?
- [x] Đọc và ghi không chặn nhau
- [ ] Hai bên ghi cùng một dòng không chặn nhau
- [ ] Không cần khóa để giữ ràng buộc duy nhất
- [ ] Mọi mức cô lập đều cho cùng kết quả
> Người đọc dùng phiên bản cũ trong khi người khác ghi. Hai bên cùng ghi một dòng thì vẫn phải chờ nhau.

## Người dùng lưu xong đọc lại từ replica thấy dữ liệu cũ. Xử lý?
- [x] Đọc ngay sau ghi từ primary
- [ ] Tăng mức cô lập của phiên trên replica
- [ ] Thêm replica để chia bớt tải đọc
- [ ] Bọc lệnh ghi và lệnh đọc trong một transaction
> Do sao chép bất đồng bộ. Mức cô lập chỉ có nghĩa trong một máy; transaction cũng không trải qua hai máy.

## Khi mạng chia cắt, hệ thống chọn CP sẽ làm gì?
- [x] Từ chối phục vụ để khỏi sai
- [ ] Trả dữ liệu cũ kèm cảnh báo
- [ ] Nhận ghi cả hai phía rồi gộp sau
- [ ] Bỏ khả năng chịu chia cắt mạng
> Ưu tiên nhất quán. Trả dữ liệu cũ hay gộp sau là cách của AP; chia cắt mạng thì không ai chọn bỏ được.

## `WHERE status <> 'paid'` bỏ sót các đơn có `status` là NULL. Viết thế nào để lấy cả chúng?
- [x] `status IS DISTINCT FROM 'paid'`
- [ ] `NOT (status = 'paid')`
- [ ] `status <> 'paid' OR status = NULL`
- [ ] `status NOT IN ('paid')`
> So sánh với NULL cho "không biết", và phủ định của "không biết" vẫn vậy. `= NULL` không bao giờ đúng, phải viết `IS NULL`.

## Khách có 3 đơn và 2 địa chỉ. `JOIN` cả hai bảng rồi `sum(orders.total)` cho kết quả gì?
- [x] Gấp đôi tổng tiền thật
- [ ] Đúng bằng tổng tiền thật
- [ ] Gấp ba tổng tiền thật
- [ ] Gấp sáu tổng tiền thật
> Mỗi đơn lặp lại theo 2 địa chỉ nên được cộng hai lần. Tính tổng trong truy vấn con trước rồi mới nối.

## Có `UNIQUE (email)` trong PostgreSQL. Thêm được mấy dòng có `email` là NULL, theo mặc định?
- [x] Bao nhiêu cũng được
- [ ] Đúng một dòng
- [ ] Không dòng nào
- [ ] Tối đa hai dòng
> Mặc định các NULL được coi là khác nhau. Từ PostgreSQL 15 có `UNIQUE NULLS NOT DISTINCT` để chỉ cho một NULL.

## Bảng `orders` có khóa ngoại `user_id` nhưng không có index trên cột này. Thao tác nào chậm bất ngờ?
- [x] Xóa một người dùng
- [ ] Thêm một đơn mới
- [ ] Đọc đơn theo `id`
- [ ] Thêm một người dùng
> Xóa ở bảng cha phải tìm xem còn đơn nào trỏ tới, thành quét cả bảng. PostgreSQL không tự tạo index cho cột khóa ngoại.

## Transaction báo commit thành công, một giây sau server mất điện. Dữ liệu còn không, với cấu hình mặc định?
- [x] Còn, vì WAL đã xuống đĩa trước khi báo
- [ ] Mất, vì trang dữ liệu còn nằm trong RAM
- [ ] Còn, vì trang dữ liệu luôn ghi ngay
- [ ] Mất, trừ khi có bản sao đọc
> Khi bật lại, PostgreSQL chạy lại WAL để khôi phục. Trang dữ liệu được ghi xuống sau, nên không cần chờ lúc commit.

## Kiểm tra email chưa có bằng `SELECT`, rồi `INSERT`. Hai người đăng ký cùng lúc. Cách chặn trùng chắc chắn?
- [x] Ràng buộc `UNIQUE` ở database
- [ ] Bọc hai câu trong Read Committed
- [ ] Chạy `SELECT` thêm một lần nữa
- [ ] Khóa nút đăng ký ở giao diện
> Cả hai cùng thấy "chưa có" trước khi bên nào ghi. Chỉ ràng buộc ở database mới chặn được, ứng dụng bắt lỗi rồi báo cho người dùng.

## Khi nào nên **bỏ** một index đang có?
- [x] Khi không truy vấn nào dùng, chỉ làm chậm ghi
- [ ] Khi bảng vượt quá một triệu dòng
- [ ] Khi index lớn hơn một phần mười bảng
- [ ] Khi truy vấn đã được cache ở Redis
> Xem `idx_scan` trong `pg_stat_user_indexes` đủ lâu, cả trên bản sao đọc. Nhớ chừa index phục vụ khóa chính và `UNIQUE`.

## Dữ liệu sự kiện 5 năm, báo cáo chỉ đọc tháng gần nhất. Phân vùng theo tháng có lợi khi truy vấn thế nào?
- [x] Có điều kiện trên cột ngày
- [ ] Có điều kiện trên mã người dùng
- [ ] Không có điều kiện nào cả
- [ ] Có `ORDER BY` theo mã sự kiện
> Có điều kiện ngày thì database bỏ qua các phân vùng khác. Thiếu nó, truy vấn phải chạm mọi phân vùng, có khi chậm hơn bảng thường.
