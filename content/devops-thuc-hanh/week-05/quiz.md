---
title: Test tuần 5: Vận hành
---

## RED gồm những gì?
- [x] Tốc độ request, tỉ lệ lỗi, thời gian xử lý
- [ ] Tài nguyên, tỉ lệ lỗi, mức bão hòa
- [ ] Số request, mức CPU, số Pod đang chạy
- [ ] Độ tin cậy, chi phí, thời gian phát hành
> Ba con số cho mỗi dịch vụ.

## Vì sao không dùng user_id làm nhãn trong Prometheus?
- [x] Tạo ra quá nhiều chuỗi số liệu
- [ ] Prometheus không nhận nhãn dạng số
- [ ] Người dùng sẽ xem được dữ liệu của nhau
- [ ] Nhãn làm truy vấn `rate` tính sai
> Mã người dùng để ở log và dấu vết.

## Thứ tự đúng khi tính tổng tốc độ của một counter?
- [x] rate trước, sum sau
- [ ] sum trước, rate sau
- [ ] avg trước, rate sau
- [ ] increase trước, sum, rồi rate
> Làm ngược sẽ có đỉnh giả khi Pod khởi động lại.

## SLO 99,9% trong 30 ngày cho phép hỏng hoàn toàn bao lâu?
- [x] Khoảng 43 phút
- [ ] Khoảng 4 phút
- [ ] Khoảng 7 giờ
- [ ] Khoảng 9 giờ
> 0,1% của 43.200 phút.

## Cảnh báo nào đáng đánh thức người trực?
- [x] Khách đang gặp lỗi và ngân sách bị tiêu nhanh
- [ ] CPU của một máy vượt 90% trong 5 phút
- [ ] Một request bất kỳ trả lỗi 500
- [ ] Ổ đĩa sẽ đầy trong một tuần nữa
> Báo theo triệu chứng khách cảm nhận.

## Vì sao cảnh báo burn rate dùng thêm cửa sổ ngắn?
- [x] Để tự tắt nhanh khi đã sửa xong
- [ ] Để phát hiện sự cố chậm kéo dài nhiều ngày
- [ ] Để giảm số mẫu phải lưu
- [ ] Để thay cho cửa sổ dài khi tải thấp
> Cả hai cửa sổ cùng vượt mới kêu.

## Việc đầu tiên khi có sự cố sau một lần triển khai?
- [x] Quay lại bản trước để giảm thiệt hại
- [ ] Đọc log tìm nguyên nhân rồi mới làm gì
- [ ] Viết bản sửa và đẩy thẳng lên production
- [ ] Khởi động lại database cho sạch kết nối
> Giảm thiểu trước, điều tra sau.

## Chỉ huy sự cố nên làm gì?
- [x] Điều phối và quyết định, không tự gõ lệnh
- [ ] Tự sửa lỗi vì là người giỏi nhất
- [ ] Viết phân tích ngay trong lúc xử lý
- [ ] Trả lời trực tiếp từng khách hàng một
> Có người giữ cái nhìn chung.

## Phân tích sau sự cố không đổ lỗi tập trung vào gì?
- [x] Vì sao hệ thống để lỗi đó xảy ra và lọt qua
- [ ] Ai là người gõ lệnh gây ra sự cố và đã bỏ qua bước nào
- [ ] Cách để người đó không tái phạm
- [ ] Thiệt hại tiền của từng đội
> Đổi hệ thống mới tránh được lần sau.

## Khi nào một bản sao lưu được coi là đáng tin?
- [x] Khi đã khôi phục thử thành công
- [ ] Khi job sao lưu báo thành công
- [ ] Khi file có kích thước như mọi ngày
- [ ] Khi đã chép sang một máy khác
> Sao lưu chưa thử khôi phục thì coi như chưa có.

## Dịch vụ có ba loại số liệu nào nên có trước tiên theo RED?
- [x] Tốc độ, tỉ lệ lỗi, thời gian xử lý
- [ ] Tài nguyên, lỗi, mức bão hòa
- [ ] CPU, bộ nhớ, dung lượng đĩa
- [ ] Log, trace, số liệu

> RED cho dịch vụ, USE cho tài nguyên.

## `up = 0` trong Prometheus nghĩa là gì?
- [x] Không kéo được số liệu từ đích đó
- [ ] Ứng dụng nhận được 0 request
- [ ] Số liệu kéo về đều bằng không
- [ ] Prometheus vừa khởi động lại

> Có thể dịch vụ chết hoặc đường tới nó hỏng.

## SLA 99,9% thì SLO nội bộ nên đặt thế nào?
- [x] Chặt hơn, ví dụ 99,95%
- [ ] Bằng đúng 99,9%
- [ ] Lỏng hơn, ví dụ 99,5%
- [ ] 100% cho chắc chắn

> Cần vùng đệm để phản ứng trước khi phải đền.

## Cảnh báo "ổ đĩa sẽ đầy sau 3 ngày" nên xử lý ra sao?
- [x] Tạo ticket, không cần gọi nửa đêm
- [ ] Gọi người trực ngay trong đêm
- [ ] Bỏ qua cho tới khi đĩa đầy 95%
- [ ] Tự xóa log cũ và không ghi nhận

> Cần người nhưng chưa cần ngay.

## Khách đăng nhập sai liên tục bị ghi mức `Error`. Hại gì?
- [x] Lỗi thật bị chìm trong nhiễu
- [ ] Ổ đĩa đầy chậm hơn bình thường
- [ ] Khách bị khóa tài khoản oan
- [ ] Ứng dụng phải trả mã 500 cho họ

> `Error` là thứ cần người xem.

## Giữ 100% trace quá đắt mà vẫn muốn thấy request lỗi. Chọn?
- [x] Lấy mẫu ở cuối, giữ lỗi và chậm
- [ ] Lấy mẫu 1% ngay đầu mỗi request
- [ ] Lưu trace vào log mức Debug
- [ ] Chỉ bật trace khi đang có sự cố

> Lấy mẫu đầu không biết trước request nào sẽ lỗi.

## Đang sự cố, một người đề xuất khởi động lại tất cả ngay. Nên cân nhắc gì?
- [x] Lấy log và dump trước nếu kịp
- [ ] Khởi động lại luôn vì không mất gì
- [ ] Đợi đủ cả đội vào rồi mới làm
- [ ] Xóa log trước để khởi động nhanh

> Khởi động lại hay xóa mất dấu vết.

## Phân tích sau sự cố có 18 việc cần làm, không ai nhận. Nên?
- [x] Chọn vài việc, có người nhận và hạn
- [ ] Để nguyên danh sách cho ai rảnh thì làm
- [ ] Giao cả 18 việc cho người gây sự cố
- [ ] Dừng mọi tính năng tới khi xong đủ

> Ít mà làm xong hơn nhiều mà bỏ đó.

## Trang chết vì chứng chỉ TLS hết hạn. Lẽ ra có gì?
- [x] Cảnh báo trước ngày hết hạn
- [ ] Giám sát CPU của máy web
- [ ] Sao lưu chứng chỉ hằng ngày
- [ ] Runbook khởi động lại web

> Hạn chứng chỉ và tên miền là thứ hết âm thầm.

## Sự cố 20% request lỗi trong 60 phút tiêu ngân sách tương đương bao nhiêu phút hỏng hẳn?
- [x] 12 phút
- [ ] 60 phút
- [ ] 20 phút
- [ ] 3 phút

> 60 × 20% = 12, khi lượng truy cập đều.

## Runbook viết "kiểm tra hệ thống và xử lý phù hợp". Sửa thế nào?
- [x] Ghi lệnh cụ thể và kết quả mong đợi
- [ ] Ghi "liên hệ người viết hệ thống"
- [ ] Thêm phần giải thích kiến trúc thật dài
- [ ] Viết "kiểm tra kỹ toàn bộ hệ thống"

> Lúc nửa đêm cần việc làm được ngay.

## Database chết, trang quay vòng mãi không trả lời. Cần gì?
- [x] Timeout và trang báo lỗi rõ ràng
- [ ] Thêm máy chủ web
- [ ] Cache trang lỗi ở trình duyệt
- [ ] Tăng timeout của load balancer

> Lỗi nhanh và tử tế; thử lại vô hạn làm dồn tải.
