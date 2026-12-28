---
title: Test tuần 21: Security, privacy và data lifecycle
---

## Phân loại dữ liệu để làm gì?
- [x] Áp mức bảo vệ phù hợp
- [ ] Tăng tốc index
- [ ] Đặt tên đẹp
- [ ] Giảm số API
> Dữ liệu cá nhân cần kiểm soát chặt hơn.

## Mã hóa in transit dùng gì?
- [x] TLS
- [ ] Base64
- [ ] MD5
- [ ] Gzip
> Base64 không phải mã hóa.

## Xoay vòng secret an toàn cần?
- [x] Cho phép cũ và mới cùng hiệu lực một lúc
- [ ] Đổi rồi tắt hệ thống
- [ ] Gửi qua chat
- [ ] Không bao giờ đổi
> Tránh gián đoạn.

## Data retention là?
- [x] Quy định giữ bao lâu và xóa thế nào
- [ ] Giữ mãi mọi thứ
- [ ] Chỉ là backup
- [ ] Nén log
> Giữ ít thì rủi ro ít.

## Thư viện có lỗ hổng phát hiện bằng?
- [x] Quét dependency (dotnet list package --vulnerable)
- [ ] Đoán
- [ ] Đọc tên package
- [ ] Chạy load test
> Đưa vào CI.

## Chống dò mật khẩu cần?
- [x] Rate limit và khóa tạm, có MFA
- [ ] Báo rõ email nào tồn tại
- [ ] Bỏ log
- [ ] Mật khẩu tối đa 6 ký tự
> Đừng tiết lộ tài khoản tồn tại.

## Log có được chứa token không?
- [x] Không, phải che hoặc bỏ
- [ ] Có để debug
- [ ] Chỉ ở production
- [ ] Chỉ token admin
> Log thường nhiều người đọc.

## Yêu cầu xóa dữ liệu người dùng cần tính cả?
- [x] Bản sao, cache, file và backup theo chính sách
- [ ] Chỉ bảng users
- [ ] Chỉ UI
- [ ] Không cần
> Dữ liệu thường nằm nhiều nơi.

## Phân loại dữ liệu giúp quyết định điều gì?
- [x] Mức bảo vệ, quyền đọc và thời hạn lưu
- [ ] Ngôn ngữ lập trình dùng cho service
- [ ] Số instance cần chạy vào giờ đỉnh
- [ ] Thuật toán chia tải của load balancer
> Mỗi loại cần cách đối xử khác.

## Dữ liệu nào thuộc nhóm sensitive?
- [x] Mật khẩu đã băm và token
- [ ] Ảnh mèo đăng công khai
- [ ] Tên giống mèo trong danh mục
- [ ] Trang giới thiệu của trung tâm
> Cần bảo vệ cao nhất.

## Data minimization nghĩa là gì?
- [x] Không thu dữ liệu nếu không cần
- [ ] Nén dữ liệu để đỡ tốn đĩa
- [ ] Xóa mọi backup để tiết kiệm
- [ ] Chỉ lưu dữ liệu ở một bản
> Không có thì không lộ được.

## Mã hóa at rest bảo vệ trước rủi ro nào?
- [x] Lộ đĩa hoặc snapshot
- [ ] SQL injection từ API
- [ ] Người dùng đổi id trên URL
- [ ] Token bị đánh cắp trên trình duyệt
> Nó không thay cho kiểm soát truy cập.

## Mật khẩu nên băm thay vì mã hóa vì sao?
- [x] Không cần và không nên giải ngược lại
- [ ] Băm chạy nhanh hơn nên an toàn hơn
- [ ] Mã hóa không lưu được vào database
- [ ] Băm cho phép gửi lại mật khẩu cũ
> Kiểm tra bằng cách băm rồi so.

## Dịch vụ AWS nào quản lý khóa mã hóa?
- [x] KMS
- [ ] SQS
- [ ] ECR
- [ ] CloudFront
> KMS còn hỗ trợ phân quyền dùng khóa.

## Xoay secret không downtime cần gì?
- [x] Chấp nhận cả key cũ và mới một thời gian
- [ ] Thu hồi key cũ trước rồi mới tạo key mới
- [ ] Tắt hệ thống trong suốt lúc thay key
- [ ] Nhúng cả hai key vào mã nguồn
> Chuyển xong mới thu hồi cái cũ.

## File nào nên commit để mô tả biến môi trường cần có?
- [x] .env.example với giá trị giả
- [ ] .env chứa giá trị thật
- [ ] File dump của secret manager
- [ ] File khóa riêng của TLS
> Người mới biết cần điền gì.

## Data retention trả lời câu hỏi gì?
- [x] Lưu bao lâu và xóa thế nào
- [ ] Đọc nhanh tới mức nào
- [ ] Mã hóa bằng thuật toán nào
- [ ] Chạy trên region nào
> Giữ mãi là rủi ro và chi phí.

## Soft delete có đủ cho yêu cầu xóa dữ liệu không?
- [x] Không, vẫn cần xóa cứng theo lịch
- [ ] Đủ, vì dữ liệu không còn hiển thị
- [ ] Đủ, nếu cờ được đánh index
- [ ] Đủ, khi bảng đã được mã hóa
> Dữ liệu vẫn còn nguyên đó.

## Khi xóa thật dữ liệu người dùng, nơi nào dễ bị quên?
- [x] Cache, CDN, search index và log
- [ ] Bảng chính chứa tài khoản
- [ ] Dòng dữ liệu trên primary
- [ ] Màn hình danh sách của admin
> Dữ liệu có nhiều bản sao.

## Lệnh nào liệt kê package .NET có lỗ hổng?
- [x] dotnet list package --vulnerable
- [ ] dotnet build --no-restore
- [ ] dotnet new gitignore
- [ ] dotnet publish -c Release
> Nên chạy trong CI.

## Lock file giúp gì cho bảo mật dependency?
- [x] Ghim đúng phiên bản đã kiểm tra
- [ ] Mã hóa mã nguồn thư viện
- [ ] Tự vá mọi lỗ hổng mới
- [ ] Chặn mọi truy cập mạng
> Build lặp lại cho cùng kết quả.

## Trivy thường dùng để quét gì?
- [x] Lỗ hổng trong container image
- [ ] Truy vấn SQL chạy chậm
- [ ] Độ phủ của unit test
- [ ] Chi phí tài khoản cloud
> Image cũng chứa thư viện có lỗ hổng.

## Cách giảm bề mặt tấn công từ thư viện là gì?
- [x] Bỏ package không dùng
- [ ] Thêm nhiều thư viện dự phòng
- [ ] Không bao giờ cập nhật nữa
- [ ] Tắt toàn bộ test trong CI
> Ít mã ngoài thì ít lỗ hổng.

## Abuse khác tấn công kỹ thuật thường thấy ở điểm nào?
- [x] Dùng chức năng hợp lệ theo cách gây hại
- [ ] Luôn cần khai thác lỗi tràn bộ đệm
- [ ] Chỉ xảy ra bên trong mạng nội bộ
- [ ] Không bao giờ do bot thực hiện
> Ví dụ spam, scraping.

## Dấu hiệu nào gợi ý đang bị scraping?
- [x] Truy cập tuần tự hàng loạt id
- [ ] Một người đăng nhập mỗi sáng
- [ ] Ảnh được tải lên rồi xóa một lần
- [ ] Người dùng đổi mật khẩu định kỳ
> Mẫu truy cập không giống người thật.

## Vì sao chống abuse cần cân bằng?
- [x] Quá chặt sẽ làm khó người dùng thật
- [ ] Vì rate limit không chặn được bot nào
- [ ] Vì CAPTCHA làm mất dữ liệu người dùng
- [ ] Vì hạn mức chỉ áp dụng cho admin
> Đặt rào ở điểm nhạy cảm.

## Khi review bảo mật bằng checklist, mỗi mục "Đạt" nên kèm gì?
- [x] Bằng chứng
- [ ] Lời hứa sẽ kiểm
- [ ] Cảm nhận của người viết
- [ ] Tên công nghệ đang dùng
> Không có bằng chứng thì chỉ là phỏng đoán.
