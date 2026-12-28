---
title: Test tuần 25: Capstone: reliability, test và documentation
---

## Failure testing là?
- [x] Cố tình gây lỗi có kiểm soát để xem hệ phản ứng
- [ ] Chờ sự cố thật
- [ ] Chỉ test đường đẹp
- [ ] Xóa production
> Bắt đầu ở môi trường thử.

## Test race condition tốt nên?
- [x] Chạy nhiều request đồng thời, lặp lại
- [ ] Một request
- [ ] Đọc code là đủ
- [ ] Tắt transaction
> Lỗi đồng thời xuất hiện ngẫu nhiên.

## Performance baseline cần ghi kèm?
- [x] Điều kiện đo: dữ liệu, tải, cấu hình
- [ ] Chỉ một con số
- [ ] Tên người đo
- [ ] Không gì
> Không cùng điều kiện thì không so được.

## Runbook tốt là?
- [x] Các bước cụ thể người khác làm theo được
- [ ] Tài liệu lý thuyết dài
- [ ] Trí nhớ của một người
- [ ] Danh sách ý tưởng
> Dùng lúc đang áp lực.

## Security review nên kiểm tra đầu tiên?
- [x] Phân quyền theo đối tượng và secret
- [ ] Màu UI
- [ ] Tên biến
- [ ] Số commit
> Đây là lỗi phổ biến và nặng.

## Trình bày kiến trúc nên nhấn vào?
- [x] Vấn đề, lựa chọn, đánh đổi
- [ ] Danh sách thư viện
- [ ] Từng file
- [ ] Lịch sử git
> Đánh đổi cho thấy hiểu sâu.

## README cần cho phép điều gì?
- [x] Người mới chạy được dự án
- [ ] Ẩn cách chạy
- [ ] Lưu mật khẩu
- [ ] Thay test
> Thử trên máy sạch.

## Test chập chờn (flaky) nên xử lý?
- [x] Tìm nguyên nhân và sửa sớm
- [ ] Chạy lại đến khi xanh
- [ ] Xóa toàn bộ test
- [ ] Bỏ CI
> Nếu không, mọi người mất tin vào test.

## Trước khi chạy một kịch bản failure test cần làm gì?
- [x] Nêu trước hành vi mong đợi
- [ ] Tắt toàn bộ log và metric
- [ ] Chạy thẳng trên production
- [ ] Xóa các bản backup đang có
> Có kỳ vọng thì mới biết đạt hay không.

## Toxiproxy dùng để làm gì?
- [x] Giả lập độ trễ và đứt mạng
- [ ] Quét lỗ hổng của package
- [ ] Mã hóa kết nối database
- [ ] Sinh sơ đồ kiến trúc
> Đặt giữa app và dependency.

## Cách đơn giản để thử DB không khả dụng ở máy local?
- [x] docker stop container DB
- [ ] Xóa file README
- [ ] Đổi tên nhánh Git
- [ ] Tắt trình soạn thảo
> Rồi quan sát API phản ứng.

## Sau khi gửi N request đồng thời nên kiểm tra gì?
- [x] Bất biến dữ liệu vẫn đúng
- [ ] Số dòng của file test
- [ ] Phiên bản của hệ điều hành
- [ ] Thứ tự import trong mã
> Không trùng, không âm, tổng đúng.

## Vì sao concurrency test nên lặp nhiều lần?
- [x] Race condition mang tính xác suất
- [ ] Lần đầu kết quả luôn bị bỏ
- [ ] Database chỉ khóa ở lần thứ hai
- [ ] Để test chạy nhanh dần lên
> Một lần xanh chưa chứng minh gì.

## Công cụ nào đơn giản để bắn request song song từ test C#?
- [x] Task.WhenAll
- [ ] Thread.Sleep
- [ ] StringBuilder
- [ ] Enum.Parse
> Tạo N task rồi chờ tất cả.

## Báo cáo baseline cần ghi gì để lặp lại được?
- [x] Môi trường, dữ liệu, kịch bản, tải
- [ ] Chỉ một con số p50 đẹp nhất
- [ ] Cảm nhận khi bấm thử bằng tay
- [ ] Tên công cụ và không gì khác
> Thiếu điều kiện thì không so được.

## Vì sao chạy benchmark nhiều lần?
- [x] Biết độ dao động của số đo
- [ ] Để lấy đúng lần nhanh nhất
- [ ] Để cache luôn bị xóa
- [ ] Để tăng kích thước dữ liệu
> Chênh nhỏ hơn dao động thì chưa kết luận.

## Kiểm tra IDOR bằng cách nào?
- [x] Dùng tài khoản A gọi id của B
- [ ] Đăng nhập sai mật khẩu nhiều lần
- [ ] Gửi body JSON thiếu dấu ngoặc
- [ ] Đo latency của trang danh sách
> Phải nhận 403 hoặc 404.

## CORS production nên cấu hình origin thế nào?
- [x] Liệt kê origin cụ thể
- [ ] Dùng * kèm credentials
- [ ] Phản chiếu mọi origin gửi tới
- [ ] Tắt trình duyệt kiểm tra
> Chỉ cho nơi mình tin.

## Runbook viết cho ai?
- [x] Người trực đang xử lý sự cố
- [ ] Khách hàng đọc trước khi mua
- [ ] Trình biên dịch khi build
- [ ] Người phỏng vấn tuyển dụng
> Cần ngắn, rõ, chép-dán được.

## Mỗi mục runbook nên theo mạch nào?
- [x] Triệu chứng, kiểm tra, hành động, xác nhận
- [ ] Lịch sử, lý thuyết, ý kiến, tranh luận
- [ ] Tên, ngày, chữ ký, phê duyệt
- [ ] Mã nguồn, biên dịch, đóng gói, phát hành
> Đi từ thứ nhìn thấy tới cách sửa.

## Làm sao biết runbook dùng được?
- [x] Nhờ người khác làm theo thử
- [ ] Đếm số trang đã viết
- [ ] Đọc lại một mình thật nhanh
- [ ] Chờ sự cố thật rồi tính
> Chỗ họ vấp là chỗ cần sửa.

## Production Readiness Review trả lời câu hỏi gì?
- [x] Đã đủ sẵn sàng chạy thật chưa
- [ ] Ai viết nhiều mã nhất
- [ ] Framework nào đang thịnh hành
- [ ] Logo sản phẩm đã đẹp chưa
> Kết luận: chạy, có điều kiện, hoặc chưa.

## Rủi ro được xếp hạng theo gì?
- [x] Tác động nhân khả năng xảy ra
- [ ] Thứ tự chữ cái của tên
- [ ] Số dòng mã liên quan
- [ ] Ngày phát hiện sớm nhất
> Xử lý cái lớn trước.

## Mỗi rủi ro đã chọn cần đi kèm gì?
- [x] Cách giảm thiểu và người phụ trách
- [ ] Một lời cam kết rằng rủi ro đó sẽ không xảy ra
- [ ] Ảnh chụp màn hình console
- [ ] Danh sách thư viện đã cài
> Không có chủ thì không ai làm.

## Bài trình bày kiến trúc nên mở đầu bằng gì?
- [x] Vấn đề cần giải quyết
- [ ] Chi tiết cấu hình Nginx
- [ ] Toàn bộ schema database
- [ ] Danh sách package NuGet
> Vấn đề rồi mới tới giải pháp.

## Câu hỏi khó ngoài hiểu biết thì nên làm gì?
- [x] Nói thật và nêu cách tìm hiểu
- [ ] Bịa số liệu cho tự tin
- [ ] Đổi sang chủ đề khác
- [ ] Cho rằng câu hỏi vô nghĩa
> Trung thực đáng tin hơn.

## Lỗi upload bị ngắt giữa chừng nên để lại trạng thái gì?
- [x] Pending, được dọn hoặc làm lại
- [ ] Ready dù thiếu file
- [ ] Bản ghi trỏ tới ảnh người khác
- [ ] Khóa vĩnh viễn tài khoản
> Không coi là xong khi chưa xác nhận.

## Test queue lỗi hoặc chậm kiểm chứng điều gì?
- [x] Retry, DLQ và không mất việc
- [ ] Màu nút bấm trên giao diện
- [ ] Tốc độ biên dịch của dự án
- [ ] Độ dài của file README
> Đúng như thiết kế chịu lỗi.
