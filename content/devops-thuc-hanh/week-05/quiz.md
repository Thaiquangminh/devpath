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

## Truy vấn `rate(x[1m])` trong khi Prometheus kéo mỗi 60 giây thường ra trống. Vì sao?
- [x] Cửa sổ không đủ hai điểm để tính tốc độ
- [ ] `rate` chỉ dùng được với kiểu số liệu gauge
- [ ] Prometheus không giữ số liệu cũ hơn một phút
- [ ] Cần phải `sum` trước thì `rate` mới ra kết quả
> `rate` cần ít nhất hai mẫu trong cửa sổ. Thói quen tốt là cửa sổ từ bốn lần chu kỳ kéo trở lên.

## Thêm nhãn `version` vào số liệu request để so bản mới và bản cũ. Có gây bùng nổ nhãn không?
- [x] Thường không, vì mỗi lúc chỉ có vài phiên bản
- [ ] Có, vì mọi nhãn mới đều nhân đôi số chuỗi đang có
- [ ] Có, nên chỉ được ghi phiên bản vào log mà thôi
- [ ] Không, vì Prometheus không tính nhãn dạng chữ vào chuỗi
> Vấn đề là số giá trị khác nhau, không phải số nhãn. Phiên bản có vài giá trị cùng lúc, còn mã người dùng thì vô hạn.

## Hai cảnh báo cùng bật: "CPU node 95%" và "5% thanh toán lỗi". Cái nào nên gọi người dậy?
- [x] Thanh toán lỗi, vì khách đang bị ảnh hưởng
- [ ] CPU 95%, vì đó là nguyên nhân gốc của lỗi kia
- [ ] Cả hai, vì càng nhiều cảnh báo thì càng dễ tìm lỗi
- [ ] Không cái nào, vì chưa chắc hai việc có liên quan
> Gọi người theo triệu chứng. CPU là manh mối để xem khi điều tra; nó có thể cao mà khách vẫn ổn, hoặc không liên quan gì.

## Chỉ huy sự cố thấy chưa rõ nguyên nhân, nhưng có bản triển khai cách đây 10 phút. Quyết định hợp lý?
- [x] Quay lại bản trước ngay, song song điều tra tiếp
- [ ] Chờ tìm được dòng code lỗi rồi mới quay lại bản trước
- [ ] Khởi động lại tất cả dịch vụ để loại trừ lỗi tạm thời
- [ ] Triển khai thêm bản có nhiều log để thấy rõ nguyên nhân
> Quay lại rẻ và nhanh, đúng hay sai cũng biết trong vài phút. Chờ chắc chắn thì khách vẫn đang chịu lỗi.

## Bản phân tích sự cố ghi "sẽ cẩn thận hơn khi chạy migration". Vì sao việc này không đạt?
- [x] Không đổi gì trong hệ thống, không kiểm được
- [ ] Vì phải ghi rõ tên người đã chạy sai migration
- [ ] Vì chưa ghi số tiền thiệt hại do sự cố gây ra
- [ ] Vì việc cần làm phải do cấp quản lý trực tiếp viết
> Lời hứa không ngăn được lần sau. Việc tốt là một chốt chặn: pipeline từ chối migration không có `lock_timeout`, có người nhận và có hạn.

## Health check từ bên ngoài báo sập, còn dashboard nội bộ đều xanh. Nên nghi phần nào?
- [x] Đường từ ngoài vào: DNS, chứng chỉ, cân bằng tải
- [ ] Database, vì đó là phần duy nhất dashboard không đo
- [ ] Công cụ giám sát bên ngoài, vì số nội bộ đáng tin hơn
- [ ] Bộ nhớ của ứng dụng, vì rò rỉ không hiện trên dashboard
> Số nội bộ đo từ trong nên không thấy phần trước nó. Số request giảm mạnh trong khi không có lỗi cũng là một dấu hiệu.

## Dịch vụ phụ thuộc hai dịch vụ khác, mỗi cái đạt 99,9% và phải cùng sống. Tối đa nó đạt khoảng bao nhiêu?
- [x] Khoảng 99,8%, chưa kể lỗi của chính nó
- [ ] 99,9%, vì lấy theo dịch vụ yếu nhất trong chuỗi
- [ ] 99,99%, vì có hai dịch vụ cùng đứng phía sau hỗ trợ
- [ ] 99,95%, vì lấy trung bình của các dịch vụ liên quan
> Phụ thuộc nối tiếp thì nhân: 0,999 × 0,999 ≈ 0,998. Muốn cao hơn phải bỏ phụ thuộc cứng: cache, giá trị dự phòng, xử lý sau qua hàng đợi.

## Một người đi nghỉ thì không ai biết triển khai. Trong danh sách sẵn sàng production, thiếu gì?
- [x] Quy trình tự động và runbook ai cũng làm được
- [ ] Một người dự phòng được cấp thêm quyền quản trị cao nhất
- [ ] Lịch cấm phát hành trong những ngày người đó đi vắng
- [ ] Công cụ gọi điện để liên lạc người đó bất cứ lúc nào
> Kiến thức nằm trong đầu một người là điểm chết đơn. Cấp thêm quyền mà không có quy trình thì chỉ thêm người có thể làm sai.
