---
title: Test tuần 4: Giữ cho kiến trúc sống lâu
---

## Kiểm thử kiến trúc giúp gì?
- [x] Tự động phát hiện phụ thuộc vượt ranh giới
- [ ] Đo xem các module chạy nhanh chậm ra sao
- [ ] Thay cho việc review thiết kế của người
- [ ] Bảo đảm domain mô hình đúng nghiệp vụ
> Ranh giới không được canh giữ sẽ mòn dần. Nó chỉ biết ai phụ thuộc ai, không biết mô hình đúng hay sai.

## Kiểm thử domain tốt có đặc điểm nào?
- [x] Kiểm tra hành vi nghiệp vụ, không cần database
- [ ] Kiểm tra từng phương thức private của aggregate
- [ ] Kiểm tra repository được gọi đúng số lần
- [ ] Kiểm tra qua API với database thật
> Đổi cấu trúc bên trong không nên làm kiểm thử đỏ. Qua API là kiểm thử tích hợp, cần có nhưng chậm và không chỉ ra quy tắc nào sai.

## Nên cải tạo file nào trước?
- [x] File vừa phức tạp vừa hay bị sửa
- [ ] File dài nhất trong cả dự án
- [ ] File cũ nhất mà ít ai hiểu
- [ ] File có độ phủ kiểm thử thấp nhất
> Lợi ích đến từ nơi đội đụng vào thường xuyên. Cũ và khó hiểu mà không ai phải sửa thì chưa gây tốn kém.

## Kiểm thử đặc tả ghi lại điều gì?
- [x] Hệ thống hiện đang làm gì, kể cả chỗ có vẻ sai
- [ ] Hệ thống nên làm gì theo tài liệu nghiệp vụ gốc
- [ ] Những lỗi đã biết và cách sửa cho từng lỗi
- [ ] Hiệu năng hiện tại để so sau khi cải tạo
> Nó là lưới an toàn trước khi thay đổi. Viết theo tài liệu là kiểm thử nghiệm thu, sẽ đỏ ở chỗ mã cũ khác tài liệu.

## Bước nào của strangler fig hay bị bỏ quên?
- [x] Xóa phần cũ
- [ ] Đặt mặt tiền
- [ ] Chuyển lưu lượng
- [ ] Viết phần mới
> Quên bước này là phải nuôi hai hệ thống. Ba bước kia có áp lực phải làm; xóa thì không ai hối.

## Lý do nào đủ để tách một module thành service?
- [x] Nhịp phát hành hoặc nhu cầu tài nguyên khác hẳn, có số liệu
- [ ] Mã của module rối và khó bảo trì hơn các module khác
- [ ] Đội muốn mỗi người sở hữu riêng một service
- [ ] Module có nhiều bảng nhất và nhiều API nhất
> Mã rối tách ra vẫn là mã rối, thêm độ trễ mạng. Lớn không phải lý do nếu nó vẫn chung nhịp phát hành và tài nguyên.

## Monolith phân tán là gì?
- [x] Nhiều service nhưng phải phát hành cùng nhau và cùng chết
- [ ] Một monolith chạy nhiều bản ở nhiều vùng khác nhau
- [ ] Nhiều service, mỗi cái có database và nhịp phát hành riêng
- [ ] Một monolith dùng hàng đợi để giao việc giữa các module
> Trả giá của cả hai mô hình mà không được lợi ích nào. Có nhịp phát hành riêng thật sự là microservices đúng nghĩa.

## Khi tách service nên làm gì trước?
- [x] Tách phần chạy, tạm giữ database cũ
- [ ] Tách database, tạm giữ một phần chạy
- [ ] Tách cả hai trong một lần phát hành
- [ ] Viết lại module rồi mới tách ra ngoài
> Mỗi lần một thay đổi để còn quay lui được. Tách dữ liệu trước cũng có người làm, nhưng khó quay lui hơn khi đã ghi hai nơi.

## Kiểm thử domain cần khởi động database mới chạy. Dấu hiệu gì?
- [x] Domain đang dính hạ tầng
- [ ] Kiểm thử thiếu dữ liệu mẫu
- [ ] Đó là kiểm thử use case tốt
- [ ] Cần database chạy nhanh hơn
> Quy tắc thuần phải chạy không cần gì. Use case cần database là đúng, nhưng ở đây là kiểm thử của domain.

## Luật “Domain không gọi `DateTime.Now`” chủ yếu để làm gì?
- [x] Quy tắc theo thời gian kiểm thử được
- [ ] Tránh sai múi giờ giữa các máy chủ
- [ ] Giảm số lần gọi xuống hệ điều hành
- [ ] Buộc mọi nơi trong mã dùng giờ UTC
> Thời gian là đầu vào. `DateTime.UtcNow` hết lỗi múi giờ mà vẫn không kiểm thử được.

## Đổi tên lớp nội bộ của Care làm Adoptions không build. Chứng tỏ?
- [x] Adoptions đang dùng ruột của Care
- [ ] Care đổi tên mà chưa tăng phiên bản
- [ ] Hai module nên nằm chung một dự án
- [ ] Contracts của Care thiếu lớp vừa đổi
> Chỉ Contracts mới được lộ ra ngoài. Đưa thêm lớp nội bộ vào Contracts chỉ hợp thức hóa sự phụ thuộc.

## Trước khi tách hàm tính tiền 400 dòng không có kiểm thử, làm gì đầu tiên?
- [x] Viết kiểm thử ghi lại đầu ra hiện tại
- [ ] Đọc hiểu hết rồi vẽ lại luồng xử lý
- [ ] Tách thành các hàm nhỏ đặt tên rõ ràng
- [ ] Viết kiểm thử theo quy tắc nghiệp vụ đúng
> Có lưới an toàn mới dám sửa. Kiểm thử theo quy tắc đúng có thể đỏ ngay với mã đang chạy ổn.

## Dùng strangler fig, chuyển 5% lưu lượng sang phần mới rồi thấy lỗi. Làm gì?
- [x] Tắt cờ, quay về đường cũ
- [ ] Sửa nhanh trên đường mới vì mới có 5%
- [ ] Giảm xuống 1% rồi tìm nguyên nhân
- [ ] Quay lui cả bản phát hành gần nhất
> Chuyển dần cho phép quay lui tức thì. 1% vẫn là khách thật đang gặp lỗi; quay lui cả bản kéo theo thay đổi khác.

## Module xử lý ảnh làm API chậm vào giờ cao điểm, đã đo. Cân nhắc gì?
- [x] Chạy phần đó riêng để cô lập tài nguyên
- [ ] Tách cả hệ thống thành nhiều service
- [ ] Tăng thời gian chờ của API
- [ ] Thêm cache cho các câu truy vấn
> Nhu cầu tài nguyên khác hẳn là lý do đo được. Nghẽn ở CPU xử lý ảnh nên cache truy vấn không chạm tới.

## Hai service phải phát hành cùng nhau mỗi lần. Đó là gì?
- [x] Monolith phân tán
- [ ] Modular monolith
- [ ] Microservices đúng chuẩn
- [ ] Kiến trúc hướng sự kiện
> Phân tán mà không tách được. Modular monolith cũng phát hành chung nhưng không trả giá gọi qua mạng.

## Trước khi đổi lời gọi trong tiến trình thành HTTP, nên có gì?
- [x] Interface và trace xuyên hệ thống
- [ ] Database riêng và bản sao đọc
- [ ] Service mesh và API gateway
- [ ] Hàng đợi và kho lưu sự kiện
> Đường đi được che và quan sát được. Database riêng tách sau; service mesh thì chưa cần cho một lời gọi.

## Tần suất sửa cao, độ phức tạp cao: file `OrderService.cs`. Bước đúng?
- [x] Đưa vào đầu danh sách cải tạo
- [ ] Để yên vì sửa nó quá rủi ro
- [ ] Viết lại toàn bộ file trong một lần
- [ ] Tách ngay ra thành service riêng
> Đó là nơi tốn công nhất mỗi lần đổi. Rủi ro là lý do cần lưới kiểm thử và làm từng bước, không phải để né.

## Bản mới của luồng ghi muốn so với bản cũ mà không tạo đơn trùng. Cách?
- [x] Chỉ so phần tính, không ghi hai lần
- [ ] Ghi cả hai rồi xóa đơn của bản mới
- [ ] Chạy bản mới trên 5% người dùng thật
- [ ] Để bản mới ghi, bản cũ chỉ đọc lại
> Chạy song song chỉ an toàn khi không có tác dụng phụ. Ghi rồi xóa vẫn kịp gửi mail, trừ kho hoặc phát sự kiện.

## CI có kiểm thử kiến trúc nhưng ai cũng thêm ngoại lệ khi đỏ. Vấn đề?
- [x] Luật mất tác dụng vì danh sách chỉ dài ra
- [ ] Luật quá chặt nên cần được nới bớt
- [ ] CI chậm vì phải đọc danh sách dài
- [ ] Kiểm thử không phát hiện được vi phạm
> Ngoại lệ mới cần lý do và người duyệt. Kiểm thử vẫn phát hiện đủ, chỉ là đội bấm bỏ qua.

## Sau tách, một trang gọi service mới 30 lần tuần tự. Việc cần làm?
- [x] Gộp thành lời gọi theo lô
- [ ] Gọi song song cả 30 lần một lúc
- [ ] Tăng số bản chạy của service mới
- [ ] Tăng thời gian chờ cho trang đó
> Lời gọi mạng tốn kém, phải giảm số vòng. Gọi song song giảm thời gian chờ nhưng vẫn dồn 30 yêu cầu cho mỗi lượt xem.

## Luật kiến trúc cấm `public` trong ruột module, nhưng EF Core và thư viện JSON vẫn chạy với lớp `internal`. Ai bị ảnh hưởng?
- [x] Dự án kiểm thử, cần khai báo cho phép nhìn vào
- [ ] Người dùng cuối, vì API sẽ không trả được JSON
- [ ] Database, vì lớp `internal` thì không ánh xạ được
- [ ] Host, vì nó không khởi động được các lớp `internal`
> Dùng `InternalsVisibleTo` cho đúng dự án kiểm thử. Thư viện dùng reflection nên phần lớn vẫn làm việc được; Host chỉ cần thấy lớp module công khai.

## Sau 4 tháng bóp nghẹt dần, 90% luồng đã sang bên mới, đội được giao việc khác. Rủi ro lớn nhất?
- [x] Nuôi hai hệ thống, sửa gì cũng phải sửa hai nơi
- [ ] 10% còn lại sẽ tự chuyển nên không cần làm gì thêm
- [ ] Hệ thống mới mất dữ liệu vì phần cũ vẫn còn chạy
- [ ] Mặt tiền không chịu được tải vì phải nuôi cả hai bên
> 10% cuối thường là các trường hợp khó nhất. Lên kế hoạch cho việc xóa phần cũ từ đầu và coi đó mới là xong.

## Thay lời gọi trong tiến trình bằng HTTP, lập trình viên giữ nguyên thử lại 3 lần cho thao tác "tạo hồ sơ". Cần thêm gì?
- [x] Khóa idempotency để lần gọi lại không tạo thêm hồ sơ
- [ ] Tăng thời gian chờ để lần gọi đầu tiên luôn thành công
- [ ] Chuyển sang gRPC vì giao thức này tự loại yêu cầu trùng
- [ ] Giảm xuống còn thử lại 1 lần để hồ sơ không bị tạo thêm
> Timeout không cho biết bên kia đã làm hay chưa. Thử lại một lần vẫn đủ để tạo trùng.

## Hai đội tranh cãi có nên tách Care. Số liệu: hai module luôn phát hành cùng nhau, không ai phải chờ ai. Kết luận?
- [x] Chưa có lý do tách, giữ trong monolith
- [ ] Nên tách ngay khi chúng còn chưa có vấn đề gì
- [ ] Nên tách dữ liệu trước, phần chạy để về sau
- [ ] Nên gộp hai module vì chúng phát hành cùng nhau
> Trong monolith thì mọi module vốn phát hành cùng nhau, đó không phải bằng chứng phải gộp. Không ai bị chờ thì tách chỉ thêm chi phí.

## Kiểm thử đặc tả đỏ sau khi sửa một lỗi có thật theo yêu cầu nghiệp vụ. Làm gì?
- [x] Cập nhật kết quả mong đợi và ghi rõ lý do đổi
- [ ] Hoàn tác bản sửa vì kiểm thử đặc tả không được đỏ
- [ ] Xóa bộ kiểm thử đặc tả vì nó đã hết tác dụng rồi
- [ ] Thêm điều kiện để kiểm thử chấp nhận cả hai kết quả
> Loại kiểm thử này báo "hành vi đã đổi", không báo "sai". Đổi có chủ ý thì cập nhật; đổi ngoài ý muốn thì mới là lỗi.

## Module Notifications gửi email qua nhà cung cấp hay chập chờn. Thiết kế nào bảo vệ được việc duyệt hồ sơ?
- [x] Nghe sự kiện từ outbox, tự thử lại và để riêng thư hỏng
- [ ] Gọi nhà cung cấp ngay trong use case và bắt mọi ngoại lệ
- [ ] Mở thêm một nhà cung cấp và gọi cả hai trong lúc duyệt
- [ ] Tăng thời gian chờ của lời gọi gửi thư lên thành 60 giây
> Bắt ngoại lệ thì việc duyệt vẫn chờ và email thì mất. Tách bằng outbox thì nhà cung cấp chết cả giờ cũng chỉ làm thư đến muộn.

## Hai cách đo "phức tạp" và "hay sửa" chỉ ra `ReportHelper.cs`, sửa 80 lần trong 6 tháng, toàn đổi tiêu đề cột. Nên làm gì?
- [x] Đưa tiêu đề ra cấu hình, chưa cần mô hình lại
- [ ] Viết lại thành aggregate vì file nằm đầu danh sách
- [ ] Tách ra thành service riêng vì nhịp thay đổi cao
- [ ] Bỏ qua, vì báo cáo thì không bao giờ đáng cải tạo
> Số liệu chỉ ra chỗ cần nhìn, còn cách sửa phải theo **loại** thay đổi. Ở đây thứ hay đổi là chữ, không phải quy tắc.

## Khi trình bày dự án, người hỏi: "Sập giữa lúc lưu hồ sơ và gửi email thì sao?". Câu trả lời thuyết phục nhất?
- [x] Chạy kịch bản tắt tiến trình, cho thấy thư được gửi bù
- [ ] Giải thích rằng tình huống đó rất hiếm khi xảy ra thật
- [ ] Chỉ vào sơ đồ kiến trúc có vẽ một hộp ghi chữ outbox
- [ ] Nói rằng PostgreSQL bảo đảm mọi thứ được lưu an toàn
> PostgreSQL chỉ bảo đảm phần trong transaction. Kịch bản chạy lại được chứng minh cả outbox lẫn bên nghe hoạt động đúng.
