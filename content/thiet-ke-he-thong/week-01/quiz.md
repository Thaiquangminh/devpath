---
title: Test tuần 1
---

## Người yêu cầu nói "làm trang báo cáo cho nhanh". Bước đầu đúng nhất?
- [x] Hỏi ai dùng, xem gì và chậm bao nhiêu thì được
- [ ] Dựng kho dữ liệu riêng để báo cáo chạy nhanh
- [ ] Chọn thư viện vẽ biểu đồ phổ biến nhất hiện nay
- [ ] Viết API trả toàn bộ dữ liệu rồi lọc ở trình duyệt
> Chưa biết yêu cầu thì mọi giải pháp đều là đoán.

## Báo cáo trung bình 200 ms nhưng khách lớn kêu chậm. Nên xem gì?
- [x] Phân vị cao, tách theo khách hàng
- [ ] Trung bình theo ngày của cả hệ thống
- [ ] Số request thành công trong tháng
- [ ] CPU trung bình của máy ứng dụng
> Khách lớn là nhóm nhỏ nên bị trung bình che mất.

## 2 triệu request/ngày, đỉnh gấp 5, mỗi request 0,2 giây. Số request đang xử lý lúc đỉnh cỡ?
- [x] Khoảng 23
- [ ] Khoảng 5
- [ ] Khoảng 500
- [ ] Khoảng 2.000
> 2.000.000 ÷ 86.400 ≈ 23/giây, đỉnh ≈ 116/giây; × 0,2 giây ≈ 23.

## Ước lượng cho thấy 3 ghi/giây và 20 GB sau 5 năm. Đề xuất chia 8 mảnh database nên được đáp thế nào?
- [x] Chưa cần, ghi ngưỡng để xem lại sau
- [ ] Đồng ý, chia sớm thì rẻ hơn chia muộn
- [ ] Đồng ý nhưng chỉ chia làm hai mảnh
- [ ] Từ chối vĩnh viễn việc chia mảnh
> Tải này rất nhỏ. Chia mảnh thêm phức tạp thật cho lợi ích chưa có.

## Mạng 1 Gbit/s tải được tối đa khoảng bao nhiêu ảnh 250 KB mỗi giây?
- [x] Khoảng 500
- [ ] Khoảng 4.000
- [ ] Khoảng 50
- [ ] Khoảng 40.000
> 1 Gbit/s ≈ 125 MB/s; 125 MB ÷ 250 KB = 500. 4.000 là do quên đổi bit sang byte.

## Rút gọn link: vì sao để database quyết định trùng mã?
- [x] Ràng buộc duy nhất kiểm và ghi trong một bước
- [ ] Database sinh được mã ngắn hơn so với máy ứng dụng
- [ ] Ứng dụng không đọc được bảng link đã có
- [ ] Nhờ vậy không cần chỉ mục trên cột mã
> Nguyên tử ở nơi dữ liệu nằm, đúng cả khi có nhiều máy ứng dụng.

## Khách muốn link riêng không đoán được. Chọn cách sinh mã nào?
- [x] Ngẫu nhiên bằng bộ sinh an toàn
- [ ] `id` tăng dần đổi sang base62
- [ ] Băm URL rồi lấy 7 ký tự đầu
- [ ] Thời gian tạo tính bằng mili giây
> Ba cách kia đều suy đoán hoặc suy ra được.

## Vì sao đường chuyển hướng không nên ghi số lượt bấm đồng bộ?
- [x] Biến mỗi lượt đọc thành lượt ghi và tranh khóa
- [ ] Lượt ghi làm mã 302 đổi thành mã 301
- [ ] Database không cho ghi vào một dòng đang được đọc
- [ ] Số đếm sẽ luôn cao hơn số lượt thật
> Đường đọc nhanh bị gắn vào việc ghi tuần tự trên một dòng.

## Cache-aside, một khóa rất nóng vừa hết hạn. Điều gì xảy ra?
- [x] Nhiều request cùng trượt và đọc database
- [ ] Cache tự gia hạn cho những khóa đang được đọc nhiều
- [ ] Request đầu khóa các request còn lại
- [ ] Database trả dữ liệu từ cache của nó
> Gộp lời gọi đang bay hoặc cache trong tiến trình giảm được.

## Trang rút gọn trả 410 thay vì 404 cho link đã gỡ. Ý nghĩa?
- [x] Tài nguyên từng có và đã bị bỏ
- [ ] Máy chủ đang quá tải tạm thời
- [ ] Người gọi thiếu quyền truy cập
- [ ] Mã link sai định dạng cho phép
> 410 nói rõ là đã gỡ; 404 là không tìm thấy.

## Tải tệp thẳng lên kho đối tượng giảm được gì cho máy ứng dụng?
- [x] Băng thông và kết nối bị giữ lâu
- [ ] Nhu cầu xác thực người dùng
- [ ] Việc lưu metadata trong database
- [ ] Nhu cầu kiểm nội dung tệp
> API vẫn phải xác thực, ghi trạng thái và kiểm tệp.

## Dòng `photos` ở `pending` từ hôm qua. Thiếu thành phần nào?
- [x] Tác vụ đối soát các lượt tải dở
- [ ] Chỉ mục trên cột tên tệp gốc
- [ ] Bản sao đọc cho bảng ảnh
- [ ] Cache cho danh sách ảnh
> Luôn có lượt tải bị bỏ dở; phải có đường đưa chúng về trạng thái cuối.

## Việc chạy hai lần tạo hai thông báo "ảnh sẵn sàng". Sửa?
- [x] Khóa chống trùng theo ảnh cho thông báo
- [ ] Giảm số worker xuống còn một
- [ ] Tăng hạn khóa lên nhiều giờ
- [ ] Gửi thông báo trước khi xử lý ảnh
> Một worker vẫn chạy lại việc sau khi sập.

## Xử lý nền bằng hàng đợi trong bộ nhớ của API. Rủi ro lớn nhất?
- [x] Triển khai hoặc sập là mất việc đang chờ
- [ ] Bộ nhớ không chứa được định danh ảnh
- [ ] API không trả lời được trong lúc xếp việc
- [ ] Việc luôn chạy sai thứ tự đăng ảnh
> Hàng trong bộ nhớ không bền.

## Thông báo đẩy gửi cho 500.000 người cùng lúc làm API sập. Cách rẻ nhất?
- [x] Gửi rải ra trong một khoảng thời gian
- [ ] Nâng gấp mười số máy database
- [ ] Bỏ xác thực cho các API được gọi
- [ ] Tăng timeout ở ứng dụng di động
> Đỉnh do chính mình tạo thì sửa ở nguồn.

## Bản thiết kế ghi "giả định 10 lượt xem mỗi người mỗi ngày". Giá trị của câu này?
- [x] Cho biết cần đo gì để biết thiết kế còn đúng
- [ ] Bảo đảm người dùng không xem quá 10 lần
- [ ] Làm con số ước lượng trở nên chính xác
- [ ] Thay cho việc giám sát sau khi phát hành
> Giả định viết ra thì đối chiếu được.
