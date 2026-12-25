---
title: Test tuần 5: Vận hành an toàn
---

## Vì sao không ghi cả mật khẩu sai vào log?
- [x] Nó thường là mật khẩu gõ nhầm chỗ hoặc gần đúng của người dùng
- [ ] Vì tốn dung lượng
- [ ] Vì log không hỗ trợ ký tự đặc biệt
- [ ] Vì mật khẩu sai không có ý nghĩa
> Lộ log là lộ mật khẩu thật ở nơi khác.

## Token mồi có ưu điểm gì?
- [x] Gần như không báo nhầm vì không ai có lý do chạm vào
- [ ] Chặn được kẻ tấn công
- [ ] Thay được MFA
- [ ] Mã hóa dữ liệu nội bộ
> Ai dùng tới nó là đang lục lọi.

## Máy chủ nghi bị chiếm nên xử lý thế nào trước tiên?
- [x] Cách ly mạng và giữ bằng chứng
- [ ] Tắt nguồn ngay
- [ ] Chạy phần mềm dọn dẹp rồi dùng tiếp
- [ ] Khởi động lại
> Tắt máy làm mất bộ nhớ, nơi có bằng chứng quan trọng.

## Vì sao kẻ xấu vượt được MFA nhờ tiện ích trình duyệt độc?
- [x] Nó lấy cookie của phiên đã đăng nhập xong
- [ ] Nó đoán được mã TOTP
- [ ] Nó tắt MFA trên server
- [ ] Nó giải mã HTTPS
> Phiên đã xác thực thì không cần MFA nữa.

## Loại lỗi nào công cụ quét tự động khó tìm nhất?
- [x] Phân quyền sai và lỗi nghiệp vụ
- [ ] Thư viện có lỗ hổng đã biết
- [ ] Thiếu header bảo mật
- [ ] Bí mật trong mã nguồn
> Công cụ không biết ai nên được phép làm gì.

## Cách tốt nhất để giảm rủi ro lộ dữ liệu cá nhân?
- [x] Không thu thập thứ không cần
- [ ] Hash mọi trường
- [ ] Lưu ở nhiều nơi
- [ ] Chép sang môi trường thử để kiểm tra
> Thứ không có thì không lộ được.

## Ba yếu tố nào kết hợp lại khiến trợ lý AI dễ làm rò rỉ dữ liệu?
- [x] Đọc dữ liệu riêng tư, đọc nội dung không tin cậy, gửi được ra ngoài
- [ ] Mô hình lớn, prompt dài, trả lời chậm
- [ ] Dùng nhiều token, có bộ nhớ, có giọng nói
- [ ] Có giao diện web, có đăng nhập, có log
> Bỏ một trong ba là cắt được đường rò rỉ.

## Một báo cáo lỗ hổng tốt cần gì nhất?
- [x] Các bước tái hiện rõ ràng, ảnh hưởng và cách sửa
- [ ] Tên lỗ hổng bằng tiếng Anh
- [ ] Điểm CVSS càng cao càng tốt
- [ ] Ảnh chụp công cụ quét
> Người đọc phải tái hiện được mà không cần hỏi lại.
