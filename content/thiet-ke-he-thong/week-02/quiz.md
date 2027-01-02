---
title: Test tuần 2
---

## Trang chủ ghép bài lúc đọc đang chậm với 2% người dùng theo dõi rất nhiều. Bước đầu hợp lý?
- [x] Đo kế hoạch truy vấn của nhóm đó rồi thử cách rẻ
- [ ] Chuyển toàn bộ hệ thống sang chép sẵn lúc ghi
- [ ] Giới hạn mọi người dùng chỉ được theo dõi tối đa 100 tài khoản
- [ ] Thêm máy ứng dụng cho tới khi trang hết chậm
> Đo đúng nhóm bị chậm trước; cache hoặc mô hình lai có thể đủ.

## Cùng một truy vấn nhanh với người theo dõi ít nhưng chậm với người theo dõi nhiều. Bài học?
- [x] Phải đo trên phân bố dữ liệu thật, cả trường hợp nặng
- [ ] Database chọn kế hoạch thực thi ngẫu nhiên ở mỗi lần chạy
- [ ] Chỉ mục chỉ dùng được cho người dùng mới
- [ ] Nên cấm người dùng nặng trong kiểm thử
> Trung bình che mất trường hợp làm người ta phàn nàn.

## Một dòng cấu hình đếm tổng lượt tải toàn hệ thống được cập nhật ở mọi request. Dấu hiệu khi tải tăng?
- [x] Nhiều phiên chờ khóa, mọi API cùng chậm
- [ ] CPU database thấp và mọi API khác vẫn trả lời nhanh như cũ
- [ ] Dung lượng đĩa tăng gấp đôi mỗi giờ
- [ ] Số đếm bị giảm dần theo thời gian
> Mọi request xếp hàng trên một dòng và giữ kết nối trong lúc chờ.

## Trong transaction có `UPDATE` dòng nóng rồi gọi HTTP 200 ms. Sửa rẻ nhất?
- [x] Đưa lời gọi ra ngoài và cập nhật dòng nóng sau cùng
- [ ] Chia ngay dòng đó thành 1.000 khe riêng trong database
- [ ] Chuyển toàn bộ sang một database NoSQL
- [ ] Tăng kích thước pool kết nối lên gấp mười
> Giảm thời gian giữ khóa thường giải quyết phần lớn vấn đề.

## Cần hiển thị "đã thích" đúng cho người vừa bấm, tổng số được trễ. Thiết kế?
- [x] Ghi quan hệ ngay, cộng tổng theo lô
- [ ] Gom cả quan hệ lẫn tổng số trong bộ nhớ máy
- [ ] Chỉ tăng bộ đếm, khỏi lưu quan hệ
- [ ] Đếm lại toàn bộ quan hệ mỗi lần hiển thị
> Quan hệ là sự thật của cá nhân; tổng là dẫn xuất.

## Số đếm dẫn xuất lệch nguồn ngày một nhiều. Kết luận?
- [x] Đang có lỗi tạo lệch, cần tìm và đối soát
- [ ] Hiện tượng bình thường của hệ nhiều máy, cứ để nguyên
- [ ] Bảng nguồn sai, sửa theo số đếm
- [ ] Cần tăng tần suất hiển thị số đếm
> Lệch tăng dần là tín hiệu của lỗi đang chạy.

## Đội dùng máy tìm kiếm riêng, xóa sản phẩm trong database nhưng vẫn tìm thấy. Thiếu?
- [x] Sự kiện xóa trong đường đồng bộ
- [ ] Chỉ mục B-tree trên khóa chính
- [ ] Bỏ dấu tên sản phẩm đã xóa
- [ ] Tăng TTL của cache trình duyệt
> Đồng bộ phải mang cả việc xóa; đối soát để bắt sót.

## `lower(name) LIKE ...` không dùng chỉ mục trigram tạo trên cột `name`. Vì sao?
- [x] Biểu thức truy vấn không khớp biểu thức được đánh chỉ mục
- [ ] Trigram chỉ hỗ trợ cột kiểu số nguyên
- [ ] Hàm `lower` xóa chỉ mục khi chạy
- [ ] `LIKE` không bao giờ dùng được chỉ mục GIN
> Chỉ mục phải được tạo trên đúng biểu thức, hoặc trên cột đã chuẩn hóa.

## Tìm kiếm trả tài liệu của phòng khác dù bấm vào bị chặn. Lỗ hổng?
- [x] Bộ lọc quyền không nằm trong truy vấn tìm
- [ ] Trang chi tiết kiểm quyền quá chặt
- [ ] Chỉ mục chưa được dựng lại hằng đêm
- [ ] Từ khóa chưa được viết thường hết
> Chỉ tiêu đề và đoạn trích đã là lộ dữ liệu.

## Client chat hiện "đã gửi" ngay khi bấm nút, trước phản hồi. Hậu quả khi mạng lỗi?
- [x] Người gửi tưởng đã tới trong khi tin chưa được lưu
- [ ] Server lưu tin hai lần với cùng số thứ tự
- [ ] Người nhận thấy tin trước người gửi
- [ ] Số chưa đọc của người gửi tăng lên
> "Đã gửi" chỉ đúng khi server đã commit và trả lời.

## Nhóm chat 500 người, mỗi lần ai bật ứng dụng lại phát cho cả nhóm. Nên?
- [x] Chỉ báo hiện diện cho người đang xem
- [ ] Lưu mọi lần bật tắt của từng người vào database
- [ ] Tăng tần suất phát để chính xác hơn
- [ ] Chuyển nhóm sang gửi thư điện tử
> Hiện diện tốn theo bình phương quy mô nhóm nếu phát cho tất cả.

## Một client mạng yếu làm hàng đợi gửi trên server phình to. Xử lý?
- [x] Đặt trần, đóng kết nối và để client tải bù
- [ ] Giữ mọi tin trong bộ nhớ server cho tới khi gửi xong hết
- [ ] Dừng gửi cho mọi client trên máy đó
- [ ] Xóa các tin chưa gửi khỏi database
> Dữ liệu đã bền nên cắt kết nối chậm là an toàn.

## Ba thứ: gợi ý tiền tố, tìm mã đơn chính xác, tìm chữ trong mô tả. Chỉ mục tương ứng?
- [x] B-tree mẫu, B-tree thường, GIN toàn văn
- [ ] GIN toàn văn, GIN trigram, B-tree thường
- [ ] Hash, GIN toàn văn, B-tree mẫu
- [ ] Một GIN trigram cho cả ba là tốt nhất
> Mỗi kiểu tìm hợp một cấu trúc; một chỉ mục cho tất cả thường kém ở hai việc.

## Việc chép feed bị dồn sau giờ cao điểm. Chỉ số cho biết người dùng đang thấy trễ bao nhiêu?
- [x] Tuổi của việc chép chờ lâu nhất
- [ ] Tổng số dòng hiện có trong feed
- [ ] Số người dùng đăng ký mới trong ngày
- [ ] Kích thước chỉ mục khóa chính
> Tuổi việc cũ nhất chính là độ trễ tệ nhất đang diễn ra.

## Lượt xem được gom trong bộ nhớ; đội triển khai 10 lần mỗi ngày. Cần thêm gì?
- [x] Xả bộ đệm khi tắt êm
- [ ] Tắt triển khai trong giờ hành chính
- [ ] Chuyển sang ghi từng lượt một
- [ ] Xóa bộ đếm sau mỗi lần triển khai
> Không xả thì mỗi lần triển khai mất một ít số liệu.

## Phân trang lịch sử chat khi cuộn lên trên. Truy vấn đúng?
- [x] `seq < số nhỏ nhất đang có`, sắp giảm dần, giới hạn
- [ ] `OFFSET` bằng số tin đang hiển thị
- [ ] Tải toàn bộ hội thoại rồi cắt ở client
- [ ] Lọc theo giờ trên máy của người dùng
> Neo vào giá trị nên không lệch khi có tin mới.
