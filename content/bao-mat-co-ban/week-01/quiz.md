---
title: Test tuần 1: Tư duy bảo mật và nền tảng mật mã
---

## Kẻ xấu đổi giá đơn hàng thành 1 đồng là vi phạm điều gì?
- [x] Toàn vẹn
- [ ] Bí mật
- [ ] Sẵn sàng
- [ ] Chống chối bỏ
> Dữ liệu bị sửa trái phép.

## Chữ E trong STRIDE là gì?
- [x] Leo thang quyền
- [ ] Lộ thông tin
- [ ] Mã hóa dữ liệu
- [ ] Xác thực người dùng
> Người dùng thường làm được việc của quản trị viên.

## Xác minh webhook cần dùng gì?
- [x] HMAC trên thân gốc, so trong thời gian cố định và kiểm tra thời gian
- [ ] HMAC trên JSON đã parse, so bằng `==` và kiểm tra thời gian
- [ ] SHA-256 của thân gốc, so trong thời gian cố định
- [ ] Kiểm tra địa chỉ IP của bên gửi và một header bí mật cố định
> Thiếu kiểm tra thời gian thì request cũ bị phát lại được.

## Vì sao hash số điện thoại không ẩn danh được?
- [x] Số khả năng ít nên dò hết rất nhanh
- [ ] Hàm băm có thể đảo ngược khi biết độ dài đầu vào
- [ ] Hai số khác nhau thường cho ra cùng một hash
- [ ] Hash bị đổi mỗi lần nên không tra cứu lại được
> Đầu vào dễ đoán thì hash không giấu được gì. Hash cố định và số khả năng ít nên lập bảng được.

## Dùng lại nonce với cùng khóa trong AES-GCM thì sao?
- [x] Lộ thông tin về bản rõ và có thể làm giả dữ liệu
- [ ] Bản mã thứ hai bị từ chối khi giải mã
- [ ] Chỉ mất khả năng phát hiện sửa đổi, nội dung vẫn kín
- [ ] Không sao nếu hai bản rõ có độ dài khác nhau
> Nonce phải là duy nhất với mỗi khóa.

## Mã hóa ổ đĩa của database chống được gì?
- [x] Mất ổ cứng hoặc lộ bản sao lưu
- [ ] SQL injection đọc bảng qua ứng dụng
- [ ] Quản trị viên database xem dữ liệu khi đang chạy
- [ ] Tài khoản ứng dụng bị lộ rồi đăng nhập vào database
> Database tự giải mã cho mọi truy vấn hợp lệ.

## Lựa chọn nào phù hợp để lưu mật khẩu?
- [x] Argon2id với muối riêng cho mỗi người
- [ ] SHA-512 với muối riêng cho mỗi người
- [ ] AES-256-GCM với khóa để trong KMS
- [ ] HMAC-SHA256 với một khóa chung
> Cần hàm cố ý chậm và tốn bộ nhớ.

## Muốn nâng số vòng băm cho người dùng cũ thì làm khi nào?
- [x] Khi họ đăng nhập thành công
- [ ] Chạy một lệnh đêm để băm lại từ hash cũ sang số vòng mới
- [ ] Khi họ gõ sai mật khẩu và yêu cầu đặt lại
- [ ] Ngay khi đổi cấu hình, bằng cách sửa cột số vòng
> Đó là lúc hệ thống có mật khẩu gốc trong tay.

## Kẻ xấu làm API ngừng phản hồi bằng cách gửi body 2 GB. Biện pháp đúng nhóm nhất?
- [x] Giới hạn kích thước request
- [ ] Bắt buộc đăng nhập cho mọi endpoint
- [ ] Ký HMAC cho thân của mỗi request
- [ ] Ghi log mọi request kèm địa chỉ IP

> Đây là chữ D trong STRIDE: giới hạn tốc độ và kích thước. Người đã đăng nhập vẫn gửi được body 2 GB.

## Người thường gọi thẳng API xóa người dùng vì giao diện chỉ ẩn nút. Lỗi gốc là gì?
- [x] Server không kiểm tra quyền
- [ ] Nút xóa chưa được ẩn đủ kỹ trong mã JavaScript
- [ ] Endpoint thiếu token chống CSRF cho người dùng
- [ ] API dùng tên đường dẫn quá dễ đoán

> Mọi thứ từ client đều bị người dùng điều khiển. Quyền phải kiểm ở server.

## Đội chấp nhận một rủi ro vì sửa quá tốn kém. Cần gì để quyết định này hợp lệ?
- [x] Người chịu trách nhiệm ký và ghi lý do
- [ ] Nhóm phát triển đồng ý miệng trong buổi họp
- [ ] Ghi một dòng TODO cạnh đoạn mã có rủi ro
- [ ] Chạy công cụ quét và thấy không có cảnh báo

> Chấp nhận rủi ro là một trong bốn cách xử lý, nhưng phải có chủ và có lý do để xem lại được.

## Link tải file kèm SHA-256 đặt trên cùng một máy chủ bị chiếm. Người tải được bảo vệ tới đâu?
- [x] Không, kẻ chiếm máy đổi được cả hai
- [ ] Được bảo vệ vì SHA-256 không thể tính ngược
- [ ] Được bảo vệ nếu trang tải bằng HTTPS
- [ ] Được một nửa vì hash khó sửa hơn file

> Hash không có khóa. Cần chữ ký số với khóa riêng để ở nơi khác.

## Hai dịch vụ dùng chung một khóa HMAC. Khi tranh chấp ai tạo ra một thông điệp, điều gì đúng?
- [x] Không phân biệt được, vì bên nào cũng tính được
- [ ] Bên tạo ra được xác định nhờ thời điểm trong HMAC
- [ ] Bên gửi không chối được vì chỉ bên gửi ký bằng khóa
- [ ] Phân biệt được nếu mỗi bên dùng nonce riêng

> Muốn chống chối bỏ phải dùng chữ ký số, chỉ một bên giữ khóa riêng. HMAC dùng chung khóa không cho chống chối bỏ.

## Ứng dụng bị chiếm hoàn toàn. Lớp mã hóa từng trường trong ứng dụng còn tác dụng không?
- [x] Gần như không, ứng dụng đang giữ quyền giải mã
- [ ] Còn, vì khóa nằm trong KMS nên kẻ tấn công không gọi được
- [ ] Còn, vì dữ liệu trong database vẫn ở dạng mã
- [ ] Còn nguyên nếu mỗi trường dùng một nonce riêng

> Kẻ điều khiển ứng dụng gọi được hàm giải mã hoặc KMS như chính ứng dụng.

## Cần kiểm tra mật khẩu người dùng chọn có nằm trong danh sách đã lộ mà không gửi mật khẩu đi. Cách nào?
- [x] Gửi 5 ký tự đầu của SHA-1 rồi tự so phần còn lại
- [ ] Gửi toàn bộ SHA-1 của mật khẩu rồi nhận có hoặc không
- [ ] Gửi mật khẩu đã mã Base64 qua kết nối HTTPS
- [ ] Gửi hash bcrypt của mật khẩu để dịch vụ so khớp

> Đó là k-anonymity của Have I Been Pwned: dịch vụ không biết mật khẩu nào đang được hỏi.

## Khóa mã hóa bị nghi lộ, dữ liệu cũ mang `key_id`. Lợi ích của `key_id` lúc xoay khóa?
- [x] Biết dòng nào dùng khóa nào để chuyển dần
- [ ] Cho phép giải mã dữ liệu cũ mà không cần giữ khóa cũ
- [ ] Làm bản mã cũ trở nên vô dụng với kẻ lấy được khóa
- [ ] Tự mã hóa lại mọi dòng ngay khi đổi khóa

> Dữ liệu mới dùng khóa mới ngay, dữ liệu cũ được mã lại dần. Khóa đã lộ vẫn phải bỏ.

## Tính năng cho tải ảnh đại diện. "Bề mặt tấn công" mới gồm gì?
- [x] File tải lên, tên file và thư viện xử lý ảnh
- [ ] Chỉ thêm một cột đường dẫn trong bảng người dùng
- [ ] Giao diện chọn ảnh và phần cắt ảnh ở trình duyệt
- [ ] Băng thông tăng lên khi nhiều người tải ảnh

> Mọi chỗ người ngoài đưa được dữ liệu vào đều là bề mặt tấn công, kể cả thư viện phân tích dữ liệu đó.

## Vì sao so HMAC trong thời gian cố định mà không dừng sớm ở byte khác đầu tiên?
- [x] Để thời gian trả lời không lộ số byte đúng
- [ ] Để phép so chạy nhanh hơn trên chữ ký dài
- [ ] Để kẻ tấn công không biết thuật toán băm đang dùng
- [ ] Để tránh lỗi khi hai chữ ký khác độ dài

> Dừng sớm cho phép đoán dần từng byte bằng cách đo thời gian rất nhiều lần.

## Bạn thấy trang của một công ty lạ có vẻ dính lỗi. Hành động đúng?
- [x] Không thử khai thác, báo qua kênh liên hệ bảo mật
- [ ] Thử một lần nhẹ để chắc chắn rồi mới gửi báo cáo
- [ ] Đăng lên mạng xã hội để công ty buộc phải sửa
- [ ] Tải thử vài bản ghi làm bằng chứng rồi xóa đi

> Không có văn bản cho phép thì thử khai thác hay quét đều có thể vi phạm pháp luật, dù ý tốt.

## Quên cấu hình phân quyền cho một endpoint mới. Theo "mặc định từ chối", endpoint đó phải thế nào?
- [x] Không ai gọi được cho tới khi được cấp quyền
- [ ] Ai đã đăng nhập thì gọi được cho tới khi siết lại
- [ ] Chỉ người trong mạng nội bộ gọi được mà không cần quyền
- [ ] Ai cũng đọc được nhưng không ghi được gì

> Sai sót cấu hình phải nghiêng về phía đóng. Trong ASP.NET Core có thể đặt chính sách mặc định yêu cầu đăng nhập.

## API nhận `price` trong body khi tạo đơn. Cách đúng?
- [x] Tính giá ở server từ mã sản phẩm
- [ ] Ký giá bằng Base64 ở trình duyệt
- [ ] Ẩn trường giá khỏi giao diện
- [ ] Chỉ nhận giá qua HTTPS

> Không tin giá trị quyết định tiền bạc do client gửi.

## Kiểm tra quyền ném ngoại lệ, mã bắt rồi cho qua. Vi phạm nguyên tắc nào?
- [x] Lỗi thì đóng
- [ ] Phòng thủ nhiều lớp
- [ ] Đơn giản hóa
- [ ] Tách bạch nhiệm vụ

> Không xác định được quyền thì phải từ chối.

## HTTPS đã bật. Vì sao webhook vẫn cần chữ ký?
- [x] HTTPS không chứng minh ai là người gọi
- [ ] HTTPS không mã hóa phần thân của request
- [ ] HTTPS chỉ bảo vệ chiều phản hồi về
- [ ] HTTPS cho phép sửa thân trên đường

> Bất kỳ ai cũng gọi được URL của bạn qua HTTPS.

## Mã hóa và hash khác nhau cốt lõi ở đâu?
- [x] Mã hóa đảo lại được khi có khóa
- [ ] Hash đảo lại được khi có salt
- [ ] Mã hóa cho ra độ dài cố định
- [ ] Hash cần khóa bí mật mới tính

> Mật khẩu vì vậy nên băm, không mã hóa.

## Lộ database, khóa mã hóa nằm ở dịch vụ quản lý khóa riêng. Kẻ xấu đọc được cột đã mã hóa không?
- [x] Chưa, trừ khi chiếm được quyền dùng khóa
- [ ] Được, vì bản mã tự chứa khóa giải
- [ ] Được, chỉ cần biết thuật toán đã mã hóa cột
- [ ] Chưa, và không bao giờ có cách nào

> Tách khóa khỏi dữ liệu buộc kẻ xấu phải chiếm cả hai.

## Cho người dùng tra đơn theo số điện thoại đã mã hóa ngẫu nhiên. Thêm gì?
- [x] Cột HMAC của số để tìm khớp
- [ ] Cột Base64 của số để tìm
- [ ] Dùng nonce cố định cho mọi dòng
- [ ] Giải mã cả bảng mỗi lần tìm

> HMAC với khóa riêng cho phép tìm bằng mà không để lộ số.

## Công ty tự viết thuật toán mã hóa "để không ai biết cách". Nhận xét?
- [x] Bí mật phải nằm ở khóa, không ở thuật toán
- [ ] An toàn hơn vì kẻ xấu không có tài liệu để đọc
- [ ] Chấp nhận được nếu mã không công khai
- [ ] Ổn nếu kết hợp thêm Base64 bên ngoài

> Thuật toán công khai được soi kỹ đáng tin hơn đồ tự chế.

## Vì sao mô hình hóa mối đe dọa nên làm lúc thiết kế?
- [x] Sửa thiết kế rẻ hơn sửa hệ thống đã chạy
- [ ] Sau khi chạy thì không còn mối đe dọa
- [ ] Công cụ quét chỉ chạy được lúc đó
- [ ] Để khỏi phải kiểm thử về sau

> Lỗi thiết kế phát hiện muộn phải viết lại nhiều.
