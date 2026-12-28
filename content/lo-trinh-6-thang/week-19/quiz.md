---
title: Test tuần 19: System design case 1: dịch vụ ảnh
---

## Ảnh nên lưu ở đâu?
- [x] Object storage, DB giữ metadata
- [ ] Cột text trong DB
- [ ] RAM của API
- [ ] Git
> Rẻ và mở rộng tốt.

## Tạo thumbnail nên chạy thế nào?
- [x] Bất đồng bộ bằng worker
- [ ] Trong request upload, đồng bộ
- [ ] Ở trình duyệt người xem mỗi lần
- [ ] Trong migration
> Upload trả nhanh.

## CDN giúp gì?
- [x] Phục vụ file từ điểm gần người dùng
- [ ] Lưu giao dịch
- [ ] Chạy truy vấn
- [ ] Xác thực mật khẩu
> Giảm độ trễ và tải origin.

## Trạng thái ảnh đang xử lý nên lưu thế nào?
- [x] Cột status: pending, ready, failed
- [ ] Không lưu
- [ ] Trong tên file tạm trên API
- [ ] Trong log
> Client biết khi nào hiển thị.

## Kiểm tra file upload nên dựa vào?
- [x] Nội dung thật, kích thước, loại cho phép
- [ ] Chỉ phần mở rộng tên
- [ ] Tên người gửi
- [ ] Không cần
> Phần mở rộng dễ giả.

## Key object nên đặt thế nào?
- [x] Server sinh, không trùng
- [ ] Dùng tên file người dùng gửi
- [ ] Luôn là "image.jpg"
- [ ] Là mật khẩu
> Tránh ghi đè và đoán đường dẫn.

## Worker lỗi giữa chừng thì?
- [x] Message được giao lại và xử lý idempotent
- [ ] Mất việc luôn
- [ ] Xóa ảnh gốc
- [ ] Trả 200
> Kèm DLQ cho lỗi lặp.

## Cho xem ảnh riêng tư bằng cách nào?
- [x] URL ký có thời hạn sau khi kiểm tra quyền
- [ ] Bucket công khai
- [ ] Gửi access key cho client
- [ ] Đổi tên khó đoán
> Tên khó đoán không phải phân quyền.

## Bước mở đầu của bài thiết kế dịch vụ ảnh là gì?
- [x] Làm rõ yêu cầu và phạm vi
- [ ] Chọn ngay thư viện resize ảnh sẽ dùng
- [ ] Vẽ bảng database thật đầy đủ cột
- [ ] Cấu hình CDN cho mọi loại nội dung
> Phạm vi rõ thì thiết kế mới đúng.

## Vì sao nên ghi "ngoài phạm vi" như video hay chỉnh sửa ảnh?
- [x] Giữ đợt đầu gọn và thống nhất kỳ vọng
- [ ] Để hệ thống cấm vĩnh viễn các tính năng đó
- [ ] Để không phải ước lượng số ảnh mỗi ngày
- [ ] Để bỏ qua luôn phần bảo mật của upload
> Tránh ôm đồm.

## Upload session nên có trạng thái ban đầu là gì?
- [x] pending
- [ ] ready ngay khi cấp URL
- [ ] deleted chờ client xác nhận
- [ ] processing trước khi có file
> Tạo bản ghi pending khi xin URL.

## Index nào phục vụ truy vấn "ảnh của một mèo, mới nhất trước"?
- [x] (cat_id, created_at)
- [ ] (created_at, size)
- [ ] (content_type, cat_id)
- [ ] (uploader_email)
> Lọc theo cat_id rồi đã sẵn thứ tự thời gian.

## Vì sao lưu ảnh ở S3 thay vì trong database?
- [x] Bền, rẻ, mở rộng tốt cho file lớn
- [ ] Database không lưu được dữ liệu nhị phân
- [ ] S3 hỗ trợ JOIN nhanh hơn PostgreSQL
- [ ] S3 đảm bảo transaction giữa các bảng
> DB chỉ giữ metadata.

## CDN giúp gì cho dịch vụ ảnh?
- [x] Phục vụ gần người dùng, giảm tải origin
- [ ] Tự kiểm tra quyền sở hữu mọi ảnh trong DB
- [ ] Thay thế hoàn toàn nơi lưu trữ ảnh gốc
- [ ] Resize ảnh theo đúng nghiệp vụ của app
> Ảnh đọc nhiều rất hợp cache ở biên.

## Ảnh riêng tư qua CDN nên bảo vệ bằng gì?
- [x] Signed URL hoặc signed cookie có hạn
- [ ] Bucket công khai với tên file khó đoán
- [ ] Ẩn đường dẫn ảnh bằng CSS ở frontend
- [ ] Chặn chuột phải trên trình duyệt
> Link hết hạn thì không chia sẻ mãi được.

## Vì sao không đặt email người dùng trong object key?
- [x] Key dễ lộ qua URL và log
- [ ] S3 không cho phép ký tự @ trong mọi trường hợp
- [ ] Key dài làm ảnh không resize được
- [ ] CDN tự đổi key thành chuỗi rỗng
> Không đưa thông tin nhạy cảm vào key.

## Worker thumbnail nhận việc theo luồng nào là hợp lý?
- [x] S3 event tới SQS rồi worker
- [ ] API resize đồng bộ trong lúc client đang PUT
- [ ] Trình duyệt người xem tự tạo mỗi lần mở
- [ ] Cron quét toàn bucket mỗi giây một lần
> Queue cho retry và chịu đỉnh tải.

## Làm sao để xử lý trùng sự kiện upload vô hại?
- [x] Ghi đè cùng key, cập nhật trạng thái có điều kiện
- [ ] Sinh key thumbnail ngẫu nhiên ở mỗi lần chạy
- [ ] Tăng số ảnh của mèo mỗi lần nhận sự kiện
- [ ] Xóa ảnh gốc ngay khi thấy sự kiện thứ hai
> Đó là idempotent.

## Ảnh hỏng làm worker lỗi lặp lại (poison message) thì xử lý sao?
- [x] Đưa vào DLQ sau số lần thử giới hạn
- [ ] Retry vô hạn cho tới khi ảnh tự lành
- [ ] Dừng toàn bộ worker cho tới khi có người sửa
- [ ] Đánh dấu ready để người dùng khỏi phải chờ
> Và đặt trạng thái failed.

## Vì sao giới hạn kích thước ảnh và thời gian xử lý trong worker?
- [x] Để ảnh độc không làm cạn RAM hay treo worker
- [ ] Để S3 tính tiền theo số ảnh thay vì byte
- [ ] Để database không cần lưu metadata nữa
- [ ] Để trình duyệt tải ảnh gốc nhanh hơn
> Ảnh nén nhỏ có thể giải ra cực lớn.

## Băng thông tải ảnh ước lượng thế nào?
- [x] QPS đọc nhân kích thước ảnh trả về
- [ ] Số ảnh upload chia cho số người dùng
- [ ] Số mèo nhân số index trong database
- [ ] Dung lượng ảnh gốc chia cho số ngày
> Thường là thumbnail nên nhỏ hơn nhiều.

## Re-encode ảnh sau khi decode có tác dụng gì?
- [x] Loại phần dữ liệu lạ giấu trong file
- [ ] Làm ảnh luôn nét hơn bản gốc
- [ ] Thay cho việc kiểm tra quyền upload
- [ ] Giữ nguyên mọi metadata vị trí
> Chỉ giữ lại điểm ảnh thật.

## Upload file lớn bị gián đoạn, kỹ thuật S3 nào giúp?
- [x] Multipart upload
- [ ] Bucket versioning
- [ ] Lifecycle chuyển lớp
- [ ] Server-side encryption
> Chỉ cần gửi lại phần bị lỗi.

## Khi người dùng xóa ảnh, cần dọn những đâu?
- [x] DB, S3 (mọi cỡ) và cache CDN
- [ ] Chỉ dòng metadata trong database
- [ ] Chỉ file gốc nằm trong bucket
- [ ] Chỉ cache của trình duyệt người xóa
> Sót một nơi là ảnh vẫn truy cập được.

## Bản ghi pending mà client không bao giờ xác nhận thì sao?
- [x] Cần job dọn sau một thời hạn
- [ ] Tự chuyển thành ready sau một giờ
- [ ] Giữ mãi để đếm số lần thất bại
- [ ] Làm khóa toàn bộ việc upload của mèo
> Kèm lifecycle cho object dở.

## Trình bày thiết kế nên bắt đầu từ đâu?
- [x] Bài toán, yêu cầu và giả định
- [ ] Tên từng class trong mã nguồn
- [ ] Cấu hình chi tiết của load balancer
- [ ] Danh sách mọi thư viện đã cài đặt
> Người nghe cần hiểu vấn đề trước giải pháp.

## Khi trình bày, vì sao nên tự nêu điểm yếu của thiết kế?
- [x] Cho thấy hiểu trade-off và rủi ro
- [ ] Để người nghe không được hỏi thêm
- [ ] Vì thiết kế tốt luôn phải có lỗi nặng
- [ ] Để khỏi phải nêu lý do lựa chọn
> Chủ động thì đáng tin hơn.

## Khi nào nên thêm Redis cache cho metadata ảnh?
- [x] Khi số đo cho thấy đọc DB là nút cổ chai
- [ ] Ngay từ đầu vì hệ thống nào cũng cần
- [ ] Khi bảng ảnh vừa có dòng đầu tiên
- [ ] Khi muốn bỏ hẳn database quan hệ
> Chỉ cache khi cần.
