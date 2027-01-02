---
title: Test tuần 5: NoSQL và chọn đúng kho dữ liệu
---

## Vì sao không dùng KEYS * trên Redis production?
- [x] Redis chạy lệnh bằng một luồng nên mọi khách phải chờ
- [ ] Kết quả quá lớn nên bị cắt bớt khi trả về
- [ ] Lệnh này làm mới TTL của mọi khóa
- [ ] Lệnh này chỉ thấy khóa của database số 0
> Dùng SCAN để duyệt từng phần. Kết quả vẫn đủ, chính vì đủ nên chạy rất lâu.

## Khóa cache nóng hết hạn và hàng nghìn request cùng tính lại gọi là gì?
- [x] Dồn cục (stampede)
- [ ] Xuyên thủng (penetration)
- [ ] Tuyết lở (avalanche)
- [ ] Đẩy khóa (eviction)
> Chỉ cho một request tính, số còn lại dùng bản cũ. Penetration là hỏi khóa không tồn tại; avalanche là nhiều khóa cùng hết hạn.

## Khi nào nên nhúng thay vì tham chiếu trong MongoDB?
- [x] Luôn đọc cùng nhau và số lượng có chặn trên
- [ ] Dữ liệu con được nhiều cha dùng chung
- [ ] Dữ liệu con tăng mãi theo thời gian
- [ ] Dữ liệu con thường được sửa riêng
> Mảng tăng mãi là lỗi thiết kế phổ biến nhất. Dùng chung nhiều nơi thì tham chiếu, nếu không phải sửa nhiều bản.

## Thứ tự cột trong index theo quy tắc ESR?
- [x] So sánh bằng, sắp xếp, khoảng
- [ ] So sánh bằng, khoảng, sắp xếp
- [ ] Sắp xếp, so sánh bằng, khoảng
- [ ] Khoảng, sắp xếp, so sánh bằng
> Nhờ vậy không phải sắp xếp trong RAM. Đặt khoảng trước sắp xếp thì kết quả không còn đúng thứ tự cần.

## Vì sao LSM-tree ghi nhanh?
- [x] Chỉ ghi tuần tự các file không sửa lại
- [ ] Giữ mọi dữ liệu trong RAM
- [ ] Sửa trực tiếp vào trang có sẵn
- [ ] Không cần ghi nhật ký trước
> Đổi lại phải gộp file và đọc nhiều nơi hơn. Dữ liệu mới nằm ở memtable trong RAM một lúc, nhưng vẫn có nhật ký và được đẩy xuống file.

## N bằng 3 thì cặp ghi, đọc nào đảm bảo đọc thấy lần ghi mới nhất?
- [x] Ghi 2, đọc 2
- [ ] Ghi 1, đọc 2
- [ ] Ghi 2, đọc 1
- [ ] Ghi 1, đọc 1
> Cần R + W lớn hơn N. Tổng bằng 3 thì hai nhóm máy vẫn có thể không giao nhau.

## Đồng bộ PostgreSQL sang Elasticsearch thế nào cho không lệch?
- [x] Outbox hoặc CDC từ một nguồn sự thật
- [ ] Ghi cả hai trong mã, lỗi thì thử lại
- [ ] Ghi Elasticsearch trước, PostgreSQL sau
- [ ] Trigger gọi HTTP sang Elasticsearch
> Ghi hai nơi từ ứng dụng sớm muộn cũng lệch. Thử lại trong mã mất dấu khi tiến trình tắt; trigger gọi HTTP kéo lỗi mạng vào transaction.

## Câu hỏi đầu tiên khi định thêm một loại database mới?
- [x] Hệ hiện tại có làm được không, dựa trên số đo
- [ ] Kho nào có benchmark cao nhất cho loại dữ liệu này
- [ ] Các công ty cùng quy mô đang dùng kho nào
- [ ] Bao lâu thì đội học xong hệ mới
> Mỗi hệ thống thêm vào là gánh nặng vận hành nhiều năm. Thời gian học là chi phí cần tính, nhưng chỉ sau khi biết có cần hay không.

## Bảng xếp hạng điểm cập nhật liên tục. Cấu trúc Redis?
- [x] Sorted Set
- [ ] List
- [ ] Hash
- [ ] Stream
> Tự sắp theo điểm. Hash tra điểm một người nhanh nhưng không có thứ tự.

## Giỏ phiên đăng nhập không được mất khi đầy bộ nhớ. Chính sách?
- [x] `noeviction` và cảnh báo sớm
- [ ] `allkeys-lru` và tăng TTL
- [ ] `volatile-lru` có TTL cho phiên
- [ ] `allkeys-lfu` và thêm RAM
> Đẩy phiên ra là đăng xuất người dùng. `volatile-lru` đẩy đúng những khóa có TTL, tức là các phiên.

## Sau khi sửa database, với cache nên làm gì?
- [x] Xóa khóa
- [ ] Ghi giá trị mới
- [ ] Giảm TTL của khóa
- [ ] Chờ khóa hết hạn
> Ghi đè dễ sai thứ tự khi đồng thời. Hai người ghi đè cùng lúc thì giá trị cũ có thể vào sau.

## Khóa phân tán nhả sao cho đúng?
- [x] Chỉ xóa khi mã là của mình
- [ ] Xóa khóa khi xong việc
- [ ] Để khóa tự hết hạn
- [ ] Đặt lại TTL về 0 giây
> Tránh xóa khóa của người khác. Xong việc mà khóa đã hết hạn thì xóa là xóa của người khác.

## `KEYS *` trên Redis production gây gì?
- [x] Chặn luồng duy nhất
- [ ] Xóa các khóa đã hết hạn
- [ ] Làm đầy bộ nhớ replica
- [ ] Tắt ghi AOF tạm thời
> Dùng `SCAN` thay thế. Trong lúc nó chạy, mọi lệnh khác phải xếp hàng.

## Thao tác ghi một tài liệu MongoDB có nguyên tử không?
- [x] Có, kể cả nhiều trường lồng
- [ ] Có, nhưng chỉ khi sửa một trường
- [ ] Không, trừ khi bọc transaction
- [ ] Không, trừ khi `majority`
> Thiết kế tốt dựa vào đó. `majority` nói về số máy đã ghi, không nói về tính nguyên tử.

## `$match` nên đặt đâu trong pipeline?
- [x] Đầu pipeline
- [ ] Cuối pipeline
- [ ] Ngay sau `$group`
- [ ] Ngay sau `$lookup`
> Để dùng index và giảm dữ liệu sớm. Lọc sau `$lookup` thì đã nối xong cả những tài liệu sẽ bị bỏ.

## Ghi cực lớn, nhiều vùng, truy vấn biết trước theo khóa. Kho hợp?
- [x] Cột rộng như Cassandra
- [ ] Quan hệ như PostgreSQL
- [ ] Tìm kiếm như Elasticsearch
- [ ] Phân tích như ClickHouse
> Đổi lại mất truy vấn tùy ý. ClickHouse ghi lô rất nhanh nhưng dành cho quét tổng hợp, không cho tra theo khóa.

## CAP buộc chọn khi nào?
- [x] Khi mạng bị chia cắt
- [ ] Khi thiết kế hệ thống
- [ ] Khi tải vượt giới hạn
- [ ] Khi thêm bản sao mới
> Bình thường là đánh đổi độ trễ. Chọn sẵn lúc thiết kế, nhưng cái giá chỉ phải trả khi có chia cắt.

## Mặc định nên bắt đầu với kho nào cho sản phẩm mới?
- [x] PostgreSQL
- [ ] MongoDB
- [ ] Cassandra
- [ ] Redis
> Thêm kho khác khi có lý do đo được. Lược đồ còn thay đổi thì PostgreSQL vẫn có `jsonb` cho phần linh hoạt.

## Chọn kho mới cho một nhu cầu cần tính gì trước?
- [x] Dung lượng và lượt ghi mỗi giây
- [ ] Giá bản quyền và hỗ trợ
- [ ] Số sao trên GitHub
- [ ] Phiên bản mới nhất là bao nhiêu
> Con số quyết định nhu cầu thật. Chi phí cũng quan trọng, nhưng phải biết khối lượng mới tính ra được.

## Bloom filter trong LSM giúp gì?
- [x] Bỏ qua file chắc chắn không có khóa
- [ ] Tìm nhanh khóa theo khoảng
- [ ] Gộp các file nhanh hơn
- [ ] Nén dữ liệu trong file
> Đọc ít file hơn. Nó chỉ trả lời “chắc chắn không” hoặc “có thể có” cho từng khóa, nên không giúp tìm khoảng.

## Cache trúng 99%, database nhận 100 truy vấn/giây. Tỉ lệ trúng tụt còn 90% thì database nhận bao nhiêu?
- [x] 1.000 truy vấn/giây
- [ ] 109 truy vấn/giây
- [ ] 190 truy vấn/giây
- [ ] 900 truy vấn/giây
> Tổng là 10.000 mỗi giây; trượt từ 1% lên 10% là gấp 10. Giảm 9 điểm phần trăm nghe nhỏ nhưng có thể làm sập database.

## Khóa Redis hạn 30 giây, việc chạy 45 giây rồi `DEL` khóa. Ngoài việc hai bên cùng chạy, còn lỗi gì?
- [x] Xóa nhầm khóa của người đang giữ
- [ ] `DEL` lỗi vì khóa đã hết hạn
- [ ] Khóa mới được gia hạn thêm 30 giây
- [ ] Redis chặn mọi lần lấy khóa sau đó
> Ở giây 30 người khác đã lấy khóa cùng tên. Phải so mã ngẫu nhiên rồi mới xóa, trong một script Lua.

## Hash `phien:123` có 5 trường, mỗi request sửa một trường. So với lưu cả JSON trong một String thì?
- [x] Hai request sửa hai trường không đè nhau
- [ ] Hash luôn bền hơn vì ghi ra đĩa ngay
- [ ] Hash cho phép tìm phiên theo giá trị trường
- [ ] Hash không cần đặt thời hạn sống
> Với JSON phải đọc, sửa, ghi lại cả khối nên dễ mất cập nhật. `HSET` chỉ đụng đúng một trường.

## Outbox đẩy thay đổi sang Elasticsearch, có lúc gửi trùng hoặc đảo thứ tự. Làm sao kết quả vẫn đúng?
- [x] Ghi đè theo id kèm số phiên bản
- [ ] Xóa index rồi nạp lại sau mỗi lần lỗi
- [ ] Bỏ các sự kiện tới sau một giây
- [ ] Tắt thử lại để không bao giờ gửi trùng
> Cùng id thì gửi trùng là vô hại, số phiên bản cũ hơn thì bị bỏ. Tắt thử lại sẽ làm **mất** sự kiện.

## Muốn thêm Neo4j vì có tính năng "bạn của bạn". Bước rẻ nhất nên làm trước?
- [x] Thử CTE đệ quy trên dữ liệu cỡ thật
- [ ] Chuyển bảng người dùng sang Neo4j
- [ ] Chép toàn bộ quan hệ vào Redis Set
- [ ] Dựng Neo4j rồi ghi song song hai nơi
> Hai bước quan hệ thường vẫn ổn với join và index. Đo không đạt mới thêm kho, và chỉ cho đúng phần đó.

## Tài liệu MongoDB nhúng tên tác giả vào 2 triệu bình luận. Tác giả đổi tên. Cách xử lý hợp lý?
- [x] Cập nhật dần ở nền, tạm chấp nhận tên cũ
- [ ] Dùng một transaction sửa cả 2 triệu bình luận
- [ ] Cấm đổi tên vì dữ liệu đã chép
- [ ] Xóa bình luận cũ để không hiện tên sai
> Đó là cái giá đã chấp nhận khi chép dữ liệu để đọc nhanh. Transaction khổng lồ vừa chậm vừa dễ vượt giới hạn thời gian.

## Kho LSM ghi rất nhanh trong 2 giờ thử, tới ngày thứ ba thì đọc chậm và đĩa bận. Nghi gì?
- [x] Việc gộp tệp không theo kịp tốc độ ghi
- [ ] Bộ nhớ đệm ghi đã bị tắt sau hai ngày
- [ ] B-tree bên trong bị phân mảnh
- [ ] Bloom filter báo thiếu dữ liệu đang có
> Compaction chạy nền; bị tụt lại thì số tệp phải tìm khi đọc tăng dần. Bloom filter có thể báo nhầm **có**, không bao giờ báo nhầm **không có**.

## Bán vé: điều nào buộc phải đúng ngay, điều nào được trễ?
- [x] Giữ ghế đúng ngay, doanh thu được trễ
- [ ] Tìm kiếm đúng ngay, giữ ghế được trễ
- [ ] Doanh thu đúng ngay, giữ ghế được trễ
- [ ] Mọi thứ đều phải đúng ngay như nhau
> Phân loại này quyết định phần nào ở PostgreSQL chính, phần nào được đọc từ replica, cache hay kho tìm kiếm. Bắt mọi thứ đúng ngay thì đắt mà không ai cần.
