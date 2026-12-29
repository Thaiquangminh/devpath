---
title: Bài test cuối khóa: Bảo mật cơ bản
---

<!-- exercise -->
Làm trong 90 phút, không tra cứu.
1. Chọn hash, HMAC, mã hóa đối xứng, chữ ký số hay Argon2id cho: mật khẩu; số căn cước cần hiển thị lại; webhook; bản cập nhật phần mềm; mã đặt lại mật khẩu trong database.
2. Vẽ luồng authorization code với PKCE và nói mỗi tham số chống điều gì.
3. So sánh phiên lưu ở server và JWT cho một ứng dụng web có 3 service phía sau.
4. Một API có `GET /api/files?path=`. Nêu ba lỗ hổng có thể có và viết cách chặn.
5. Ứng dụng React của bạn có CSP `script-src 'self' 'unsafe-inline' https://cdn.example.com`. Nhận xét và viết lại.
6. Đội dùng 1.400 gói npm. Viết chính sách cập nhật và ứng phó lỗ hổng trong nửa trang.
7. Phát hiện 2 GB dữ liệu khách bị tải ra lúc 4 giờ sáng qua một tài khoản nội bộ. Trình bày 24 giờ đầu.

**Phần mở rộng**

8. API nhận `PATCH /users/{id}` và gán thẳng mọi trường vào đối tượng. Nêu hai lỗi và sửa.
9. Đăng nhập trả lời nhanh hơn rõ khi email không tồn tại. Lộ gì và sửa thế nào?

### Phần bổ sung

10. Trang hồ sơ cho phép người dùng nhập "website cá nhân" và viết "giới thiệu" bằng Markdown. Nêu các đường XSS và cách chặn từng đường.
11. Đăng nhập Google được thêm vào hệ thống đã có tài khoản mật khẩu. Một người chiếm được tài khoản người khác bằng cách đăng ký trước. Giải thích và thiết kế lại.
12. CI triển khai bằng khóa cloud dài hạn lưu trong secret và dùng action của bên thứ ba theo nhãn. Nêu rủi ro và cách sửa.
13. Người dùng báo bị "tự đăng xuất rồi thấy đơn lạ". Nêu các giả thuyết và thứ cần xem trong log để phân biệt.
14. Cột số căn cước đã mã hóa bằng AES-GCM. Viết cách xoay khóa không dừng hệ thống.
15. Công ty muốn thêm trợ lý AI đọc hợp đồng khách gửi lên và tự gửi email trả lời. Nêu rủi ro chính và giới hạn cần đặt.

<!-- answer -->
Tự chấm 14 điểm, mỗi câu 2 điểm, đạt từ 10.
1. Argon2id; mã hóa đối xứng (AES-GCM) với khóa ở KMS; HMAC; chữ ký số; SHA-256 vì mã đã đủ ngẫu nhiên.
2. Đủ `state` (CSRF), `code_challenge` và `code_verifier` (chặn dùng code bị lấy), `nonce` (phát lại id_token), `redirect_uri` khớp chính xác, đổi code từ phía server.
3. Phiên: hủy ngay, đơn giản, cần kho chung. JWT: kiểm tra không cần gọi, không hủy được. Phương án tốt: trình duyệt dùng phiên cookie với cổng vào, cổng đổi sang JWT ngắn hạn cho service nội bộ.
4. Path traversal, IDOR (xem file của người khác), và SSRF nếu `path` nhận URL. Dùng mã file thay đường dẫn, tra database kèm điều kiện sở hữu, đường dẫn tuyệt đối phải nằm trong thư mục gốc.
5. `unsafe-inline` làm CSP gần như vô dụng; CDN chung có thể chứa thư viện cũ giúp vượt qua. Viết lại: `script-src 'self' 'nonce-…'; object-src 'none'; base-uri 'none'; frame-ancestors 'none'`, chạy chế độ báo cáo trước.
6. File khóa và `npm ci`; chờ vài ngày với bản thường; hạn vá theo mức và theo việc có bị khai thác không; người chịu trách nhiệm; giảm số gói; SBOM để tra nhanh.
7. Biên bản và phân vai → khóa tài khoản, hủy phiên, chặn đường ra → giữ nhật ký → xác định dữ liệu nào, của ai → tìm đường vào và cửa hậu → luật sư, thời hạn 72 giờ → chuẩn bị thông báo → theo dõi việc quay lại. Mất điểm nếu dọn máy trước khi giữ bằng chứng.

**Phần mở rộng**

8. Không kiểm quyền sở hữu `id` (IDOR) và cho sửa trường cấm như `role` (mass assignment). Lấy id từ phiên hoặc kiểm quyền, và nhận một DTO chỉ có trường được sửa.
9. Kẻ tấn công dò được email nào có tài khoản. Vẫn chạy hàm băm với một hash giả, trả cùng thông báo, và giới hạn tốc độ.

### Phần bổ sung: đáp án và cách chấm

Mỗi câu 2 điểm, tổng phần này 12, đạt từ 8.

10. Link: chỉ nhận `http` và `https`, chặn `javascript:` (0,5). Markdown: làm sạch HTML sau khi chuyển, theo danh sách cho phép (1). CSP dùng nonce làm lớp thứ hai (0,5).
11. Tự gộp theo email trong khi email phía mình chưa xác minh (1). Nhận diện bằng (`iss`, `sub`), chỉ liên kết khi hai phía đã xác minh hoặc người dùng đăng nhập tài khoản cũ để xác nhận, hủy phiên và mật khẩu chưa xác minh (1).
12. Khóa lộ là dùng được lâu dài, nhãn action dời được sang mã độc (1). OIDC với quyền tạm và nhỏ nhất, giới hạn theo kho và nhánh; ghim action theo mã commit (1).
13. Giả thuyết: mật khẩu bị nhồi, mã phiên bị đánh cắp, XSS, lỗi phân quyền hiện đơn người khác (1). Xem đăng nhập từ thiết bị và IP lạ, sự kiện đổi mật khẩu, IP của phiên tạo đơn, truy vấn đọc đơn theo người dùng (1).
14. Mỗi bản mã kèm `key_id`; bản ghi mới dùng khóa mới, khi đọc chọn khóa theo `key_id` (1). Chạy nền mã hóa lại theo lô, kiểm không còn dòng khóa cũ rồi mới hủy khóa (1). Dùng mã hóa phong bì thì được tính đủ điểm nếu nói rõ DEK và KEK.
15. Prompt injection trong hợp đồng, có đủ ba thứ: dữ liệu riêng, nội dung không tin cậy, gửi ra ngoài (1). Người duyệt trước khi gửi, người nhận cố định theo mã của mình, quyền đọc chỉ trong hồ sơ của khách đó, đầu ra coi là không tin cậy, có nhật ký (1).
