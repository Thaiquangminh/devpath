---
title: Test tuần 21: Security, privacy và data lifecycle
---

## Phân loại dữ liệu để làm gì?
- [x] Áp mức bảo vệ phù hợp
- [ ] Quyết định ai được sửa dữ liệu đó
- [ ] Chọn ngôn ngữ để viết hệ thống
- [ ] Tính số máy chủ cần cho dữ liệu
> Dữ liệu cá nhân cần kiểm soát chặt hơn. Nó không tự gán quyền sửa, chọn ngôn ngữ hay tính số máy.

## Mã hóa in transit dùng gì?
- [x] TLS
- [ ] Chỉ mã hóa mật khẩu trước khi lưu
- [ ] Lớp che dữ liệu trên giao diện web
- [ ] Chữ ký số gắn vào từng bản ghi
> Base64 không phải mã hóa. Băm mật khẩu, che giao diện hay chữ ký bản ghi không bảo vệ đường truyền.

## Xoay vòng secret an toàn cần?
- [x] Cho phép cũ và mới cùng hiệu lực một lúc
- [ ] Đổi giá trị cũ ngay rồi khởi động lại
- [ ] Để secret không bao giờ hết hạn dùng
- [ ] Gửi secret mới cho từng người qua chat
> Tránh gián đoạn. Đổi ngay gây gián đoạn, không hết hạn là không xoay, gửi qua chat làm lộ.

## Data retention là?
- [x] Quy định giữ bao lâu và xóa thế nào
- [ ] Cách sao lưu dữ liệu sang region khác
- [ ] Thuật toán nén dữ liệu cũ cho đỡ tốn
- [ ] Quyền đọc dữ liệu theo từng vai trò
> Giữ ít thì rủi ro ít. Sao lưu, nén và phân quyền không nói về thời hạn giữ.

## Thư viện có lỗ hổng phát hiện bằng?
- [x] Quét dependency (dotnet list package --vulnerable)
- [ ] Đọc mã nguồn của từng thư viện mỗi khi có thời gian
- [ ] Chạy lại unit test sau mỗi lần build
- [ ] Bật HTTPS cho mọi kết nối ra ngoài
> Đưa vào CI. Đọc tay không xuể, unit test và HTTPS không phát hiện CVE.

## Chống dò mật khẩu cần?
- [x] Rate limit và khóa tạm, có MFA
- [ ] Bắt mật khẩu thật dài là đủ rồi
- [ ] Ẩn thông báo lỗi trên form đăng nhập
- [ ] Chỉ kiểm CAPTCHA ở phía trình duyệt
> Đừng tiết lộ tài khoản tồn tại. Mật khẩu dài, ẩn lỗi hay CAPTCHA chỉ ở client đều không chặn được dò tự động.

## Log có được chứa token không?
- [x] Không, phải che hoặc bỏ
- [ ] Được, nếu log chỉ đội dev đọc
- [ ] Được, nếu token sắp hết hạn
- [ ] Được, ở mức Debug khi gỡ lỗi
> Log thường nhiều người đọc. Ai đọc log, token sắp hết hạn hay mức Debug đều không khiến việc ghi an toàn.

## Yêu cầu xóa dữ liệu người dùng cần tính cả?
- [x] Bản sao, cache, file và backup theo chính sách
- [ ] Chỉ dòng trong bảng `users` chính
- [ ] Chỉ database chính, còn bản backup thì giữ mãi
- [ ] Riêng dữ liệu người đó đang thấy
> Dữ liệu thường nằm nhiều nơi. Chỉ bảng chính hay phần đang thấy để sót nhiều bản sao.

## Phân loại dữ liệu giúp quyết định điều gì?
- [x] Mức bảo vệ, quyền đọc và thời hạn lưu
- [ ] Ngôn ngữ và framework của dịch vụ
- [ ] Số bản sao và region cần triển khai
- [ ] Cách đặt tên bảng và tên cột
> Mỗi loại cần cách đối xử khác. Phân loại không chọn công nghệ, số bản sao hay cách đặt tên.

## Dữ liệu nào thuộc nhóm sensitive?
- [x] Mật khẩu đã băm và token
- [ ] Tên hiển thị công khai của người dùng
- [ ] Tiêu đề bài viết đã đăng công khai
- [ ] Số phiên bản của ứng dụng
> Cần bảo vệ cao nhất. Tên công khai, tiêu đề đã đăng và số phiên bản vốn không cần giữ kín.

## Data minimization nghĩa là gì?
- [x] Không thu dữ liệu nếu không cần
- [ ] Nén dữ liệu lại cho nhỏ nhất có thể
- [ ] Thu nhiều rồi ẩn bớt trên giao diện
- [ ] Chỉ lưu dữ liệu trong bộ nhớ tạm
> Không có thì không lộ được. Nén, ẩn giao diện hay lưu tạm vẫn là đã thu thập.

## Mã hóa at rest bảo vệ trước rủi ro nào?
- [x] Lộ đĩa hoặc snapshot
- [ ] Kẻ xấu chèn SQL qua ứng dụng
- [ ] Người dùng đoán id của người khác
- [ ] Nghe lén gói tin trên đường truyền
> Nó không thay cho kiểm soát truy cập. SQL injection, đoán id và nghe lén cần biện pháp khác.

## Mật khẩu nên băm thay vì mã hóa vì sao?
- [x] Không cần và không nên giải ngược lại
- [ ] Vì băm cho kết quả ngắn hơn mã hóa
- [ ] Vì mã hóa mật khẩu chạy quá chậm
- [ ] Để quản trị viên đọc lại khi cần
> Kiểm tra bằng cách băm rồi so. Lý do không phải độ dài hay tốc độ, và quản trị viên không được đọc mật khẩu.

## Dịch vụ AWS nào quản lý khóa mã hóa?
- [x] KMS
- [ ] IAM
- [ ] GuardDuty
- [ ] CloudTrail
> KMS còn hỗ trợ phân quyền dùng khóa. IAM quản quyền, GuardDuty phát hiện mối đe dọa, CloudTrail ghi lịch sử gọi API.

## Xoay secret không downtime cần gì?
- [x] Chấp nhận cả key cũ và mới một thời gian
- [ ] Đổi key giữa đêm khi không ai dùng
- [ ] Tắt dịch vụ vài giây rồi bật lại
- [ ] Giữ key cũ mãi song song với key mới
> Chuyển xong mới thu hồi cái cũ. Đổi giữa đêm hay tắt dịch vụ vẫn gián đoạn, giữ key cũ mãi thì xoay vô nghĩa.

## File nào nên commit để mô tả biến môi trường cần có?
- [x] .env.example với giá trị giả
- [ ] .env với giá trị thật của dev
- [ ] secrets.json chép từ production
- [ ] .env.local của máy người viết
> Người mới biết cần điền gì. Các file kia chứa giá trị thật và không được vào Git.

## Data retention trả lời câu hỏi gì?
- [x] Lưu bao lâu và xóa thế nào
- [ ] Ai được sửa và qua giao diện nào
- [ ] Mã hóa bằng thuật toán gì
- [ ] Sao lưu vào lúc mấy giờ
> Giữ mãi là rủi ro và chi phí. Quyền sửa, thuật toán và giờ sao lưu là câu hỏi khác.

## Soft delete có đủ cho yêu cầu xóa dữ liệu không?
- [x] Không, vẫn cần xóa cứng theo lịch
- [ ] Đủ, vì người dùng không còn thấy nữa
- [ ] Đủ nếu dữ liệu đã được mã hóa đĩa
- [ ] Đủ nếu có thêm index lọc cờ xóa
> Dữ liệu vẫn còn nguyên đó. Ẩn, mã hóa đĩa hay thêm index đều không làm dữ liệu biến mất.

## Khi xóa thật dữ liệu người dùng, nơi nào dễ bị quên?
- [x] Cache, CDN, search index và log
- [ ] Bảng chính chứa hồ sơ của người dùng
- [ ] Khóa ngoại trỏ thẳng tới bảng `users`
- [ ] Phiên đăng nhập hiện tại của họ
> Dữ liệu có nhiều bản sao. Bảng chính, khóa ngoại và phiên đăng nhập là những nơi dễ nhớ tới.

## Lệnh nào liệt kê package .NET có lỗ hổng?
- [x] dotnet list package --vulnerable
- [ ] dotnet restore --check-security
- [ ] dotnet test --list-vulnerabilities
- [ ] dotnet nuget verify --all
> Nên chạy trong CI. Ba lệnh kia không có tùy chọn đó hoặc chỉ kiểm chữ ký gói.

## Lock file giúp gì cho bảo mật dependency?
- [x] Ghim đúng phiên bản đã kiểm tra
- [ ] Tự vá các lỗ hổng khi build lại
- [ ] Chặn mọi gói chưa được ký số
- [ ] Tải phiên bản mới nhất mỗi lần
> Build lặp lại cho cùng kết quả. Lock file không vá lỗi, không kiểm chữ ký và không lấy bản mới nhất.

## Trivy thường dùng để quét gì?
- [x] Lỗ hổng trong container image
- [ ] Lỗi logic kiểm quyền trong endpoint
- [ ] Hiệu năng truy vấn của database
- [ ] Độ phủ test của mã ứng dụng
> Image cũng chứa thư viện có lỗ hổng. Trivy không hiểu logic quyền, không đo hiệu năng hay độ phủ test.

## Cách giảm bề mặt tấn công từ thư viện là gì?
- [x] Bỏ package không dùng
- [ ] Gói thư viện vào một file duy nhất
- [ ] Đổi tên package trong file dự án
- [ ] Cài thêm package để quét package
> Ít mã ngoài thì ít lỗ hổng. Gộp file, đổi tên hay thêm package không bớt mã bên ngoài.

## Abuse khác tấn công kỹ thuật thường thấy ở điểm nào?
- [x] Dùng chức năng hợp lệ theo cách gây hại
- [ ] Luôn cần một lỗ hổng phần mềm mới
- [ ] Chỉ đến từ người trong nội bộ đội
- [ ] Làm hỏng server thay vì dữ liệu
> Ví dụ spam, scraping. Abuse không cần lỗ hổng, đến từ bất cứ ai và không nhằm làm hỏng server.

## Dấu hiệu nào gợi ý đang bị scraping?
- [x] Truy cập tuần tự hàng loạt id
- [ ] Một người đăng nhập sai nhiều lần
- [ ] Nhiều người mở cùng một trang hot
- [ ] CPU tăng khi job đêm chạy
> Mẫu truy cập không giống người thật. Sai mật khẩu, trang hot hay job đêm không phải mẫu vét cạn.

## Vì sao chống abuse cần cân bằng?
- [x] Quá chặt sẽ làm khó người dùng thật
- [ ] Quá chặt sẽ tốn nhiều RAM máy chủ
- [ ] Giới hạn làm sai thứ tự request
- [ ] Luật chặn làm log khó đọc hơn
> Đặt rào ở điểm nhạy cảm. Cái giá chính là trải nghiệm, không phải RAM, thứ tự request hay log.

## Khi review bảo mật bằng checklist, mỗi mục "Đạt" nên kèm gì?
- [x] Bằng chứng
- [ ] Chữ ký của người trưởng nhóm
- [ ] Lời hứa sẽ kiểm lại sau này
- [ ] Tên thư viện đang được dùng
> Không có bằng chứng thì chỉ là phỏng đoán. Chữ ký, lời hứa hay tên thư viện không cho kiểm lại được.

## Người dùng báo thấy đơn của người khác khi đổi số trên URL. Loại lỗi?
- [x] Thiếu kiểm quyền theo đối tượng
- [ ] SQL injection ở tham số tìm kiếm
- [ ] Chưa xác thực người đăng nhập
- [ ] Cross-site scripting trên trang đơn
> Đăng nhập chưa đủ, phải kiểm sở hữu. Người báo đã đăng nhập, và đổi số không liên quan SQL hay script.

## Log lỗi ghi cả header `Authorization`. Hậu quả?
- [x] Ai đọc log có thể mạo danh
- [ ] Log phình to nên tốn tiền lưu
- [ ] Request sau bị từ chối vì token cũ
- [ ] Header bị trình duyệt chặn lại
> Token là chìa khóa. Rủi ro lớn không phải dung lượng, token cũ hay trình duyệt.

## Laptop chứa bản sao database bị mất. Thứ giảm thiệt hại nhất?
- [x] Mã hóa toàn bộ ổ đĩa
- [ ] Mật khẩu đăng nhập hệ điều hành
- [ ] Sao lưu database hằng đêm lên cloud
- [ ] Tường lửa trên máy laptop đó
> Dữ liệu at rest không đọc được. Mật khẩu hệ điều hành bị vượt qua bằng cách tháo đĩa; sao lưu và tường lửa không bảo vệ bản đã mất.

## Nghi khóa API bên thứ ba bị lộ từ tuần trước. Ngoài đổi khóa còn làm gì?
- [x] Xem log sử dụng trong thời gian đó
- [ ] Đợi xem có ai dùng khóa đó không
- [ ] Xóa log cũ cho khỏi lộ thêm
- [ ] Đổi tên biến chứa khóa trong code
> Phải biết khóa đã bị dùng vào việc gì. Chờ, xóa log hay đổi tên biến không cho biết thiệt hại.

## Giữ mãi mọi dữ liệu "cho chắc". Rủi ro?
- [x] Lộ thì thiệt hại lớn hơn, chi phí tăng
- [ ] Database sẽ từ chối ghi thêm dữ liệu
- [ ] Không đọc được dữ liệu quá cũ
- [ ] Chỉ mục tự mất hiệu lực dần
> Dữ liệu cũ là gánh nặng. Database không từ chối, dữ liệu cũ vẫn đọc được, và đó mới là rủi ro.

## Vì sao ảnh tải lên cần giới hạn cả số lượng theo ngày, không chỉ tốc độ?
- [x] Tải đều đặn vẫn tích thành chi phí lớn
- [ ] Tốc độ không giới hạn được ảnh
- [ ] Vì CDN tính phí theo số người dùng
- [ ] Để worker chạy đúng thứ tự tải
> Quota chặn tổng, rate limit chặn nhịp. Giới hạn tốc độ có tác dụng nhưng không chặn tổng; CDN và worker không phải lý do.

## Một thư viện không còn được bảo trì. Vì sao đáng lo dù chưa có cảnh báo?
- [x] Lỗ hổng mới sẽ không có ai vá
- [ ] Thư viện sẽ tự ngừng chạy sau một năm
- [ ] NuGet sẽ xóa gói khỏi kho lưu trữ
- [ ] Gói không còn biên dịch được nữa
> Lên kế hoạch thay thế. Nó không tự ngừng chạy, bị xóa khỏi kho hay hết biên dịch được ngay.

## Đội bảo mật chỉ quét trước ngày phát hành lớn. Nên đổi thế nào?
- [x] Quét tự động ở mỗi PR và định kỳ
- [ ] Quét kỹ hơn nhưng chỉ mỗi năm một lần
- [ ] Chỉ quét khi khách hàng yêu cầu
- [ ] Giao một người đọc CVE khi rảnh
> Lỗ hổng mới công bố bất cứ lúc nào. Quét thưa, theo yêu cầu hay khi rảnh đều để hở thời gian dài.

## Người dùng sửa được `role` của mình qua API cập nhật hồ sơ. Lỗi gì?
- [ ] Thiếu index trên cột role
- [x] Nhận thẳng dữ liệu vào entity
- [ ] Thiếu mã hóa trên đường truyền
- [ ] Token hết hạn quá muộn
> Chỉ nhận những trường được phép sửa.

## Log nên xử lý dữ liệu nhạy cảm thế nào?
- [x] Không ghi, hoặc che trước khi ghi
- [ ] Ghi ở mức Debug trên production
- [ ] Ghi đầy đủ rồi giới hạn người xem
- [ ] Mã hóa base64 trước khi ghi
> Base64 không phải mã hóa.

## Khi secret có thể đã lộ, thứ tự đúng?
- [ ] Chờ tới khi thấy dấu hiệu bị dùng
- [ ] Dọn lịch sử git rồi mới xoay
- [x] Xoay trước, điều tra và dọn sau
- [ ] Điều tra xong hết mới xoay
> Mỗi phút khóa còn sống là rủi ro.

## Quyền tối thiểu cho tài khoản database của ứng dụng?
- [x] Chỉ thao tác trên bảng nó cần
- [ ] Dùng chung tài khoản quản trị
- [ ] Superuser để khỏi lỗi quyền
- [ ] Chủ sở hữu mọi database
> Giảm thiệt hại khi bị khai thác.

## Tham số hóa truy vấn chống được gì?
- [x] SQL injection
- [ ] Lộ khóa API
- [ ] Từ chối dịch vụ
- [ ] Dò mật khẩu
> Dữ liệu không được hiểu thành lệnh.

## Bản sao lưu cần được bảo vệ thế nào?
- [x] Mã hóa và hạn chế người truy cập
- [ ] Gửi bản sao qua email cho cả đội cùng giữ
- [ ] Để công khai vì chỉ là bản sao
- [ ] Không cần vì ít khi dùng tới
> Nó chứa toàn bộ dữ liệu.

## Dependency scan nên chạy khi nào?
- [ ] Chỉ lúc tạo dự án
- [x] Mỗi PR và định kỳ
- [ ] Mỗi năm một lần
- [ ] Khi đã bị tấn công
> Lỗ hổng mới xuất hiện cả khi mã không đổi.

## Thời hạn giữ dữ liệu nên do điều gì quyết định?
- [ ] Mặc định của database
- [ ] Dung lượng đĩa còn trống
- [x] Mục đích dùng và nghĩa vụ pháp lý
- [ ] Sở thích của người viết mã ứng dụng
> Hết mục đích thì xóa.
