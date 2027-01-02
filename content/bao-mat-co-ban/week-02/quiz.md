---
title: Test tuần 2: Danh tính: đăng nhập và phiên
---

## Thuộc tính cookie nào ngăn JavaScript đọc mã phiên?
- [x] HttpOnly
- [ ] Secure
- [ ] SameSite=Strict
- [ ] Partitioned
> Nó giảm thiệt hại khi trang bị XSS.

## Sinh mã phiên mới khi đăng nhập để chống gì?
- [x] Cố định phiên
- [ ] Đánh cắp phiên qua XSS
- [ ] Giả mạo request chéo trang
- [ ] Dò đoán mã phiên
> Mã kẻ xấu biết trước sẽ không còn dùng được.

## Phát biểu nào đúng về JWT thông thường?
- [x] Ai cũng đọc được nội dung, chữ ký chỉ chống sửa
- [ ] Được mã hóa nên chỉ server có khóa mới đọc được
- [ ] Sửa được payload miễn là giữ nguyên header
- [ ] Hủy được ngay trên server mà không cần lưu gì
> Payload chỉ là Base64URL.

## Phòng lỗi alg none và nhầm thuật toán bằng cách nào?
- [x] Server cố định thuật toán và khóa, không tin header của token
- [ ] Đọc `alg` trong header rồi chọn khóa theo đó
- [ ] Chỉ từ chối `none`, còn lại theo header
- [ ] Dùng khóa HMAC thật dài và đổi định kỳ cho mọi thuật toán
> Không để dữ liệu do bên ngoài gửi quyết định cách kiểm tra.

## Tham số state trong OAuth chống điều gì?
- [x] CSRF ở bước quay về
- [ ] XSS trên trang đăng nhập
- [ ] Code bị đổi token trên máy khác
- [ ] Lộ `client_secret`
> Nó gắn phản hồi với đúng phiên đã bắt đầu. Đổi code trên máy khác là việc PKCE chặn.

## Token nào cho client biết người dùng là ai trong OIDC?
- [x] id_token
- [ ] access_token
- [ ] refresh_token
- [ ] authorization code
> access_token dành cho API.

## Yếu tố nào chống được lừa đảo?
- [x] Passkey
- [ ] TOTP
- [ ] Mã OTP qua SMS
- [ ] Thông báo đẩy bấm đồng ý
> Chữ ký gắn với tên miền thật nên trang giả không dùng được.

## Nhồi mật khẩu (credential stuffing) là gì?
- [x] Thử các cặp email và mật khẩu đã lộ từ nơi khác
- [ ] Thử mọi tổ hợp ký tự cho một tài khoản
- [ ] Thử một mật khẩu phổ biến cho nhiều tài khoản
- [ ] Gửi thật nhiều request đăng nhập để làm sập
> Khóa tài khoản sau vài lần sai không chặn được kiểu này.

## Đăng xuất chỉ xóa cookie ở trình duyệt. Kẻ đã chép mã phiên trước đó thì sao?
- [x] Vẫn dùng được cho tới khi phiên hết hạn
- [ ] Mất tác dụng ngay vì cookie gốc đã bị xóa
- [ ] Mất tác dụng khi người dùng đăng nhập lại
- [ ] Chỉ dùng được nếu kẻ đó cùng địa chỉ IP

> Server phải xóa dòng phiên thì mã mới hết giá trị.

## Ngân hàng muốn người vào từ link trong email vẫn thấy mình đã đăng nhập, nhưng POST từ trang lạ không kèm cookie. Chọn gì?
- [x] `SameSite=Lax`
- [ ] `SameSite=Strict`
- [ ] `SameSite=None; Secure`
- [ ] Không đặt `SameSite`, chỉ đặt `HttpOnly`

> `Lax` gửi cookie khi bấm link, không gửi với POST chéo trang. Strict bỏ cookie cả khi bấm link từ email.

## Token phát cho ứng dụng chấm công lại gọi được API trả lương dùng chung nơi phát. Thiếu kiểm tra gì?
- [x] Trường `aud`
- [ ] Chữ ký của token
- [ ] Trường `exp`
- [ ] Trường `sub`

> Mỗi API chỉ nhận token phát cho chính nó.

## Refresh token cũ đã xoay bỗng được gửi lên lần nữa. Hệ thống nên làm gì?
- [x] Hủy cả chuỗi token và bắt đăng nhập lại
- [ ] Cấp thêm một cặp token mới và ghi log
- [ ] Từ chối token cũ, giữ nguyên token mới
- [ ] Gia hạn refresh token mới thêm một ngày

> Hai bên cùng giữ một token nghĩa là có một bên là kẻ trộm, mà không biết bên nào.

## Ứng dụng dòng lệnh chạy trên máy chủ không có trình duyệt cần người dùng đăng nhập. Luồng nào?
- [x] Device code
- [ ] Authorization code có redirect về localhost
- [ ] Client credentials
- [ ] Nhập mật khẩu thẳng vào ứng dụng

> Công cụ hiện một mã, người dùng nhập mã đó trên trình duyệt ở thiết bị khác. Client credentials không đại diện cho người dùng nào.

## Kẻ xấu đăng ký trước bằng email nạn nhân, chưa xác minh. Nạn nhân đăng nhập Google thì nên làm gì?
- [x] Không tự gộp vào tài khoản chưa xác minh đó
- [ ] Gộp luôn vì Google đã xác minh email đó
- [ ] Gộp rồi gửi thư báo cho địa chỉ email đó
- [ ] Giữ cả mật khẩu cũ và liên kết Google mới

> Gộp vào tài khoản kẻ xấu lập sẵn nghĩa là hai người dùng chung. Phải xác minh trước, hoặc bỏ mật khẩu cũ và phiên cũ. Mật khẩu cũ là của kẻ xấu.

## Trang giả dựng y hệt trang thật và chuyển tiếp mọi thứ người dùng nhập. Yếu tố nào vẫn giữ được?
- [x] Passkey
- [ ] TOTP
- [ ] Mã gửi qua SMS
- [ ] Mật khẩu dài kèm câu hỏi bảo mật

> Chữ ký passkey gắn với tên miền thật, trang giả không xin được.

## Form quên mật khẩu hỏi "tên trường tiểu học" để cho đổi. Vì sao tệ?
- [x] Câu trả lời dễ tra hoặc đoán ra
- [ ] Người dùng hay quên câu trả lời của mình
- [ ] Câu trả lời khó băm do có dấu tiếng Việt
- [ ] Server phải lưu thêm một cột cho mỗi người

> Câu hỏi bí mật là một mật khẩu yếu. Dùng mã ngẫu nhiên gửi qua email, hạn ngắn, dùng một lần.

## Sau khi người dùng đặt lại mật khẩu vì bị chiếm tài khoản, việc nào dễ quên mà quan trọng?
- [x] Hủy mọi phiên đang mở
- [ ] Đổi địa chỉ email đăng nhập cho họ
- [ ] Băm lại mật khẩu với nhiều vòng hơn
- [ ] Xóa lịch sử đăng nhập của tài khoản

> Không hủy phiên thì kẻ xấu vẫn ở trong dù mật khẩu đã đổi.

## Token JWT bị lỡ ghi vào log. Vì sao đáng lo hơn một dòng log thường?
- [x] Ai đọc log dùng được nó tới khi hết hạn
- [ ] Nó làm lộ khóa ký của server
- [ ] Nó chứa mật khẩu đã băm của người dùng
- [ ] Nó làm file log lớn và khó tìm kiếm

> JWT là giấy thông hành: cầm nó là dùng được. Đừng ghi token vào log.

## Muốn biết "đăng xuất mọi thiết bị" hoạt động, phiên nên lưu kèm thông tin gì?
- [x] Mã người dùng để xóa hết theo người đó
- [ ] Địa chỉ IP lúc đăng nhập
- [ ] Hash của mật khẩu lúc tạo phiên đó
- [ ] Thời điểm tạo phiên

> Một câu `DELETE ... WHERE user_id = ...` là đủ.

## Một quốc gia lạ, thiết bị mới đăng nhập đúng mật khẩu. Phản ứng hợp lý?
- [x] Hỏi thêm một bước và báo cho chủ tài khoản
- [ ] Khóa vĩnh viễn tài khoản ngay lập tức
- [ ] Cho vào như thường vì mật khẩu đúng
- [ ] Buộc đổi mật khẩu trước khi vào

> Đánh giá rủi ro: mật khẩu đúng chưa đủ khi các dấu hiệu khác bất thường. Kẻ có mật khẩu cũng đổi được mật khẩu.

## `SameSite=Strict` gây phiền gì?
- [x] Bấm link từ email vào thấy như chưa đăng nhập
- [ ] Không gửi được request POST ngay trong cùng một trang
- [ ] Cookie mất mỗi khi tải lại trang
- [ ] Không dùng được cùng với HTTPS

> Strict không gửi cookie khi điều hướng từ trang khác.

## So phiên lưu ở server với JWT tự chứa, phiên hơn ở đâu?
- [x] Thu hồi có hiệu lực ngay
- [ ] Không cần kho lưu nào
- [ ] Kiểm được mà không tra cứu
- [ ] Dùng được giữa mọi tổ chức

> Đổi lại là phải tra kho ở mỗi request.

## Đăng nhập thành công nên làm gì với mã phiên cũ?
- [x] Hủy và cấp mã mới
- [ ] Giữ để khỏi mất giỏ hàng
- [ ] Ghi vào log để đối chiếu
- [ ] Gửi lại qua URL cho chắc

> Chống cố định phiên; dữ liệu giỏ hàng chuyển sang phiên mới được.

## Hai API dùng chung nơi phát token. Phân biệt token nào cho API nào bằng gì?
- [x] `aud`
- [ ] `iat`
- [ ] `kid`
- [ ] `jti`

> `aud` nói token phát cho ai nhận.

## MFA đã bật nhưng API cũ cho đăng nhập chỉ bằng mật khẩu. Kết quả?
- [x] Kẻ xấu đi vòng qua MFA
- [ ] MFA vẫn áp cho API cũ
- [ ] Chỉ quản trị viên bị ảnh hưởng
- [ ] API cũ tự ngừng hoạt động

> Độ an toàn bằng đường đăng nhập yếu nhất.

## Vì sao passkey không bị lộ hàng loạt như mật khẩu khi database bị lấy?
- [x] Server chỉ giữ khóa công khai
- [ ] Server mã hóa passkey bằng AES
- [ ] Passkey đổi sau mỗi lần đăng nhập
- [ ] Passkey không lưu ở đâu cả

> Khóa riêng nằm ở thiết bị người dùng.

## Link đăng nhập gửi qua email nên có tính chất gì?
- [x] Hạn ngắn và chỉ dùng một lần
- [ ] Dùng nhiều lần trong một tuần
- [ ] Chứa mật khẩu đã mã hóa
- [ ] Giống nhau cho mọi lần gửi

> Link lộ trong lịch sử hay chuyển tiếp thì ít giá trị.

## `redirect_uri` cho khớp theo mẫu `https://*.app.vn/*`. Rủi ro?
- [x] Một tên miền con bị chiếm lấy được mã
- [ ] Trình duyệt không hiểu được dấu sao
- [ ] PKCE bị vô hiệu hoàn toàn
- [ ] Token không còn hạn sử dụng

> So khớp chính xác từng URL đã đăng ký.
