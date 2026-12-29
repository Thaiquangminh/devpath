---
title: Bài test lớn: thiết kế và bắt lỗi mạng
---

<!-- exercise -->
Thời gian 90 phút. Viết câu trả lời, vẽ sơ đồ khi cần.
1. Thiết kế mạng cho CatHub trên một VPC: 2 AZ, load balancer, ứng dụng chạy container (tối đa 400 pod, mỗi pod một IP), PostgreSQL, Redis, gọi ra một cổng thanh toán. Nêu CIDR từng subnet, bảng định tuyến và luật tường lửa.
2. Người dùng báo "web chậm". Bạn chỉ có `curl`, `dig`, `mtr`. Viết các lệnh theo thứ tự và cách kết luận từ mỗi kết quả.
3. Giải thích toàn bộ gói tin từ lúc gõ `https://cathub.vn/cats` tới byte HTML đầu tiên, có đếm RTT, cho hai trường hợp: lần đầu và lần thứ hai sau 10 giây.
4. Ứng dụng gọi API đối tác qua NAT Gateway. Giờ cao điểm lỗi `Cannot assign requested address` hoặc hết giờ khi mở kết nối. Chẩn đoán và sửa.
5. Bạn phải chuyển `api.cathub.vn` sang nhà cung cấp khác, không gián đoạn. Viết kế hoạch theo giờ.

**Phần mở rộng**

6. Sau khi thêm VPN về văn phòng, một số máy văn phòng không vào được ứng dụng trong VPC `10.0.0.0/16`. Văn phòng dùng `10.0.0.0/24`. Giải thích và nêu hai cách xử lý.
7. Trang tải ảnh lớn lên bị lỗi `413` ở một số người, `504` ở người khác. Phân biệt hai lỗi và nơi sửa.

### Phần bổ sung

8. Load balancer dùng least connections, một trong bốn máy bắt đầu trả 500 trong vài ms và tỉ lệ lỗi của cả hệ thống vọt lên quá nửa. Giải thích và nêu cách phòng.
9. Một service gRPC có 6 bản sao sau load balancer L4 nhưng CPU chỉ cao ở hai máy. Vì sao, và sửa thế nào?
10. Sau khi áp NetworkPolicy chỉ cho API gọi database cổng 5432, API báo không phân giải được tên. Chuyện gì xảy ra, sửa gì?
11. Trang đặt hàng ở Việt Nam, máy chủ ở Virginia (RTT 230 ms) tải lần đầu mất 3 giây trong khi máy chủ xử lý 40 ms. Nêu ba cách giảm, xếp theo hiệu quả.
12. Phát hành trên Kubernetes lần nào cũng có một ít 502 trong vài giây. Mô tả trình tự rút pod đúng.
13. Hóa đơn cloud tăng mạnh ở mục truyền dữ liệu. Nêu ba nguồn chi phí mạng cần kiểm và cách giảm từng nguồn.

<!-- answer -->
Tự chấm 20 điểm, mỗi câu 4 điểm, đạt từ 14.
1. Ứng dụng: ít nhất /23 mỗi AZ, tốt hơn /22 (400 pod có thể dồn về một AZ khi AZ kia hỏng, cộng thêm lúc phát hành). Công khai /26 trở lên cho load balancer và NAT. Dữ liệu /26, không có đường ra Internet. Mỗi AZ một NAT. Luật tham chiếu theo security group. Không chồng dải với mạng khác.
2. `dig` (DNS nhanh, đúng IP không) → `curl -w` tách giai đoạn → nếu `connect` lâu thì `mtr`; nếu `appconnect` lâu thì TLS; nếu `starttransfer` lâu thì server; nếu `total` lâu thì kích thước hoặc băng thông. So từ hai mạng khác nhau.
3. Lần đầu: DNS, 1 RTT TCP, 1 RTT TLS 1.3, 1 RTT request, tức 3 RTT cộng DNS và thời gian server. Lần hai: DNS còn cache, kết nối còn mở, chỉ 1 RTT; nếu có `Cache-Control` còn hiệu lực thì 0. Có nêu ARP và gateway thì cộng điểm.
4. Cạn cổng nguồn do mở kết nối mới liên tục. Kiểm tra số `TIME_WAIT` (`ss -s`) và chỉ số `ErrorPortAllocation` của NAT Gateway. Sửa: dùng lại kết nối (`IHttpClientFactory`), bật keepalive, HTTP/2; thêm IP cho NAT Gateway là tạm.
5. Có: hạ TTL trước ít nhất một TTL cũ, kiểm tra bằng `--resolve`, chứng chỉ sẵn ở nơi mới, chạy song song, đồng bộ dữ liệu, tiêu chí và cách quay lui, giữ nơi cũ nhiều ngày, theo dõi lưu lượng còn sót.

**Phần mở rộng**

6. Hai dải chồng nhau nên bảng định tuyến chọn sai đường. Đánh lại dải một bên, hoặc NAT dải văn phòng qua một dải không trùng khi đi qua VPN.
7. `413`: thân request vượt giới hạn của proxy hoặc ứng dụng (ví dụ `client_max_body_size`). `504`: proxy chờ phía sau quá lâu. Tốt nhất là cho tải thẳng lên kho đối tượng bằng URL ký sẵn.

### Phần bổ sung: đáp án và cách chấm

8. Máy lỗi trả về rất nhanh nên luôn ít kết nối nhất và hút request. Phòng: loại máy theo tỉ lệ lỗi (outlier detection), health check đúng khả năng phục vụ, cảnh báo theo từng máy.
9. gRPC dùng HTTP/2 với một kết nối dài, L4 chia theo kết nối nên request dồn vào máy giữ kết nối. Dùng load balancer L7, hoặc cân tải ở client (headless Service), hoặc đặt tuổi tối đa cho kết nối.
10. Policy khiến pod chặn hết chiều ra ngoài phần được phép, gồm cả DNS. Mở thêm egress cổng 53 cả UDP và TCP tới DNS của cụm.
11. Bớt vòng đi về (dùng lại kết nối, TLS 1.3, bỏ chuyển hướng, gộp request); đặt CDN hoặc máy gần người dùng; bớt byte (nén, ảnh nhẹ, chia JS). Đo trước và sau bằng phân vị ở người dùng thật.
12. Pod thôi Ready hoặc bị gỡ khỏi endpoint, ngừng nhận request mới, `preStop` chờ 5–10 giây cho luật mạng cập nhật, xử lý nốt request dở, rồi mới tắt trong thời gian ân hạn.
13. Ra Internet: CDN, nén. Giữa các AZ: đặt các bên nói chuyện nhiều cùng AZ, vẫn giữ dự phòng. Qua NAT Gateway: VPC endpoint cho S3 và dịch vụ khác.

Mỗi câu 4 điểm, tổng phần này 24, đạt từ 17.
