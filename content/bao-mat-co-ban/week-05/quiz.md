---
title: Test tuần 5: Vận hành an toàn
---

## Vì sao không ghi cả mật khẩu sai vào log?
- [x] Nó thường là mật khẩu gõ nhầm chỗ hoặc gần đúng của người dùng
- [ ] Nó làm file log phình to rất nhanh và khó tìm kiếm mỗi khi tài khoản bị dò mật khẩu
- [ ] Nó cho biết tài khoản nào đang bị khóa
- [ ] Nó đã được băm nên ghi lại cũng vô ích
> Lộ log là lộ mật khẩu thật ở nơi khác.

## Token mồi có ưu điểm gì?
- [x] Gần như không báo nhầm vì không ai có lý do chạm vào
- [ ] Nó mã hóa được dữ liệu thật đặt bên cạnh
- [ ] Nó chặn kẻ tấn công trước khi vào sâu
- [ ] Nó thay được toàn bộ các luật cảnh báo khác
> Ai dùng tới nó là đang lục lọi.

## Máy chủ nghi bị chiếm nên xử lý thế nào trước tiên?
- [x] Cách ly mạng và giữ bằng chứng
- [ ] Tắt nguồn ngay để kẻ tấn công mất quyền
- [ ] Cài lại hệ điều hành để dịch vụ lên sớm
- [ ] Xóa file lạ rồi theo dõi thêm
> Tắt máy làm mất bộ nhớ, nơi có bằng chứng quan trọng.

## Vì sao kẻ xấu vượt được MFA nhờ tiện ích trình duyệt độc?
- [x] Nó lấy cookie của phiên đã đăng nhập xong
- [ ] Nó đoán được mã TOTP từ khóa bí mật
- [ ] Nó tắt MFA trong cài đặt tài khoản
- [ ] Nó chặn thông báo xác nhận đăng nhập
> Phiên đã xác thực thì không cần MFA nữa.

## Loại lỗi nào công cụ quét tự động khó tìm nhất?
- [x] Phân quyền sai và lỗi nghiệp vụ
- [ ] SQL injection ở tham số của URL
- [ ] Thư viện phiên bản cũ có lỗ hổng
- [ ] Thiếu header bảo mật trong phản hồi
> Công cụ không biết ai nên được phép làm gì.

## Cách tốt nhất để giảm rủi ro lộ dữ liệu cá nhân?
- [x] Không thu thập thứ không cần
- [ ] Mã hóa thật mạnh mọi dữ liệu thu được
- [ ] Xin người dùng đồng ý trước khi thu mọi thứ
- [ ] Sao lưu dữ liệu ra nhiều nơi
> Thứ không có thì không lộ được.

## Ba yếu tố nào kết hợp lại khiến trợ lý AI dễ làm rò rỉ dữ liệu?
- [x] Đọc dữ liệu riêng tư, đọc nội dung không tin cậy, gửi được ra ngoài
- [ ] Mô hình lớn, system prompt dài, nhiều người dùng
- [ ] Đọc dữ liệu riêng tư, nhớ lịch sử chat, chạy trên cloud
- [ ] Gọi được công cụ, trả lời Markdown, không giới hạn tốc độ
> Bỏ một trong ba là cắt được đường rò rỉ.

## Một báo cáo lỗ hổng tốt cần gì nhất?
- [x] Các bước tái hiện rõ ràng, ảnh hưởng và cách sửa
- [ ] Điểm CVSS thật cao kèm tên nhóm lỗi
- [ ] Ảnh chụp màn hình và tên công cụ quét đã dùng
- [ ] Đoạn mã khai thác hoàn chỉnh, không cần giải thích
> Người đọc phải tái hiện được mà không cần hỏi lại.

## Một IP đăng nhập thử hơn 50 tài khoản khác nhau trong 10 phút. Luật nào đáng bật?
- [x] Chặn chậm lại theo IP và báo người trực
- [ ] Khóa cả 50 tài khoản bị thử
- [ ] Cảnh báo khi một tài khoản sai quá 5 lần
- [ ] Buộc mọi người dùng đổi mật khẩu

> Dấu hiệu nhồi hoặc rải mật khẩu. Mỗi tài khoản chỉ sai vài lần nên luật theo tài khoản không kêu.

## Audit ghi sau khi đã commit thay đổi quyền, đôi khi ghi lỗi nên mất dòng. Sửa?
- [x] Ghi audit cùng transaction với thay đổi
- [ ] Thử ghi audit lại ba lần sau khi commit
- [ ] Ghi audit trước khi mở transaction
- [ ] Ghi audit ra file log bằng tác vụ nền

> Hoặc cả hai cùng thành công, hoặc không có gì xảy ra. Ghi trước thì có dòng cho thay đổi không xảy ra.

## Trong sự cố, ai nên làm người chỉ huy?
- [x] Một người điều phối, không trực tiếp gõ lệnh
- [ ] Người giỏi nhất, vừa sửa vừa chỉ đạo
- [ ] Người phát hiện ra sự cố đầu tiên
- [ ] Lãnh đạo cao nhất, dù không theo sát

> Người chỉ huy giữ toàn cảnh, phân việc và ghi biên bản.

## Email công ty nghi bị đọc trộm trong lúc xử lý sự cố. Trao đổi ở đâu?
- [x] Kênh ngoài hệ thống đã chuẩn bị sẵn
- [ ] Kênh chat công ty đăng nhập bằng email đó
- [ ] Email công ty nhưng đặt tiêu đề mã hóa
- [ ] Ticket công khai để ai cũng theo dõi

> Kẻ xấu đọc được kế hoạch sẽ đi trước một bước.

## Biết dữ liệu bị lộ từ thứ Hai nhưng điều tra xong vào thứ Sáu. Mốc 72 giờ tính từ đâu?
- [x] Từ lúc biết, tức thứ Hai
- [ ] Từ thứ Sáu, khi đã rõ phạm vi
- [ ] Từ lúc dữ liệu bắt đầu bị lấy
- [ ] Từ lúc khách hàng đầu tiên hỏi tới

> Báo cáo có thể bổ sung sau, nhưng đồng hồ đã chạy.

## Bot AI đọc ticket của khách và gọi được API xem đơn. Quyền của API đó nên đặt theo gì?
- [x] Quyền của người đang hỏi, kiểm ở mã
- [ ] Quyền quản trị để bot trả lời được mọi câu
- [ ] Quyền ghi trong system prompt của bot
- [ ] Quyền của đội hỗ trợ cho mọi lần gọi

> Lời dặn bị vượt qua được. Kiểm quyền trong mã thì không.

## Người ngoài gửi email báo lỗ hổng một cách thiện chí. Phản ứng đúng?
- [x] Trả lời sớm, cảm ơn và xác minh
- [ ] Phớt lờ vì họ kiểm thử không xin phép
- [ ] Dọa kiện để họ không công bố
- [ ] Sửa lặng lẽ rồi không trả lời

> Đối xử tệ khiến người ta đăng công khai thay vì báo riêng.

## Gửi 100 request dùng cùng một mã giảm giá cùng lúc và được giảm nhiều lần. Sửa thế nào?
- [x] Đánh dấu đã dùng bằng cập nhật nguyên tử
- [ ] Kiểm tra mã còn dùng được rồi mới đánh dấu
- [ ] Khóa nút bấm ở giao diện sau lần đầu
- [ ] Đặt mã dài hơn để khó đoán

> Kiểm rồi mới ghi là chỗ cho race condition. Dùng `UPDATE ... WHERE used = false` hoặc ràng buộc duy nhất.

## Pentest hằng năm đạt. Sáu tháng sau thêm nhiều tính năng. Kết quả cũ nói gì?
- [x] Chỉ đúng với hệ thống ở thời điểm thử
- [ ] Vẫn đúng tới đợt pentest kế tiếp
- [ ] Đúng cho mọi tính năng dùng chung framework
- [ ] Chứng minh đội viết mã an toàn

> Pentest là ảnh chụp một thời điểm, cần kết hợp kiểm tra liên tục.

## Báo cáo cho giám đốc nên mở đầu bằng gì?
- [x] Rủi ro kinh doanh và việc cần quyết
- [ ] Danh sách đầy đủ lỗ hổng theo điểm CVSS
- [ ] Giải thích kỹ thuật tấn công đã dùng
- [ ] Tên công cụ và thời gian đã kiểm thử

> Lãnh đạo cần biết mất gì, tốn bao nhiêu, làm khi nào.

## Phát hiện admin mới được tạo lúc 3 giờ sáng không rõ ai làm. Trước tiên?
- [x] Mở biên bản, khóa tài khoản và giữ log
- [ ] Xóa ngay tài khoản đó và coi như xong
- [ ] Đợi giờ làm việc để hỏi từng người
- [ ] Khôi phục database về hôm qua

> Khóa giữ được bằng chứng; xóa thì mất dấu.

## Không thể biết dữ liệu có bị đọc hay không vì không ghi log truy cập. Bài học cho "chuẩn bị"?
- [x] Ghi truy cập dữ liệu nhạy cảm từ trước
- [ ] Mã hóa thêm cả ổ đĩa của database
- [ ] Giữ log lỗi ứng dụng lâu hơn một năm
- [ ] Viết sẵn thư thông báo mẫu cho khách

> Log chỉ giúp nếu đã bật trước khi cần.

## Log ghi nguyên header `Authorization`. Hậu quả?
- [x] Ai đọc log cũng mạo danh được
- [ ] Log quá dài nên bị cắt mất dòng
- [ ] Token tự hết hạn sớm
- [ ] Chỉ lộ tên người dùng

> Che hoặc bỏ header trước khi ghi.

## Dấu hiệu nào đáng cảnh báo nhất?
- [x] Đăng nhập đúng sau hàng trăm lần sai
- [ ] Một người gõ sai một lần
- [ ] Một người đăng xuất rồi vào lại ngay
- [ ] Trang 404 do gõ nhầm địa chỉ

> Gợi ý đã đoán trúng mật khẩu.

## Diễn tập sự cố trên giấy giúp gì?
- [x] Lộ chỗ thiếu người, thiếu quyền, thiếu log
- [ ] Tự động vá được hết các lỗ hổng trong mã nguồn
- [ ] Thay cho sao lưu thật
- [ ] Giảm số cảnh báo sai

> Rẻ hơn nhiều so với phát hiện lúc đang cháy.

## Thu thập ít dữ liệu cá nhân hơn có lợi gì khi bị lộ?
- [x] Ít thứ bị mất hơn
- [ ] Không bị tấn công nữa
- [ ] Khỏi phải mã hóa
- [ ] Không cần ghi log

> Dữ liệu không có thì không lộ được.

## Prompt injection qua nội dung trang web mà trợ lý đọc. Coi nội dung đó là gì?
- [x] Dữ liệu không tin cậy, không phải lệnh
- [ ] Lệnh hợp lệ từ người dùng
- [ ] Cấu hình hệ thống
- [ ] Lệnh an toàn, miễn là trang dùng HTTPS

> Quyền hành động phải giới hạn ngoài mô hình.

## Giới hạn số lần dùng mã giảm giá nên đảm bảo ở đâu?
- [x] Ràng buộc nguyên tử trong database
- [ ] Kiểm tra ở giao diện
- [ ] Đọc số lần rồi mới ghi
- [ ] Biến đếm nằm trong RAM của một máy

> Kiểm rồi ghi riêng sẽ bị race condition.

## Người báo lỗ hổng muốn được phản hồi. Nên?
- [x] Xác nhận đã nhận và hẹn thời gian
- [ ] Im lặng cho tới khi đã sửa xong
- [ ] Đe dọa kiện ngay
- [ ] Đăng công khai tên họ

> Phản hồi sớm giữ thiện chí và tránh công bố vội.

## Sau sự cố, bản tổng kết nên dẫn tới gì?
- [x] Việc cụ thể có người nhận và hạn
- [ ] Lời nhắc cả đội "cẩn thận hơn"
- [ ] Danh sách người có lỗi
- [ ] Một tài liệu cất đi

> Không có hành động thì sự cố lặp lại.
