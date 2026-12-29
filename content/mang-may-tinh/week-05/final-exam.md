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
