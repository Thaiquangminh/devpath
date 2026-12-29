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
