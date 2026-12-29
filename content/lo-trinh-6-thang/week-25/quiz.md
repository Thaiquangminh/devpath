---
title: Test tuần 25: Capstone: reliability, test và documentation
---

## Failure testing là?
- [x] Cố tình gây lỗi có kiểm soát để xem hệ phản ứng
- [ ] Dựng một môi trường giống hệt production
- [ ] Chạy mọi kịch bản lỗi cùng một lúc
- [ ] Báo cho cả đội ngừng làm việc khác
> Bắt đầu ở môi trường thử.

## Test race condition tốt nên?
- [x] Chạy nhiều request đồng thời, lặp lại
- [ ] Tạo bản sao lưu cho database test
- [ ] Viết unit test chạy không cần mạng
- [ ] Ghi lại mọi request để phát lại sau
> Lỗi đồng thời xuất hiện ngẫu nhiên.

## Performance baseline cần ghi kèm?
- [x] Điều kiện đo: dữ liệu, tải, cấu hình
- [ ] Sửa trực tiếp database khi cần gấp
- [ ] Chỉ ghi lại lệnh, không giải thích
- [ ] Chép nguyên log sự cố lần trước vào
> Không cùng điều kiện thì không so được.

## Runbook tốt là?
- [x] Các bước cụ thể người khác làm theo được
- [ ] Các bước chung chung để người trực tự đoán
- [ ] Tài liệu kiến trúc đầy đủ của hệ thống
- [ ] Ghi chú riêng mà chỉ tác giả hiểu
> Dùng lúc đang áp lực.

## Security review nên kiểm tra đầu tiên?
- [x] Phân quyền theo đối tượng và secret
- [ ] Màu sắc và bố cục của giao diện web
- [ ] Tốc độ build và kích thước của image
- [ ] Cách đặt tên biến trong toàn bộ code
> Đây là lỗi phổ biến và nặng.

## Trình bày kiến trúc nên nhấn vào?
- [x] Vấn đề, lựa chọn, đánh đổi
- [ ] Danh sách mọi thư viện và phiên bản
- [ ] Đọc lần lượt từng file mã nguồn
- [ ] Số tính năng và số dòng đã viết
> Đánh đổi cho thấy hiểu sâu.

## README cần cho phép điều gì?
- [x] Người mới chạy được dự án
- [ ] Người đọc thuộc lòng kiến trúc hệ thống
- [ ] Tác giả đỡ phải viết chú thích trong code
- [ ] Khách hàng tự sửa được lỗi trên production
> Thử trên máy sạch.

## Test chập chờn (flaky) nên xử lý?
- [x] Tìm nguyên nhân và sửa sớm
- [ ] Cho chạy lại tới khi xanh là xong
- [ ] Xóa test đó để CI khỏi bị đỏ
- [ ] Đánh dấu bỏ qua vĩnh viễn, không ghi gì
> Nếu không, mọi người mất tin vào test.

## Trước khi chạy một kịch bản failure test cần làm gì?
- [x] Nêu trước hành vi mong đợi
- [ ] Đợi xem lỗi gì xảy ra rồi mới ghi
- [ ] Tắt hết log để đỡ nhiễu khi chạy
- [ ] Sửa code cho kịch bản đó chắc chắn đạt
> Có kỳ vọng thì mới biết đạt hay không.

## Toxiproxy dùng để làm gì?
- [x] Giả lập độ trễ và đứt mạng
- [ ] Quét lỗ hổng trong các gói thư viện
- [ ] Sinh dữ liệu giả cho database test
- [ ] Đo độ phủ của bộ test tích hợp
> Đặt giữa app và dependency.

## Cách đơn giản để thử DB không khả dụng ở máy local?
- [x] docker stop container DB
- [ ] Rút dây mạng của máy đang chạy
- [ ] Đổi mật khẩu database trong cấu hình
- [ ] Xóa bảng chính rồi chạy lại migration
> Rồi quan sát API phản ứng.

## Sau khi gửi N request đồng thời nên kiểm tra gì?
- [x] Bất biến dữ liệu vẫn đúng
- [ ] Chỉ cần API không bị tắt tiến trình
- [ ] Số dòng code xử lý lỗi đã đủ
- [ ] Tốc độ của lần chạy nhanh nhất
> Không trùng, không âm, tổng đúng.

## Vì sao concurrency test nên lặp nhiều lần?
- [x] Race condition mang tính xác suất
- [ ] Vì lần chạy đầu luôn bị lỗi giả
- [ ] Để tăng số test trong báo cáo
- [ ] Vì máy CI chạy chậm hơn máy dev
> Một lần xanh chưa chứng minh gì.

## Công cụ nào đơn giản để bắn request song song từ test C#?
- [x] Task.WhenAll
- [ ] Thread.Sleep lần lượt
- [ ] Parallel.For với `async`
- [ ] Vòng `foreach` có `await`
> Tạo N task rồi chờ tất cả.

## Báo cáo baseline cần ghi gì để lặp lại được?
- [x] Môi trường, dữ liệu, kịch bản, tải
- [ ] Chỉ cần biểu đồ đẹp của lần chạy
- [ ] Tên công cụ đo và người chạy
- [ ] Kết luận rằng hệ đã đủ nhanh
> Thiếu điều kiện thì không so được.

## Vì sao chạy benchmark nhiều lần?
- [x] Biết độ dao động của số đo
- [ ] Để lấy lần nhanh nhất mà báo cáo
- [ ] Vì một lần chạy không ghi được log
- [ ] Để cache đầy hơn ở lần cuối
> Chênh nhỏ hơn dao động thì chưa kết luận.

## Kiểm tra IDOR bằng cách nào?
- [x] Dùng tài khoản A gọi id của B
- [ ] Đọc lại code của từng controller
- [ ] Đăng nhập bằng admin rồi gọi mọi id
- [ ] Quét cổng mở trên máy chủ
> Phải nhận 403 hoặc 404.

## CORS production nên cấu hình origin thế nào?
- [x] Liệt kê origin cụ thể
- [ ] `*` để mọi client đều dùng được
- [ ] Phản chiếu lại đúng `Origin` gửi lên
- [ ] Tắt CORS rồi mở khi có người báo
> Chỉ cho nơi mình tin.

## Runbook viết cho ai?
- [x] Người trực đang xử lý sự cố
- [ ] Kiến trúc sư đã thiết kế hệ thống
- [ ] Khách hàng muốn hiểu sản phẩm
- [ ] Người viết code đọc lại về sau
> Cần ngắn, rõ, chép-dán được.

## Mỗi mục runbook nên theo mạch nào?
- [x] Triệu chứng, kiểm tra, hành động, xác nhận
- [ ] Lịch sử, nguyên nhân, người lỗi, phạt
- [ ] Kiến trúc, sơ đồ, danh sách thư viện
- [ ] Hành động ngay, kiểm tra để sau
> Đi từ thứ nhìn thấy tới cách sửa.

## Làm sao biết runbook dùng được?
- [x] Nhờ người khác làm theo thử
- [ ] Đọc lại thấy câu chữ rõ ràng
- [ ] Người viết làm theo được trơn tru
- [ ] Runbook dài và nêu đủ mọi lệnh
> Chỗ họ vấp là chỗ cần sửa.

## Production Readiness Review trả lời câu hỏi gì?
- [x] Đã đủ sẵn sàng chạy thật chưa
- [ ] Code đã đủ sạch để khoe chưa
- [ ] Còn tính năng nào nên làm thêm
- [ ] Đội có cần thêm người không
> Kết luận: chạy, có điều kiện, hoặc chưa.

## Rủi ro được xếp hạng theo gì?
- [x] Tác động nhân khả năng xảy ra
- [ ] Theo mức độ dễ sửa nhất
- [ ] Theo người phát hiện ra trước
- [ ] Theo thứ tự thời gian tìm thấy
> Xử lý cái lớn trước.

## Mỗi rủi ro đã chọn cần đi kèm gì?
- [x] Cách giảm thiểu và người phụ trách
- [ ] Lời xin lỗi gửi cho người dùng
- [ ] Ảnh chụp đoạn code liên quan
- [ ] Tên người đã gây ra rủi ro
> Không có chủ thì không ai làm.

## Bài trình bày kiến trúc nên mở đầu bằng gì?
- [x] Vấn đề cần giải quyết
- [ ] Sơ đồ toàn bộ kiến trúc
- [ ] Danh sách công nghệ đã dùng
- [ ] Phần giới thiệu về bản thân
> Vấn đề rồi mới tới giải pháp.

## Câu hỏi khó ngoài hiểu biết thì nên làm gì?
- [x] Nói thật và nêu cách tìm hiểu
- [ ] Đoán một câu trả lời thật tự tin
- [ ] Đổi sang chủ đề khác cho nhanh
- [ ] Bảo câu đó không liên quan
> Trung thực đáng tin hơn.

## Lỗi upload bị ngắt giữa chừng nên để lại trạng thái gì?
- [x] Pending, được dọn hoặc làm lại
- [ ] Ready, coi như đã tải lên xong
- [ ] Xóa sạch mọi dấu vết tức thì
- [ ] Processing mãi tới khi có người sửa
> Không coi là xong khi chưa xác nhận.

## Test queue lỗi hoặc chậm kiểm chứng điều gì?
- [x] Retry, DLQ và không mất việc
- [ ] Queue không bao giờ bị lỗi
- [ ] Thứ tự xử lý luôn được giữ
- [ ] Worker chạy nhanh khi tải cao
> Đúng như thiết kế chịu lỗi.

## Tắt worker một giờ rồi bật lại. Hệ tốt biểu hiện?
- [x] Việc tồn được xử lý hết, không mất
- [ ] API ngừng nhận upload khi worker tắt
- [ ] Việc cũ bị bỏ, chỉ làm việc mới
- [ ] Người dùng phải tải lại mọi ảnh
> Queue bền giữ việc.

## Test đồng thời xanh cả trước lẫn sau khi sửa. Nghĩa là?
- [x] Test chưa tái hiện được lỗi
- [ ] Lỗi đã được sửa hoàn toàn
- [ ] Hệ thống không có race condition
- [ ] Test chạy đúng như thiết kế
> Phải thấy đỏ trước.

## Vì sao ghi phiên bản, cấu hình máy, dữ liệu vào baseline?
- [x] Để lần sau so trong cùng điều kiện
- [ ] Để báo cáo trông chuyên nghiệp hơn
- [ ] Để khỏi phải đo lại lần nào nữa
- [ ] Vì công cụ đo bắt buộc phải ghi
> So sánh cần cố định bối cảnh.

## Quên kiểm quyền ở một endpoint mới trong 30 endpoint. Lưới nào bắt?
- [x] Test tự động quét mọi route khi vắng token
- [ ] Trình biên dịch khi build
- [ ] Health check định kỳ của load balancer
- [ ] Test đơn vị của từng handler
> Kiểm theo danh sách route, không theo trí nhớ.

## Cảnh báo không có runbook, người mới trực. Kết quả dễ thấy?
- [x] Mất thời gian đoán hoặc phải gọi người khác
- [ ] Cảnh báo tự tắt sau vài phút
- [ ] Hệ tự sửa lỗi trong lúc chờ
- [ ] Người mới xử lý nhanh như người đã viết hệ thống
> Runbook chuyển kinh nghiệm cho người trực.

## Được hỏi điểm yếu nhất của kiến trúc. Câu trả lời tốt?
- [x] Nêu điểm thật, tác động và hướng xử lý
- [ ] Nói hệ thống không có điểm yếu nào
- [ ] Nêu điểm yếu rất nhỏ cho an toàn
- [ ] Bảo đó là việc của đội vận hành
> Hiểu giới hạn là dấu hiệu làm thật.

## Một phụ thuộc duy nhất không có dự phòng nhưng hiếm hỏng. Ghi thế nào?
- [x] Ghi là rủi ro, kèm cách ứng phó khi hỏng
- [ ] Không ghi vì xác suất quá thấp
- [ ] Ghi là đã xử lý xong rồi
- [ ] Chỉ nhắc miệng cho người trực ca đầu tiên
> Hiếm không có nghĩa là không.

## Trước phát hành còn nhiều việc, thời gian một ngày. Chọn theo?
- [x] Rủi ro cao nhất trên công sức
- [ ] Theo việc nào làm vui nhất
- [ ] Theo thứ tự trong backlog
- [ ] Theo việc nhanh nhất trước
> Giảm được nhiều rủi ro nhất.
