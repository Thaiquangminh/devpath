---
title: Test tuần 4: Bảo mật hạ tầng và chuỗi cung ứng
---

## Khóa API vừa lộ trên GitHub công khai. Việc đầu tiên là gì?
- [x] Thu hồi hoặc đổi khóa
- [ ] Xóa file và đẩy một commit mới
- [ ] Chuyển kho mã sang riêng tư
- [ ] Viết lại lịch sử Git
> Bot có thể đã lấy khóa trong vài phút.

## Vì sao xóa file bí mật ở lớp Docker sau không an toàn?
- [x] Lớp trước vẫn còn chứa file
- [ ] Lớp sau làm file bị mã hóa sai
- [ ] Docker tự khôi phục file khi chạy
- [ ] Lệnh xóa chỉ có hiệu lực lúc build
> Mỗi lệnh RUN tạo một lớp, xóa chỉ che đi ở lớp trên. Lớp chồng lên nhau; xóa chỉ che đi.

## CI nên cài thư viện npm bằng lệnh nào?
- [x] npm ci
- [ ] npm install
- [ ] npm update
- [ ] npm audit fix
> Nó cài đúng file khóa, không tự đổi phiên bản.

## Vì sao nên ghim GitHub Action theo mã commit?
- [x] Nhãn phiên bản có thể bị dời sang mã độc
- [ ] Để CI tải action nhanh hơn
- [ ] Vì nhãn phiên bản hết hạn theo thời gian
- [ ] Để action không cần quyền đọc kho mã
> Mã commit đầy đủ thì không đổi được nội dung.

## Gắn docker.sock vào container có rủi ro gì?
- [x] Container điều khiển được Docker và chiếm máy chủ
- [ ] Container đọc được log của container khác mà thôi
- [ ] Image phình to vì chứa thêm Docker
- [ ] Container không khởi động lại được
> Nó tạo được container mới gắn cả ổ đĩa máy chủ.

## Trong mô hình chia trách nhiệm của cloud, việc nào luôn là của khách hàng?
- [x] Quyền truy cập và dữ liệu
- [ ] Bảo vệ vật lý của máy chủ
- [ ] Vá lớp ảo hóa bên dưới
- [ ] Thay thế phần cứng hỏng
> Dịch vụ quản lý sẵn cũng không lo hộ hai phần này.

## Bản sao lưu chống mã độc tống tiền tốt cần gì?
- [x] Có bản ở nơi khác không sửa, không xóa được và đã thử khôi phục
- [ ] Bản sao đồng bộ tức thời sang máy thứ hai
- [ ] Bản nén được mã hóa kỹ, cất cùng tài khoản và giữ lại suốt nhiều tháng
- [ ] Sao lưu thật dày và giữ trên đúng máy chủ đó
> Kẻ tấn công thường xóa bản sao lưu trước. Đồng bộ tức thời chép luôn cả dữ liệu đã bị mã hóa.

## Hóa đơn cloud tăng vọt bất thường nên nghĩ tới gì?
- [x] Có thể tài khoản bị chiếm để đào tiền ảo
- [ ] Giá dịch vụ đổi vào đầu tháng
- [ ] Log ghi nhiều hơn do bật Debug
- [ ] WAF đang chặn quá nhiều request
> Cảnh báo chi phí cũng là cảnh báo bảo mật.

## Dùng OIDC cho CI triển khai lên cloud đem lại gì?
- [x] Không còn khóa dài hạn để bị lộ
- [ ] Không cần phân quyền cho job CI nữa
- [ ] Pipeline chạy nhanh hơn do bỏ xác thực
- [ ] Khóa dài hạn được xoay tự động hằng ngày

> CI đổi danh tính lấy quyền tạm. Vẫn phải giới hạn quyền và điều kiện kho, nhánh.

## `ENV API_KEY=...` trong Dockerfile rồi đẩy image lên kho. Ai thấy khóa?
- [x] Bất kỳ ai kéo được image
- [ ] Chỉ người có quyền vào container đang chạy
- [ ] Không ai, vì `ENV` chỉ tồn tại lúc build
- [ ] Chỉ người có Dockerfile gốc

> Cấu hình image đọc được bằng `docker history` hoặc `docker inspect`.

## Gói npm mới ra một giờ có `postinstall` lạ. Cách giảm rủi ro cho CI?
- [x] Tắt script khi cài và chờ trước khi nâng bản
- [ ] Chạy `npm audit` sau bước cài
- [ ] Luôn cài bản mới nhất để có bản vá
- [ ] Chạy CI bằng image có sẵn antivirus

> Script lúc cài chạy trên máy CI nơi có token.

## Container chạy root, dùng chung kernel với máy chủ. Vì sao `USER` thường vẫn đáng đặt?
- [x] Giảm thiệt hại nếu có đường thoát ra ngoài
- [ ] Vì `USER` thường thay được cho việc vá kernel
- [ ] Vì nó làm container có kernel riêng
- [ ] Vì root trong container không đọc được file của app

> Phòng thủ nhiều lớp: thoát được ra mà không phải root thì làm được ít hơn.

## Dịch vụ mã nguồn mở quan trọng chỉ có một người duy trì. Bài học từ vụ xz?
- [x] Đó là rủi ro cần biết và theo dõi
- [ ] Nên tránh mọi thư viện mã nguồn mở
- [ ] Mã nguồn mở công khai nên chắc đã có người soát
- [ ] Ghim phiên bản là loại bỏ được rủi ro này

> Kẻ tấn công kiên nhẫn có thể giành lòng tin rồi chèn mã.

## Hóa đơn cloud tăng gấp mười trong một đêm ở vùng đội chưa từng dùng. Việc đầu tiên?
- [x] Thu hồi khóa nghi lộ và chặn tài nguyên lạ
- [ ] Chờ hết tháng để đối chiếu hóa đơn
- [ ] Xóa toàn bộ tài khoản cloud ngay
- [ ] Đặt cảnh báo ngân sách rồi theo dõi

> Đó là dấu hiệu điển hình của đào tiền ảo bằng khóa bị lộ.

## Kho file chứa hóa đơn khách để công khai "cho dễ tải". Cách đúng?
- [x] Để riêng tư và cấp link ký sẵn có hạn
- [ ] Để công khai nhưng đặt tên file ngẫu nhiên
- [ ] Để công khai và chặn máy tìm kiếm lập chỉ mục
- [ ] Đặt mật khẩu chung cho mọi khách tải file

> Server kiểm quyền rồi phát link tạm thời.

## Quyền `iam:PassRole` trên `*` kèm quyền tạo máy chủ. Vì sao nguy hiểm?
- [x] Gắn được role admin vào máy mình tạo
- [ ] Đổi được mật khẩu của mọi người dùng IAM
- [ ] Làm role hiện tại hết hạn sớm
- [ ] Đọc được khóa bí mật của mọi role

> Quyền nhỏ kết hợp thành quyền lớn. Giới hạn `PassRole` vào đúng role cần thiết.

## Báo cáo lỗi gửi sang dịch vụ ngoài kèm header `Authorization`. Sửa thế nào?
- [x] Lọc bỏ header nhạy cảm trước khi gửi
- [ ] Mã hóa Base64 header trước khi gửi
- [ ] Gửi header qua một kết nối HTTPS riêng
- [ ] Rút ngắn thời gian giữ báo cáo ở dịch vụ đó

> Token trong báo cáo lỗi là token đã lộ cho bên thứ ba và mọi người xem được dashboard.

## File trạng thái Terraform được commit vào Git. Vấn đề?
- [x] Nó chứa bí mật ở dạng rõ
- [ ] Terraform sẽ xung đột khi nhiều người sửa và không gì hơn
- [ ] Nó làm kho mã nặng và chậm khi tải về
- [ ] Nó để lộ mã nguồn của ứng dụng

> Lưu state ở kho từ xa có mã hóa và phân quyền; coi khóa đã commit là lộ.

## Image đã ký bằng cosign chứng minh điều gì?
- [x] Image đúng do pipeline của mình tạo ra
- [ ] Image không có lỗ hổng bảo mật nào
- [ ] Image được mã hóa nên người lạ không kéo được
- [ ] Mã trong image đã được người khác review

> Chữ ký chứng minh nguồn gốc và toàn vẹn, không chứng minh mã an toàn.

## Máy chủ nghe SSH trên Internet, cho đăng nhập root bằng mật khẩu. Sửa gì trước?
- [x] Chỉ cho khóa, cấm root và đóng cổng ra ngoài
- [ ] Đổi cổng SSH sang một số ít gặp để tránh bị quét
- [ ] Đặt mật khẩu root dài hơn
- [ ] Ghi log đăng nhập chi tiết hơn

> Bỏ hẳn đường đoán mật khẩu và giảm chỗ chạm được từ ngoài.

## Khóa truy cập cloud bị đẩy nhầm lên repo công khai 5 phút rồi xóa. Coi như?
- [x] Đã lộ, thu hồi ngay
- [ ] An toàn vì xóa nhanh
- [ ] An toàn nếu chưa ai fork
- [ ] Chỉ cần theo dõi thêm

> Bot quét repo công khai trong vài giây.

## Pipeline build tải script từ Internet rồi `curl | sh`. Sửa hợp lý?
- [x] Ghim phiên bản và kiểm checksum
- [ ] Thêm `-k` cho `curl`
- [ ] Chạy script bằng root
- [ ] Tải lại hai lần liên tiếp

> Nội dung ở URL có thể đổi bất cứ lúc nào.

## Bí mật nào nên đưa vào lúc build image?
- [x] Không đưa vào lớp image
- [ ] Khóa database qua `ARG`
- [ ] Khóa API qua `ENV`
- [ ] File `.env` qua `COPY`

> Dùng secret mount lúc build, hoặc cấp lúc chạy.

## Sao lưu nằm cùng tài khoản, cùng quyền với dữ liệu gốc. Thiếu gì?
- [x] Bản tách riêng mà kẻ chiếm quyền không xóa được
- [ ] Nén bản sao lưu cho nhỏ hơn
- [ ] Sao lưu thường xuyên hơn, mỗi giờ một lần thay vì mỗi ngày
- [ ] Đặt tên bản sao lưu khó đoán

> Mã độc tống tiền xóa sao lưu trước.

## Hạn chế egress giúp gì khi một phụ thuộc bị cài mã độc?
- [x] Khó gửi dữ liệu ra ngoài
- [ ] Mã độc không chạy được
- [ ] Gói độc tự bị gỡ khỏi bản build
- [ ] Secret tự được xoay

> Giảm thiệt hại, không ngăn việc cài.

## Người nghỉ việc vẫn còn khóa dùng chung của đội. Bài học?
- [x] Cấp quyền theo cá nhân để thu hồi được
- [ ] Đổi mật khẩu wifi văn phòng
- [ ] Lưu khóa trong một tài liệu chung của đội
- [ ] Đặt khóa dài hơn

> Bí mật dùng chung không thu hồi riêng được.

## Ai chịu trách nhiệm cấu hình quyền truy cập kho file trên cloud?
- [x] Bạn, người dùng dịch vụ
- [ ] Nhà cung cấp cloud
- [ ] Nhà cung cấp mạng Internet
- [ ] Không ai, mặc định đã an toàn

> Hạ tầng là của họ, cấu hình là của bạn.

## Quét image thấy lỗ hổng ở gói không dùng tới. Cách tốt?
- [x] Bỏ gói đó khỏi image
- [ ] Tắt công cụ quét
- [ ] Đánh dấu bỏ qua vĩnh viễn
- [ ] Đổi tag của image

> Bớt gói là bớt cả lỗ hổng tương lai.
