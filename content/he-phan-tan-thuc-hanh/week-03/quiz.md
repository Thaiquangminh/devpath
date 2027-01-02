---
title: Test tuần 3: Nhất quán, thời gian và đồng thuận
---

## Vì sao không nên đo thời gian xử lý bằng hiệu hai UtcNow?
- [x] Giờ tường có thể bị chỉnh, nhảy lùi hoặc tiến
- [ ] UtcNow phụ thuộc múi giờ của máy chủ
- [ ] UtcNow là lời gọi mạng tới máy chủ giờ
- [ ] UtcNow bị cache trong mỗi request
> Dùng đồng hồ đơn điệu như Stopwatch. UTC không dính múi giờ, nhưng NTP vẫn chỉnh được nó.

## Rủi ro của "ai ghi sau thắng" theo thời gian là gì?
- [x] Âm thầm mất dữ liệu khi đồng hồ lệch
- [ ] Bản ghi trước bị giữ lại, bản sau mất
- [ ] Người dùng phải tự giải quyết xung đột
- [ ] Các bản sao không bao giờ khớp nhau
> Máy có đồng hồ nhanh hơn luôn thắng dù ghi trước, và không ai được báo. Các bản sao thì vẫn khớp, chỉ là khớp ở bản sai.

## N = 3, W = 2, R = 2 đảm bảo điều gì?
- [x] Tập đọc luôn có ít nhất một bản đã nhận lượt ghi gần nhất
- [ ] Mọi bản sao đều có lượt ghi gần nhất khi báo xong
- [ ] Hai lượt ghi đồng thời luôn được xếp đúng thứ tự
- [ ] Vẫn đọc và ghi được khi hai máy cùng chết
> Vì W + R > N nên hai tập giao nhau. Bản thứ ba có thể còn cũ, và mất hai máy thì không đủ 2 bản để đọc hay ghi.

## Cụm đồng thuận 5 nút chịu được tối đa mấy nút chết?
- [x] 2
- [ ] 3
- [ ] 1
- [ ] 4
> Cần đa số là 3 nút còn sống. 3 là số phải **còn**, không phải số được chết.

## Vì sao khóa có thời hạn chưa đủ cho tính đúng đắn?
- [x] Tiến trình bị treo quá hạn rồi vẫn tiếp tục ghi
- [ ] Người khác có thể gia hạn khóa của mình
- [ ] Redis có thể xóa khóa sớm hơn hạn
- [ ] Hai máy có thể đặt hạn khác nhau
> Cần fencing token để nơi lưu trữ từ chối lượt ghi cũ. Khóa hết hạn đúng lúc, nhưng tiến trình không hề biết.

## Nhả khóa Redis bằng DEL mà không kiểm tra chủ gây lỗi gì?
- [x] Có thể nhả nhầm khóa đang thuộc về người khác
- [ ] Khóa của mình không được nhả vì sai tên
- [ ] Khóa bị nhả trước khi việc xong
- [ ] Người đang chờ không được báo
> Khóa của mình có thể đã hết hạn và người khác đã lấy. Tên khóa giống nhau nên `DEL` vẫn chạy trót lọt.

## Mức CQRS nào phù hợp cho đa số dự án?
- [x] Cùng database, tách lớp ghi và truy vấn đọc trả DTO
- [ ] Cùng database, bảng đọc riêng cập nhật bằng sự kiện
- [ ] Kho đọc riêng được đồng bộ bằng CDC từ kho ghi
- [ ] Cùng lớp dịch vụ, chỉ đổi tên thành lệnh và truy vấn
> Chỉ lên mức cao hơn khi có số liệu chứng minh. Đổi tên không thôi thì truy vấn vẫn phải đi qua thực thể nặng.

## Trong event sourcing, UNIQUE (thực thể, phiên bản) có vai trò gì?
- [x] Phát hiện hai người cùng ghi tiếp một phiên bản
- [ ] Bảo đảm sự kiện được phát lại đúng thứ tự
- [ ] Chặn mô hình đọc xử lý trùng sự kiện
- [ ] Chặn hai thực thể dùng chung một phiên bản
> Đó là khóa lạc quan của chuỗi sự kiện. Thứ tự phát lại đến từ `ORDER BY` phiên bản; chống xử lý trùng là việc của bên đọc.

## Vì sao không so `Stopwatch` giữa hai máy?
- [x] Mỗi máy có mốc đếm riêng
- [ ] Hai máy có múi giờ khác nhau
- [ ] NTP chỉnh hai máy không cùng lúc
- [ ] Tần số đếm của .NET khác nhau mỗi bản

> Con số tính từ một mốc riêng, thường là lúc máy khởi động. Múi giờ và NTP là chuyện của giờ tường, không ảnh hưởng đồng hồ đơn điệu.

## Lamport của X nhỏ hơn Y. Có chắc X gây ra Y?
- [x] Không chắc
- [ ] Chắc, nếu ở hai máy khác nhau
- [ ] Chắc, nếu ở cùng một cụm
- [ ] Chắc, nếu Y lớn hơn đúng 1

> Chỉ chiều ngược: gây ra thì nhỏ hơn. Hai sự kiện không liên quan cũng có thể hơn nhau đúng 1.

## N = 3, W = 1, R = 1. Vấn đề?
- [x] Có thể đọc phải bản cũ
- [ ] Ghi chờ bản sao chậm nhất
- [ ] Một máy chết là không ghi được
- [ ] Một máy chết là không đọc được

> W + R không lớn hơn N nên hai tập có thể không giao nhau. Bù lại cấu hình này nhanh và chịu lỗi tốt.

## Vì sao cụm đồng thuận dùng số máy lẻ?
- [x] Thêm một máy chẵn không tăng sức chịu lỗi
- [ ] Số chẵn dễ gây hòa phiếu nên không bầu được
- [ ] Số lẻ thì đa số nhỏ hơn một nửa
- [ ] Số chẵn khiến cả hai nửa cùng chốt được khi đứt mạng

> 4 máy cũng chỉ mất được 1, như 3 máy. Hòa phiếu thì bầu lại; chia đôi 2–2 thì **không** bên nào đủ đa số.

## Treo 40 giây do GC, khóa hạn 30 giây. Gia hạn khóa bằng luồng nền có giải quyết hết?
- [x] Không, cả tiến trình có thể cùng dừng
- [ ] Có, vì khóa luôn được gia hạn kịp
- [ ] Có, nếu gia hạn mỗi 10 giây
- [ ] Không, vì gia hạn làm đổi chủ khóa

> GC dừng mọi luồng, kể cả luồng gia hạn. Cần fencing token.

## Advisory lock theo phiên qua PgBouncer chế độ transaction. Vấn đề?
- [x] Câu lệnh đi qua các kết nối khác nhau
- [ ] Khóa bị nhả khi mỗi transaction kết thúc
- [ ] Mọi client dùng chung một mã khóa
- [ ] Khóa chỉ có hiệu lực trên bản sao

> Khóa gắn với phiên: lấy ở kết nối này, câu unlock lại đi qua kết nối khác. Khóa không tự nhả mà bị **kẹt lại**. Dùng loại theo transaction.

## Sự kiện CDC khác sự kiện nghiệp vụ qua outbox ở đâu?
- [x] Nó phản ánh thay đổi mức bảng
- [ ] Nó tới sớm hơn, trước khi commit
- [ ] Nó mang ý nghĩa nghiệp vụ rõ hơn
- [ ] Nó không bao giờ bị giao trùng

> Cấu trúc bảng thành hợp đồng. CDC nói "dòng này đổi cột kia"; vì sao đổi thì chỉ sự kiện nghiệp vụ mới cho biết.

## Cái giá chính của kho đọc riêng là gì?
- [x] Dữ liệu đọc trễ so với ghi
- [ ] Lệnh ghi phải chờ kho đọc xong
- [ ] Kho đọc không đánh được index
- [ ] Không dựng lại được khi hỏng

> Cập nhật qua sự kiện nên người vừa ghi có thể chưa thấy thay đổi. Lệnh ghi không chờ, chính vì vậy mới có độ trễ.

## Phần mềm thêm sửa xóa thông thường, cần biết ai sửa gì. Chọn?
- [x] Bảng audit
- [ ] Event sourcing
- [ ] CDC sang kho riêng
- [ ] Cột `updated_by`

> Đủ và đơn giản. `updated_by` chỉ cho biết người sửa **cuối cùng**; CDC thấy dữ liệu đổi nhưng không biết ai đổi.

## Cách nào tránh hẳn xung đột ghi?
- [x] Một nơi ghi cho mỗi thực thể
- [ ] Vector clock cho mỗi bản ghi
- [ ] Khóa lạc quan ở mỗi bản sao
- [ ] Ghi vào đa số bản sao

> Không có ghi đồng thời thì không có xung đột. Vector clock chỉ **phát hiện** xung đột, vẫn phải tự giải quyết.

## `UPDATE ... SET v = v+1 WHERE id=$1 AND v=$2` đổi 0 dòng. Nghĩa là?
- [x] Bản mình đọc đã cũ
- [ ] Người khác đang khóa dòng này
- [ ] Giá trị mới giống giá trị cũ
- [ ] Lệnh cần được chạy lại nguyên như cũ

> Ai đó đã sửa trước (hoặc dòng bị xóa). Phải đọc lại rồi mới thử; nếu dòng đang bị khóa thì câu lệnh sẽ chờ, không trả về 0.

## Split brain là gì?
- [x] Hai bên cùng tưởng mình là leader
- [ ] Cụm mất đa số nên ngừng nhận ghi
- [ ] Bản sao trễ nên đọc ra hai kết quả
- [ ] Hai ứng viên bầu mãi không xong

> Dữ liệu rẽ nhánh vì cả hai cùng nhận ghi. Mất đa số rồi ngừng ghi chính là cách **tránh** split brain.

## Hai bản sao cùng nhận ghi khi đứt mạng. Khi nối lại phải làm gì mà hệ một leader tránh được?
- [x] Giải quyết xung đột giữa hai giá trị
- [ ] Bầu lại đa số trước khi đọc dữ liệu
- [ ] Phát lại toàn bộ log từ đầu
- [ ] Đổi múi giờ của cả hai máy
> Nhiều nơi nhận ghi thì sẵn sàng hơn, đổi lại xung đột.

## Dùng khóa lạc quan với cột phiên bản. Khi nào kém hơn khóa bi quan?
- [x] Khi tranh chấp cao, phải thử lại liên tục
- [ ] Khi hầu như không bao giờ có ai sửa trùng nhau
- [ ] Khi chỉ có một máy ghi dữ liệu
- [ ] Khi transaction rất ngắn và đơn giản
> Xung đột nhiều thì công làm rồi bỏ rất lớn.

## Leader chết với sao chép bất đồng bộ. Điều gì có thể xảy ra với ghi đã báo thành công?
- [x] Mất vì chưa kịp tới bản sao
- [ ] Được client tự gửi lại đầy đủ
- [ ] Nằm chờ ở load balancer
- [ ] Luôn còn nhờ WAL của leader cũ
> Bản sao được đưa lên có thể thiếu phần cuối.

## Worker đọc cờ "tôi là leader" một lần lúc khởi động. Rủi ro?
- [x] Vẫn hành động sau khi đã mất quyền
- [ ] Không bao giờ bắt đầu được công việc
- [ ] Bầu chọn bị lặp lại liên tục
- [ ] Đồng hồ của worker bị lệch dần
> Quyền leader có hạn và có thể mất bất kỳ lúc nào; cần fencing.

## Đọc từ mô hình đọc để quyết định còn hàng. Vì sao nguy hiểm?
- [x] Dữ liệu trễ cho phép bán quá số lượng
- [ ] Mô hình đọc không lưu được kiểu số lượng
- [ ] Truy vấn mô hình đọc chậm hơn
- [ ] Sự kiện bị tiêu thụ khi đọc
> Quyết định cần bất biến phải dựa vào phía ghi.

## Cùng một phiên bản được hai lệnh ghi. UNIQUE từ chối một bên. Bên đó làm gì?
- [x] Nạp lại trạng thái rồi xét lệnh lần nữa
- [ ] Ghi đè sự kiện đã có ở phiên bản đó
- [ ] Tăng số phiên bản và chèn mà không xét
- [ ] Bỏ lệnh và báo thành công cho người dùng
> Trạng thái đã đổi, quyết định cũ có thể không còn hợp lệ.

## Vì sao số Lamport cho được thứ tự toàn phần nhưng không cho biết đồng thời?
- [x] Hai việc độc lập cũng nhận số so được
- [ ] Số Lamport tăng theo giờ tường của máy
- [ ] Mỗi máy đếm riêng và không trao đổi
- [ ] Số bị đặt lại sau mỗi thông điệp
> Chiều ngược không đúng: nhỏ hơn không nghĩa là gây ra.

## Đĩa đầy vì replication slot. Cảnh báo nên đặt trên gì?
- [x] Lượng WAL slot đang giữ lại
- [ ] Số sự kiện CDC đã phát ra
- [ ] Số bảng đang được theo dõi
- [ ] CPU của máy chạy consumer
> Slot không tiến thì WAL không được xóa.
