---
title: Test tuần 1: Mô hình dữ liệu và SQL nâng cao
---

## Vì sao kiểm tra trùng email ở ứng dụng là chưa đủ?
- [x] Hai request cùng lúc có thể cùng thấy là chưa có
- [ ] Ứng dụng so sánh phân biệt hoa thường còn database thì không
- [ ] Truy vấn kiểm tra có thể đọc từ bản sao bị trễ
- [ ] Kiểm tra ở ứng dụng làm chậm thêm một vòng mạng
> Chỉ ràng buộc UNIQUE mới chặn được trường hợp đua. Đọc bản sao trễ cũng gây lỗi, nhưng đọc máy chính thì trường hợp đua vẫn còn.

## Điều gì xảy ra khi NOT IN gặp một giá trị NULL trong danh sách?
- [x] Kết quả thành không biết nên không dòng nào được trả về
- [ ] NULL bị bỏ qua, các giá trị còn lại so như thường
- [ ] PostgreSQL báo lỗi vì không so được với NULL
- [ ] Mọi dòng được trả về, kể cả dòng có trong danh sách
> Dùng NOT EXISTS để tránh. `NOT IN` là chuỗi `<>` nối bằng `AND`, một vế không biết thì không bao giờ ra đúng.

## Vì sao lưu giá vào dòng hàng của đơn không phải trùng lặp?
- [x] Đó là giá tại thời điểm mua, không đổi theo giá hiện hành
- [ ] Đó là trùng lặp nhưng chấp nhận được vì đọc nhanh hơn
- [ ] Đó là khóa ngoại tới bảng giá nên không tính là trùng
- [ ] Đó là phi chuẩn hóa, cần trigger giữ khớp với giá gốc
> Hỏi xem khi giá gốc đổi thì giá trị này có phải đổi theo không. Giữ khớp với giá gốc chính là làm sai hóa đơn cũ.

## Dùng gì để chặn hai lịch đặt phòng chồng giờ?
- [x] Exclusion constraint trên phòng và khoảng thời gian
- [ ] `UNIQUE` trên phòng, giờ bắt đầu và giờ kết thúc
- [ ] `CHECK` so giờ bắt đầu với các lịch khác
- [ ] Index GiST trên phòng và khoảng thời gian
> CHECK chỉ nhìn được một dòng. `UNIQUE` chỉ chặn hai lịch giống hệt; index GiST thường không cấm gì.

## sum bị nhân lên sau khi thêm một join, vì sao?
- [x] Quan hệ một nhiều thứ hai làm mỗi dòng lặp lại
- [ ] `INNER JOIN` làm mất dòng nên phải cộng bù
- [ ] Join thiếu index nên đọc lặp nhiều lần
- [ ] `GROUP BY` thiếu cột của bảng vừa thêm
> Gộp từng bên trước khi join. Thiếu index chỉ làm chậm, không làm sai số.

## Kiểu nào nên dùng cho thời điểm xảy ra sự kiện?
- [x] timestamptz
- [ ] `timestamp`
- [ ] `text` theo ISO 8601
- [ ] `date` và `time` riêng
> Nó đại diện cho một khoảnh khắc, không phụ thuộc múi giờ của phiên. `timestamp` không biết giờ đó thuộc múi nào.

## Nhược điểm chính của UUID v4 làm khóa chính?
- [x] Ngẫu nhiên nên ghi rải khắp index
- [ ] Có thể đoán được giá trị kế tiếp
- [ ] Dễ trùng khi nhiều máy cùng sinh
- [ ] Không so sánh hay sắp xếp được
> UUID v7 tăng theo thời gian nên khắc phục được. Đoán được là nhược điểm của id tăng dần; UUID v4 thì gần như không trùng.

## Phần nào nên để trong JSONB?
- [x] Thuộc tính linh hoạt, ít khi lọc hoặc ràng buộc
- [ ] Mã tham chiếu tới bảng khác, cần khóa ngoại
- [ ] Trạng thái được lọc và sửa trong mỗi request
- [ ] Số tiền cần cộng trong báo cáo
> Thứ hay lọc và cần ràng buộc phải là cột. JSONB không có khóa ngoại và mỗi lần sửa đều ghi lại cả giá trị.

## `id NOT IN (SELECT khach_id FROM don)` trả rỗng dù có khách chưa mua. Nguyên nhân?
- [x] Danh sách con có NULL
- [ ] Kiểu của `id` và `khach_id` khác nhau
- [ ] Danh sách con quá dài nên bị cắt
- [ ] `don` thiếu index trên `khach_id`
> Dùng `NOT EXISTS` thay thế. Khác kiểu thì báo lỗi, thiếu index thì chỉ chậm.

## Cột `email UNIQUE` vẫn chứa nhiều dòng NULL. Giải thích?
- [x] NULL không được coi là bằng nhau
- [ ] Index `UNIQUE` bỏ qua cột cho phép NULL
- [ ] NULL được lưu thành chuỗi rỗng khác nhau
- [ ] Ràng buộc đang ở trạng thái `NOT VALID`
> PostgreSQL 15 có `NULLS NOT DISTINCT`. NULL vẫn nằm trong index, chỉ là không coi là trùng nhau.

## Bảng đơn lưu cả `ma_tinh` và `ten_tinh`. Vi phạm?
- [x] 3NF
- [ ] 1NF
- [ ] 2NF
- [ ] Không vi phạm
> Cột phụ thuộc vào cột không phải khóa. 2NF nói về phụ thuộc vào một phần của khóa ghép; ở đây khóa chỉ là mã đơn.

## Cột `so_dien_thoai` chứa nhiều số ngăn bằng dấu phẩy. Sửa?
- [x] Tách thành bảng riêng mỗi số một dòng
- [ ] Đổi sang cột mảng `text[]` có index GIN
- [ ] Tạo ba cột `sdt1`, `sdt2`, `sdt3`
- [ ] Giữ chuỗi, thêm index trigram để tìm
> Mỗi ô một giá trị. Mảng tìm được nhưng không gắn thêm được loại số hay ràng buộc cho từng số.

## Tổng doanh thu theo trạng thái trong một lần quét. Cú pháp gọn?
- [x] `count(*) FILTER (WHERE ...)`
- [ ] `count(*) OVER (PARTITION BY ...)`
- [ ] `count(*) ... HAVING ...`
- [ ] `count(DISTINCT ...)`
> `FILTER` gọn hơn nhiều `CASE`. `OVER` không gộp dòng, còn `HAVING` lọc cả nhóm sau khi đếm.

## Báo cáo theo ngày bị thiếu những ngày không có đơn. Sửa?
- [x] `generate_series` rồi `LEFT JOIN`
- [ ] `COALESCE(count(*), 0)`
- [ ] `GROUP BY ROLLUP` theo ngày
- [ ] `FULL JOIN` với bảng khách
> Sinh đủ ngày trước rồi ghép. `ROLLUP` thêm dòng tổng, không thêm ngày bị thiếu.

## Duyệt cây danh mục bằng `WITH RECURSIVE` bị chạy mãi. Thiếu gì?
- [x] Chốt chặn vòng
- [ ] `ORDER BY` ở phần đệ quy
- [ ] Index trên cột cha
- [ ] `DISTINCT` ở câu ngoài
> Dùng `CYCLE` hoặc giới hạn độ sâu. Câu ngoài chỉ chạy khi phần đệ quy đã xong, mà nó thì không xong.

## Ai cũng đoán được số đơn qua URL `id` tăng dần và xem đơn người khác. Sửa gốc?
- [x] Kiểm tra quyền sở hữu
- [ ] Đổi `id` sang UUID v4
- [ ] Mã hóa `id` trước khi đưa vào URL
- [ ] Giới hạn số request mỗi phút
> Id khó đoán không phải bảo mật. UUID chỉ khó đoán; link bị chia sẻ hay lộ trong log thì vẫn xem được.

## `timestamptz` lưu gì?
- [x] Một thời điểm, quy về UTC
- [ ] Thời điểm kèm tên múi giờ
- [ ] Giờ địa phương của máy chủ
- [ ] Thời điểm và khoảng lệch lúc nhập
> Múi giờ không được lưu lại. Cần nhớ múi giờ gốc thì phải thêm một cột.

## Khi nào nên kéo một khóa JSONB thành cột?
- [x] Khi thường lọc hay ràng buộc theo nó
- [ ] Khi giá trị của nó dài hơn 2 kB
- [ ] Khi nó nằm sâu quá hai tầng
- [ ] Khi nó chỉ có ở một số ít dòng
> Cột cho thống kê và ràng buộc tốt hơn. Chỉ có ở ít dòng lại là lý do hợp để ở lại JSONB.

## Lệch số ở cột tổng phi chuẩn hóa nên được phòng thế nào?
- [x] Cập nhật trong cùng transaction
- [ ] Cập nhật ngay sau khi commit
- [ ] Đánh index trên cột tổng
- [ ] Làm tròn khi so hai số
> Hai thay đổi cùng thành công hoặc thất bại. Cập nhật sau commit thì tiến trình sập ở giữa là lệch.

## EAV làm truy vấn năm thuộc tính thế nào?
- [x] Cần nhiều lần tự join
- [ ] Cần một index cho mỗi thuộc tính
- [ ] Cần một truy vấn đệ quy
- [ ] Cần đổi kiểu sang JSONB trước
> Mỗi thuộc tính là một dòng riêng. Index `(attr, value)` chung vẫn dùng được, nhưng số lần join thì không giảm.

## `SELECT sum(total) FROM orders WHERE customer_id = 999`, khách này chưa có đơn. Kết quả?
- [x] Một dòng, giá trị NULL
- [ ] Một dòng, giá trị 0
- [ ] Không có dòng nào
- [ ] Lỗi vì không có gì để cộng
> Hàm gộp không có `GROUP BY` luôn trả một dòng, và `sum` của tập rỗng là NULL. Dùng `coalesce(sum(total), 0)`. Riêng `count` mới trả 0.

## Xóa khách phải giữ lại đơn hàng cũ để làm kế toán. Khóa ngoại nên đặt gì?
- [x] `RESTRICT`, và ẩn danh khách thay vì xóa
- [ ] `CASCADE`, rồi khôi phục đơn từ bản sao lưu
- [ ] Bỏ khóa ngoại để đơn trỏ tới id cũ
- [ ] `CASCADE`, vì đơn không còn khách là vô nghĩa
> Đơn hàng có giá trị riêng, không "thuộc về" khách. Bỏ khóa ngoại thì đơn trỏ vào chỗ không tồn tại và không ai biết.

## `lag(total) OVER (PARTITION BY shop ORDER BY month)` của tháng đầu tiên mỗi cửa hàng trả gì?
- [x] NULL
- [ ] 0
- [ ] Giá trị tháng cuối của cửa hàng trước
- [ ] Chính giá trị của tháng đó
> Không có dòng trước **trong cùng phân vùng**. Cần số 0 thì ghi `lag(total, 1, 0)`. Không có `PARTITION BY` thì mới lấy nhầm sang cửa hàng khác.

## Thêm cột `total` phi chuẩn hóa, cập nhật bằng job mỗi đêm. Trang chi tiết đơn hiển thị cột này. Người dùng gặp gì?
- [x] Sửa đơn xong vẫn thấy tổng cũ tới hôm sau
- [ ] Trang chậm hơn vì phải tính lại tổng
- [ ] Đơn mới bị chặn cho tới khi job chạy
- [ ] Không gì cả, vì job luôn sửa đúng số
> Số lệch cho tới lần chạy kế tiếp. Job đêm hợp để **đối soát**, còn cập nhật phải nằm trong cùng transaction với dòng hàng.

## `EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id)` lợi gì so với `JOIN` rồi `DISTINCT`?
- [x] Dừng ở đơn đầu tiên, không nhân dòng
- [ ] Trả về được cả cột của bảng đơn hàng
- [ ] Chạy được khi `customer_id` không có index
- [ ] Không cần lập kế hoạch thực thi
> `JOIN` sinh một dòng cho mỗi đơn rồi mới bỏ trùng. `EXISTS` không lấy được cột của đơn; cần cột đó thì mới join.

## Bảng `orders` 500 triệu dòng khóa chính `int`, tăng 3 triệu mỗi ngày. Việc nào cần lên lịch sớm?
- [x] Chuyển sang `bigint` trước khi hết số
- [ ] Đánh lại id từ 1 vào cuối năm
- [ ] Xóa đơn cũ để lấy lại id đã dùng
- [ ] Đổi khóa chính sang mã đơn dạng chữ
> `int` hết ở khoảng 2,1 tỉ, tức còn chừng 530 ngày. Sequence không tự dùng lại id của dòng đã xóa.

## Vì sao nên dùng `INSERT ... RETURNING id` thay vì `INSERT` rồi `SELECT max(id)`?
- [x] Người khác có thể chèn xen vào giữa
- [ ] `max(id)` không dùng được index
- [ ] `RETURNING` chạy ngoài transaction nên nhanh
- [ ] `max(id)` luôn trả về id của phiên khác
> `max(id)` có thể là dòng của người khác. Nó đọc rất nhanh nhờ index, vấn đề là **sai**, không phải chậm.

## Cột JSONB `data` có khóa `phone`, muốn mỗi số điện thoại chỉ xuất hiện một lần trong bảng. Làm được không?
- [x] Được, unique index trên `(data->>'phone')`
- [ ] Không, JSONB không ràng buộc được gì
- [ ] Được, dùng `CHECK` đếm số dòng trùng
- [ ] Không, trừ khi đổi JSONB sang `json`
> Unique index trên biểu thức vẫn hoạt động. `CHECK` không được xem các dòng khác. Nhưng khóa đã cần ràng buộc thì nên tách thành cột.
