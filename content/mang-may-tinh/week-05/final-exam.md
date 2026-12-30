---
title: Bài test cuối khóa: Mạng máy tính
---

<!-- exercise -->
Làm trong 90 phút, được dùng terminal, không tra cứu.
1. Tính: mạng, broadcast, số địa chỉ của `172.20.45.100/22`. `172.20.48.1` có cùng mạng không?
2. Ghép lỗi với nguyên nhân và lệnh xác nhận: refused, timed out, reset, no route to host, certificate verify failed.
3. Vì sao tải file 50 MB từ Mỹ chỉ đạt 6 Mbps trên đường 500 Mbps? Nêu hai nguyên nhân khả dĩ và cách phân biệt.
4. Viết cấu hình nginx (phần `upstream` và `location`) cho 2 máy, có keepalive, timeout và header chuyển tiếp. Giải thích từng dòng.
5. Pod A gọi Service B hết giờ. Liệt kê theo thứ tự những gì bạn kiểm tra.
6. Cho đoạn gói tin: `[S]`, `[S.]`, `[.]`, `[P.] length 517`, rồi `[P.] length 517` gửi lại nhiều lần cách nhau gấp đôi. Chuyện gì đang xảy ra?
7. Một công ty muốn cho nhân viên làm từ xa vào hệ thống nội bộ. So sánh mở cổng ra Internet, VPN, và proxy có xác thực kiểu zero trust.

**Phần mở rộng**

8. `dig` trả đúng IP mới nhưng ứng dụng vẫn gọi IP cũ sau một giờ. Nêu hai nguyên nhân ngoài DNS server.
9. `ping` tới máy chủ tốt nhưng tải file lớn qua VPN thì treo. Giả thuyết và cách kiểm chứng.

### Phần bổ sung

10. Người dùng báo tải báo cáo bị lỗi sau đúng 60 giây, log ứng dụng cho thấy nó chạy xong ở giây 85. Chẩn đoán và nêu hai hướng sửa.
11. Ứng dụng .NET nối database bình thường cả ngày nhưng request đầu tiên mỗi sáng bị lỗi. Nêu giả thuyết, cách xác nhận và cách sửa.
12. Cụm 3 máy sau load balancer, khoảng một phần ba request trả 502. Viết các lệnh và thứ tự để chỉ ra máy hỏng và rút nó ra.
13. Chứng chỉ mới cài chạy tốt trên trình duyệt nhưng service khác gọi vào bị lỗi xác thực. Kiểm bằng lệnh nào, sửa gì?
14. Cần chuyển database sang máy mới qua đổi DNS. Ngoài TTL, phải lo gì ở phía ứng dụng?
15. Thiết kế chuỗi timeout cho: trình duyệt, load balancer, API, một lời gọi dịch vụ ngoài có thử lại 2 lần. Cho số cụ thể và giải thích.

<!-- answer -->
Tự chấm 14 điểm, mỗi câu 2 điểm, đạt từ 10.
1. Bước nhảy 4: mạng `172.20.44.0`, broadcast `172.20.47.255`, 1.024 địa chỉ. `172.20.48.1` khác mạng.
2. Refused: không ai nghe, `ss -ltnp` trên server. Timed out: gói bị vứt, xem tường lửa, `tcpdump` hai đầu. Reset: bị cúp, log ứng dụng và proxy. No route to host: ARP thất bại hoặc bị REJECT, `ip neigh`, `ip route get`. Certificate verify failed: chuỗi hoặc CA, `openssl s_client`.
3. Cửa sổ TCP nhỏ so với tích băng thông và độ trễ, hoặc mất gói. Phân biệt bằng `ss -ti` (cwnd, retrans) hoặc đếm gửi lại trong pcap; mở nhiều kết nối song song mà tổng tăng gần tuyến tính là dấu hiệu giới hạn cửa sổ.
4. Có `proxy_http_version 1.1`, `Connection ""`, `keepalive`, `proxy_connect_timeout` ngắn, `X-Forwarded-For` và `X-Forwarded-Proto`. Giải thích được vì sao cần từng cái.
5. DNS của tên service → endpoint có trống không → pod B Ready không → `targetPort` → nghe `0.0.0.0` không → NetworkPolicy ở cả chiều ra của A lẫn chiều vào của B → gọi thẳng IP pod để tách lỗi của Service và của pod.
6. Bắt tay xong nhưng gói dữ liệu đầu tiên (517 byte, thường là ClientHello) không được xác nhận. Gói bị vứt sau bắt tay: tường lửa soi nội dung và chặn theo SNI, hoặc đường đi mất gói. Ít khả năng là MTU vì 517 byte còn nhỏ.
7. Mở cổng: nhanh, rủi ro cao nhất, mọi lỗ hổng phơi ra ngoài. VPN: tốt hơn, nhưng vào được là thấy cả mạng, trừ khi chia nhỏ. Zero trust: xác thực từng ứng dụng, có MFA và nhật ký, tốn công dựng hơn. Nêu được bối cảnh chọn (quy mô, loại ứng dụng) thì đủ điểm.

**Phần mở rộng**

8. Ứng dụng hoặc runtime tự cache địa chỉ; kết nối keep-alive trong pool vẫn mở tới IP cũ. Đặt giới hạn tuổi kết nối trong pool.
9. MTU trên đường hầm nhỏ hơn và gói lớn bị bỏ. Thử `ping` với cờ cấm phân mảnh và kích thước tăng dần, rồi hạ MTU hoặc kẹp MSS.

### Phần bổ sung: đáp án và cách chấm

10. Một proxy ở giữa (thường load balancer, mặc định 60 giây) hết giờ và trả 504; ứng dụng vẫn làm tiếp. Sửa: chuyển thành việc nền rồi báo khi xong hoặc cho tải sau; hoặc tối ưu truy vấn; tăng timeout chỉ cho đường dẫn đó là chữa tạm.
11. Kết nối rảnh qua đêm bị tường lửa hoặc NAT cắt ngầm, pool vẫn tưởng còn sống. Xác nhận bằng log lỗi và `tcpdump` thấy gói gửi đi không có trả lời hoặc nhận RST. Sửa: keepalive ngắn hơn mốc cắt, giới hạn tuổi rảnh của kết nối trong pool.
12. Xem log load balancer theo upstream và mã trạng thái; thử từng máy bằng `curl --resolve` hoặc gọi thẳng; trên máy lỗi xem tiến trình, `ss -ltnp`, log ứng dụng; gỡ máy khỏi upstream, `nginx -s reload`, xác nhận tỉ lệ 502 về 0, rồi mới tìm nguyên nhân gốc.
13. `openssl s_client -connect host:443 -servername host` để xem chuỗi; thường thiếu chứng chỉ trung gian, cài fullchain. Nếu là CA nội bộ thì cài CA vào máy hoặc container gọi. Không tắt kiểm tra.
14. Kết nối trong pool vẫn mở tới máy cũ: đặt giới hạn tuổi kết nối, có thử lại cho thao tác an toàn, chặn ghi ở máy cũ khi chuyển, giữ máy cũ theo dõi còn ai nối, chuẩn bị đường quay lui.
15. Ví dụ: dịch vụ ngoài 2 giây mỗi lần, 1 lần gọi cộng 2 lần thử lại tối đa 6 giây cộng thời gian chờ giữa các lần; API 8 giây; load balancer 10 giây; trình duyệt 12 giây. Ngoài luôn dài hơn trong, thử lại chỉ cho thao tác lặp lại được.

Mỗi câu 2 điểm, tổng phần này 12, đạt từ 9.
