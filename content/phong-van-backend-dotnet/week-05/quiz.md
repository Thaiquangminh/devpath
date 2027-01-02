---
title: Test tuần 5: Phỏng vấn thiết kế hệ thống
---

## Việc đầu tiên nên làm trong buổi thiết kế hệ thống là gì?
- [x] Làm rõ chức năng, quy mô và ràng buộc
- [ ] Vẽ sơ đồ tổng thể rồi điều chỉnh dần
- [ ] Ước lượng QPS, dung lượng và băng thông
- [ ] Xác định các bảng dữ liệu và API chính
> Thiết kế đúng cho sai bài toán vẫn là sai. Ước lượng cũng phải có quy mô đã làm rõ mới tính được.

## 10 triệu request mỗi ngày tương đương trung bình khoảng bao nhiêu mỗi giây?
- [x] Khoảng 100
- [ ] Khoảng 1.000
- [ ] Khoảng 10
- [ ] Khoảng 400
> 10 triệu chia cho gần 100.000 giây; nhớ nhân thêm hệ số đỉnh.

## Dịch vụ rút gọn liên kết cần đếm mọi lượt bấm. Nên dùng mã chuyển hướng nào?
- [x] 302, vì trình duyệt mặc định không nhớ vĩnh viễn
- [ ] 301, vì công cụ tìm kiếm chuyển điểm sang trang đích
- [ ] 308, vì giữ nguyên phương thức của request gốc
- [ ] 304, vì trình duyệt sẽ hỏi lại server mỗi lần bấm
> 301 và 308 được cache lâu dài nên các lần sau không đi qua server, không đếm được.

## Fan-out khi ghi gặp khó nhất với trường hợp nào?
- [x] Người đăng có hàng triệu người theo dõi
- [ ] Người đọc theo dõi hàng nghìn tài khoản
- [ ] Người đọc mở bảng tin rất nhiều lần mỗi ngày
- [ ] Nhiều người cùng đăng bài trong một phút
> Mỗi bài phải ghi vào từng bảng tin. Đọc nhiều hay theo dõi nhiều lại là chỗ cách này có lợi. Người nổi tiếng thì lấy bài khi đọc.

## Vì sao bảng tin nên phân trang bằng con trỏ?
- [x] Bài mới chen vào đầu làm offset lệch và gây lặp bài
- [ ] Con trỏ giúp nhảy thẳng tới trang bất kỳ mà vẫn nhanh
- [ ] Offset buộc database đọc lại nội dung mọi bài từ đĩa
- [ ] Con trỏ giữ bản chụp dữ liệu nên bài mới không lọt vào
> Con trỏ gắn với bài cuối cùng đã xem nên ổn định. Đổi lại, nó không nhảy trang được, và cũng không giữ bản chụp nào.

## Ba tầng service, mỗi tầng gọi tối đa 3 lần. Một request gốc có thể thành bao nhiêu ở tầng cuối?
- [x] 27
- [ ] 9
- [ ] 12
- [ ] 81
> 3 × 3 × 3. 9 là cộng hoặc tính thiếu một tầng. Chỉ nên thử lại ở một tầng.

## Trong saga, khi một bước giữa chừng thất bại thì làm gì?
- [x] Chạy hành động bù trừ cho các bước đã hoàn thành
- [ ] Rollback transaction chung bao các service
- [ ] Thử lại bước lỗi cho tới khi thành công
- [ ] Đánh dấu đơn lỗi và giữ nguyên các bước đã xong
> Mỗi bước đã commit cục bộ nên phải bù trừ tường minh. Transaction chung là two-phase commit, không phải saga.

## Vì sao nên theo dõi p99 thay vì chỉ trung bình?
- [x] Trung bình che giấu nhóm người dùng gặp phản hồi rất chậm
- [ ] Trung bình bị một request rất chậm kéo lệch hẳn đi
- [ ] p99 cho biết thời gian của request chậm nhất
- [ ] p99 ổn định hơn trung bình khi ít số liệu
> Một ít request rất chậm hầu như không làm đổi trung bình. p99 không phải là chậm nhất, và cần nhiều số liệu mới ổn định.

## Đầu bài thiết kế, ngoài chức năng cần nêu thêm điều gì?
- [x] Phần không làm trong buổi này
- [ ] Công nghệ dự định dùng
- [ ] Lịch triển khai từng phần
- [ ] Các mẫu thiết kế sẽ áp dụng
> Chốt phạm vi để dành thời gian cho phần chính. Công nghệ chọn sau khi đã rõ yêu cầu.

## Ghi 500.000 ảnh mỗi ngày, mỗi ảnh 500 KB. Dung lượng mỗi ngày?
- [x] 250 GB
- [ ] 25 GB
- [ ] 2,5 TB
- [ ] 500 GB
> 500.000 × 500 KB = 250 triệu KB = 250 GB.

## Hai bản sao độc lập, mỗi bản 99%. Độ sẵn sàng khi chỉ cần một?
- [x] 99,99%
- [ ] 98,01%
- [ ] 99%
- [ ] 99,5%
> Nhân xác suất hỏng: 0,01 × 0,01. 98,01% là khi cần cả hai.

## Nói đánh đổi thế nào cho thuyết phục?
- [x] Chọn gì, vì yêu cầu nào, giá ra sao
- [ ] So sánh ưu nhược của mọi phương án
- [ ] Chọn thứ phổ biến, vì nhiều công ty dùng
- [ ] Chọn gì, rồi nói cách mở rộng sau này
> Gắn lựa chọn với yêu cầu và nói thẳng cái giá. Liệt kê đủ ưu nhược mà không chọn thì chưa trả lời.

## Dịch vụ link ngắn: đọc 4.000 và ghi 40 mỗi giây. Ưu tiên tối ưu?
- [x] Đường đọc bằng cache
- [ ] Đường ghi bằng hàng đợi
- [ ] Phân mảnh theo mã ngắn
- [ ] Index phụ cho địa chỉ gốc
> Đọc gấp 100 lần ghi, mà 40 lượt ghi mỗi giây thì một máy thừa sức.

## Database sập, chuyển hướng link đã cache ra sao?
- [x] Vẫn chạy được từ cache
- [ ] Trả 503 cho tới khi database về
- [ ] Chạy, nhưng phải tắt TTL
- [ ] Trả 404 vì không kiểm tra được
> Đường đọc trúng cache không chạm tới database. Tạo mới và mã chưa cache thì tạm dừng.

## Liên kết hết hạn lúc 10:00, cache TTL một giờ đặt lúc 9:50. Rủi ro?
- [x] Vẫn chuyển hướng sau khi hết hạn
- [ ] Cache trượt đúng lúc hết hạn
- [ ] Liên kết ngừng chạy lúc 10:50
- [ ] Database trả hạn cũ cho cache
> Bản cache sống tới 10:50, nên từ 10:00 tới lúc đó liên kết đáng ra phải chết vẫn chạy. TTL không nên dài hơn hạn.

## Bảng tin trong Redis nên lưu gì cho mỗi người?
- [x] Danh sách id bài
- [ ] Nội dung 500 bài mới nhất
- [ ] Danh sách người đang theo dõi
- [ ] Con trỏ tới bài đã đọc
> Nội dung lấy theo lô từ cache riêng, nên sửa hay xóa bài chỉ làm ở một nơi.

## Đẩy bài cho N người theo dõi tốn chừng nào?
- [x] N lượt ghi
- [ ] Một lượt ghi, N lượt đọc
- [ ] log N lượt ghi
- [ ] N lượt đọc khi đăng
> Fan-out khi ghi. Một lượt ghi rồi đọc sau là cách kéo.

## Giao diện nên báo gì khi đơn còn chạy qua nhiều service?
- [x] "Đơn đang xử lý"
- [ ] "Đặt hàng thành công"
- [ ] "Vui lòng thử lại sau"
- [ ] "Đang chờ thanh toán"
> Nói thật về nhất quán cuối cùng. Báo thành công sớm thì phải rút lời nếu một bước sau hỏng; bảo thử lại thì dễ thành hai đơn.

## Ba tín hiệu quan sát hệ thống thường nêu là?
- [x] Log, metric, trace
- [ ] Độ trễ, lưu lượng, lỗi
- [ ] Log, cảnh báo, dashboard
- [ ] Metric, health check, SLO
> Trace nối qua các service. Độ trễ, lưu lượng, lỗi (và độ bão hòa) là các chỉ số nên đo, không phải loại tín hiệu.

## Canary khác rolling ở điểm chính nào?
- [x] Cho ít người dùng thử trước rồi đánh giá
- [ ] Dựng môi trường mới đầy đủ rồi chuyển hết sang
- [ ] Thay từng máy một cho tới khi hết bản cũ
- [ ] Bật tính năng bằng cờ sau khi đã triển khai
> Giới hạn ảnh hưởng và có bước đánh giá trước khi đi tiếp. Thay từng máy là rolling, dựng đủ hai môi trường là blue-green.

## Dịch vụ cam kết 99,9% nhưng phụ thuộc cứng vào API ngoài chỉ đạt 99%. Nhận xét đúng?
- [x] Không đạt được nếu thiếu phương án dự phòng
- [ ] Vẫn đạt, vì API ngoài không tính vào mình
- [ ] Đạt được nếu thêm máy ứng dụng của mình
- [ ] Đạt được nếu tăng timeout khi gọi API đó
> Phụ thuộc nối tiếp kéo mức chung xuống dưới 99%. Cần cache, hàng đợi hoặc nhà cung cấp thứ hai để API đó hỏng mà mình vẫn chạy.

## Lưu ảnh người dùng ở đâu khi mỗi ngày thêm 250 GB?
- [x] Object storage, database chỉ giữ đường dẫn
- [ ] Cột `bytea` trong bảng bài viết chính
- [ ] Ổ đĩa của máy ứng dụng nhận tệp tải lên
- [ ] Redis, để đọc ảnh nhanh nhất có thể
> Database phình ra thì sao lưu rất chậm. Ổ đĩa của một máy thì máy khác không thấy và mất khi thay máy.

## Bộ đếm lượt bấm gộp trong RAM, ghi database mỗi 5 giây. Máy sập thì mất gì?
- [x] Nhiều nhất vài giây lượt bấm chưa ghi
- [ ] Toàn bộ lượt bấm từ đầu ngày
- [ ] Không mất gì, vì RAM được chép ra đĩa
- [ ] Các liên kết tạo trong 5 giây đó
> Thống kê thường chấp nhận được sai số này. Nếu tính tiền theo lượt bấm thì cần hàng đợi bền.

## Vì sao trung bình độ trễ 80 ms có thể che một sự cố?
- [x] Vài phần trăm rất chậm bị số đông kéo xuống
- [ ] Trung bình chỉ tính các request bị lỗi
- [ ] Trung bình luôn bằng phân vị p99
- [ ] Trung bình bỏ qua request nhanh nhất
> 98 request 20 ms và 2 request 3 giây cho trung bình khoảng 80 ms. Nhìn p99 mới thấy nhóm người đang khổ.

## Mỗi máy ứng dụng tự giới hạn 100 request/phút cho một người, có 5 máy sau load balancer. Giới hạn thật là?
- [x] Có thể tới 500 mỗi phút
- [ ] Đúng 100 mỗi phút
- [ ] Khoảng 20 mỗi phút
- [ ] Không có giới hạn nào
> Mỗi máy đếm riêng nên cộng lại gấp năm. Muốn đúng thì đếm ở nơi chung như Redis, hoặc ở gateway.

## Saga chạy bước bù trừ "hoàn tiền" thì lỗi mạng. Bước này phải có đặc điểm gì?
- [x] Chạy lại nhiều lần vẫn an toàn
- [ ] Chỉ được chạy đúng một lần duy nhất
- [ ] Nằm trong cùng transaction với kho
- [ ] Tự bỏ qua sau lần lỗi đầu tiên
> Bù trừ phải được thử lại tới khi xong nên cần idempotent. Quá nhiều lần không được thì báo người xử lý.

## Bản mới xóa cột `phone`, đang triển khai rolling. Chạy migration xóa cột **trước** thì sao?
- [x] Các máy còn chạy bản cũ sẽ lỗi
- [ ] Các máy chạy bản mới sẽ lỗi
- [ ] Không ảnh hưởng, vì cột đã bỏ
- [ ] PostgreSQL chặn vì cột đang dùng
> Bản cũ vẫn đọc cột đó. Trước hết phát hành bản không dùng cột, chạy ổn rồi mới xóa ở lần sau.

## Người phỏng vấn nói: "Giờ tải tăng 100 lần." Bước phản ứng đầu tiên hợp lý?
- [x] Chỉ ra thành phần nào nghẽn trước
- [ ] Thay toàn bộ bằng microservices
- [ ] Nhân mọi thành phần lên 100 lần
- [ ] Đổi sang ngôn ngữ chạy nhanh hơn
> Tính lại vài con số để tìm chỗ nghẽn, sửa chỗ đó rồi tìm chỗ kế tiếp. Không phải phần nào cũng cần lớn lên như nhau.
