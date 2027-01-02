---
title: Test tuần 4
---

## Ứng dụng nhiều khách nối database bằng chủ bảng, đã bật RLS. Đánh giá?
- [x] Chính sách không áp, dữ liệu chưa được chặn
- [ ] An toàn, vì mọi bảng đều đã được bật RLS đầy đủ
- [ ] An toàn nếu ứng dụng chỉ đọc dữ liệu
- [ ] RLS sẽ báo lỗi ở mọi câu truy vấn
> Chủ bảng bỏ qua chính sách; cần vai riêng.

## Việc định kỳ tính báo cáo cho mọi khách. Cách an toàn?
- [x] Lặp từng khách và đặt ngữ cảnh mỗi lượt
- [ ] Dùng superuser để khỏi vướng chính sách
- [ ] Tắt RLS trong lúc việc chạy
- [ ] Gộp mọi khách vào một truy vấn không lọc
> Giữ lớp chặn hoạt động cả ở đường nền.

## Giá trị trạng thái mới được thêm, lược đồ không đổi. Thứ tự phát hành?
- [x] Bản đọc được giá trị mới trước, bản ghi sau
- [ ] Bản ghi giá trị mới phát hành trước, bản đọc theo sau
- [ ] Hai bản cùng lúc tuyệt đối không lệch
- [ ] Không cần thứ tự vì lược đồ giữ nguyên
> Bản cũ gặp giá trị lạ có thể lỗi.

## Lấp dữ liệu làm độ trễ bản sao tăng vọt. Làm gì?
- [x] Giảm cỡ lô và nghỉ giữa các lô
- [ ] Gộp thành một transaction duy nhất
- [ ] Tắt bản sao rồi lấp cho nhanh
- [ ] Xóa cột mới và bỏ thay đổi
> Lấp theo lô cho phép điều tiết tốc độ.

## DDL chạy với `lock_timeout` bị hủy. Điều này nghĩa là?
- [x] Lớp bảo vệ hoạt động, thử lại sau
- [ ] Bảng đã hỏng và cần khôi phục
- [ ] Lệnh đã áp một nửa vào bảng
- [ ] Database cấm đổi lược đồ bảng đó
> Thà thất bại còn hơn chặn mọi truy vấn phía sau.

## p99 xấu, p50 bình thường, chỉ ở một khách lớn. Hướng xem?
- [x] Kế hoạch truy vấn với dữ liệu của khách đó
- [ ] Nâng cỡ toàn bộ máy ứng dụng và cả máy database
- [ ] Khởi động lại database mỗi đêm
- [ ] Giảm log của mọi khách khác
> Phân bố lệch làm kế hoạch và chi phí khác nhau.

## Nhiều phiên chờ `Lock`, phiên cũ nhất `idle in transaction`. Nguyên nhân khả dĩ?
- [x] Một transaction quên đóng đang giữ khóa
- [ ] CPU của database đã chạm 100% trong thời gian dài
- [ ] Thiếu chỉ mục trên bảng lớn
- [ ] Mạng giữa app và database chậm
> Phiên rảnh vẫn giữ khóa tới khi kết thúc.

## Dùng tài nguyên lên 95% để tiết kiệm máy. Rủi ro?
- [x] Một dao động nhỏ làm thời gian chờ bùng lên
- [ ] Máy chủ sẽ hỏng phần cứng nhanh gấp đôi bình thường
- [ ] Không còn đo được độ trễ nữa
- [ ] Database tự chuyển sang chỉ đọc
> Gần đầy thì hàng đợi tăng rất nhanh.

## Khóa `int` còn 109 ngày nữa tràn. Vì sao không `ALTER TYPE` luôn?
- [x] Viết lại bảng lớn dưới khóa độc quyền quá lâu
- [ ] PostgreSQL không có kiểu `bigint` để dùng làm khóa chính
- [ ] Lệnh đó xóa toàn bộ khóa ngoại
- [ ] Không thể đổi kiểu của khóa chính
> Cần cột mới, lấp theo lô rồi chuyển.

## Khi tải vượt xa dự báo, hạ cấp có chủ đích là?
- [x] Tắt tính năng phụ, giữ luồng thiết yếu
- [ ] Cho mọi request xếp hàng tới khi xong
- [ ] Tắt xác thực để giảm tải máy
- [ ] Tắt thanh toán và giữ phần gợi ý
> Bảo vệ thứ người dùng cần nhất.

## Bản thiết kế chọn Kafka cho vài thông điệp mỗi phút. Câu hỏi nên đặt?
- [x] Yêu cầu nào cần tới nó mà bảng việc không đáp ứng
- [ ] Nên chia bao nhiêu partition cho mỗi topic để đủ tải về sau
- [ ] Nên dùng bao nhiêu broker để chắc chắn
- [ ] Nên đặt tên topic theo quy ước nào
> Thành phần mới phải nối được với một yêu cầu.

## Chi phí lớn nhất của hệ đặt lịch nhiều khả năng là tin nhắn. Hệ quả thiết kế?
- [x] Bàn với sản phẩm về cách và tần suất nhắc
- [ ] Tối ưu CPU của API thật kỹ trước khi bàn đến tin nhắn
- [ ] Chia mảnh database để giảm tin nhắn
- [ ] Thêm cache cho nội dung tin nhắn
> Đòn bẩy nằm ở khoản lớn nhất.

## Hai người bất đồng trong review mà không có dữ liệu. Bước tiếp?
- [x] Chọn phép đo phân xử, người làm và hạn
- [ ] Người thâm niên hơn trong nhóm quyết định là xong
- [ ] Làm cả hai phương án song song mãi
- [ ] Hoãn dự án cho tới khi đồng ý
> Bất đồng về sự kiện giải bằng đo.

## Khách yêu cầu xóa dữ liệu; hệ có cache, tìm kiếm, kho tệp. Đúng là?
- [x] Có đường xóa cho từng nơi lưu bản sao
- [ ] Chỉ xóa dòng trong database chính
- [ ] Đổi tên khách trong bảng là đủ
- [ ] Chờ cache hết hạn rồi coi là xong hết
> Dữ liệu dẫn xuất cũng là dữ liệu của họ.

## Đọc bóng cho thấy 0,1% kết quả lệch. Quyết định?
- [x] Tìm nguyên nhân trước khi chuyển đọc
- [ ] Chuyển ngay vì tỉ lệ rất nhỏ
- [ ] Tắt việc ghi log phần lệch
- [ ] Xóa cột cũ để hết lệch
> Lệch nhỏ vẫn là lỗi dữ liệu chưa hiểu.

## Ý nào đúng cho mọi dữ liệu dẫn xuất (feed, số đếm, chỉ mục tìm)?
- [x] Phải dựng lại được từ nguồn sự thật
- [ ] Phải được sao lưu thay cho nguồn
- [ ] Không bao giờ bị lệch khỏi nguồn
- [ ] Nên là nơi ghi đầu tiên
> Rồi sẽ lệch, nên cần đường dựng lại.
