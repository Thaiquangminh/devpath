---
title: Test tuần 3: Cơ sở dữ liệu
---

## Lương 50, 40, 40, 30 xếp giảm dần. dense_rank của người lương 30 là bao nhiêu?
- [x] 3
- [ ] 4
- [ ] 2
- [ ] 1
> rank cho 4, dense_rank không bỏ số nên cho 3.

## Vì sao NOT IN với truy vấn con có NULL trả về rỗng?
- [x] So sánh với NULL cho kết quả không xác định nên không dòng nào thỏa
- [ ] NULL bằng mọi giá trị
- [ ] PostgreSQL báo lỗi
- [ ] NOT IN chỉ dùng được với chuỗi
> Dùng NOT EXISTS để tránh.

## Index (user_id, created_at) giúp tốt nhất cho truy vấn nào?
- [x] WHERE user_id = 5 ORDER BY created_at DESC LIMIT 20
- [ ] WHERE created_at > '2026-01-01'
- [ ] WHERE lower(user_id::text) = '5'
- [ ] WHERE total > 100
> Cột bằng đứng trước, cột sắp xếp đứng sau.

## EXPLAIN ANALYZE khác EXPLAIN ở điểm nào?
- [x] Chạy thật câu lệnh và cho số liệu thực tế
- [ ] Chỉ kiểm tra cú pháp
- [ ] Tự tạo index còn thiếu
- [ ] Cập nhật thống kê của bảng
> Vì chạy thật nên cẩn thận với UPDATE, DELETE.

## Mức cô lập mặc định của PostgreSQL là gì?
- [x] Read Committed
- [ ] Repeatable Read
- [ ] Serializable
- [ ] Read Uncommitted
> Mỗi câu lệnh thấy bản chụp mới tại lúc nó bắt đầu.

## Cách phòng deadlock hiệu quả nhất khi chuyển tiền giữa hai tài khoản?
- [x] Luôn khóa các tài khoản theo cùng một thứ tự
- [ ] Tăng thời gian chờ khóa
- [ ] Bỏ transaction
- [ ] Dùng Read Uncommitted
> Cùng thứ tự thì không thể hình thành vòng chờ.

## Bản sao đọc bất đồng bộ dễ gây vấn đề gì?
- [x] Người dùng vừa ghi xong có thể đọc thấy dữ liệu cũ
- [ ] Máy chính không ghi được
- [ ] Mất toàn bộ index
- [ ] Mọi truy vấn chậm gấp đôi
> Độ trễ sao chép; xử lý bằng cách đọc máy chính ngay sau khi ghi.

## Khóa phân mảnh tốt cần đặc điểm nào?
- [x] Chia tải đều và có mặt trong hầu hết truy vấn
- [ ] Luôn tăng theo thời gian
- [ ] Có thật ít giá trị khác nhau
- [ ] Là cột kiểu text dài
> Khóa theo thời gian dồn mọi lượt ghi vào một mảnh.
