---
title: Test tuần 12: Architecture và clean boundaries
---

## Trong Clean Architecture, chiều phụ thuộc hướng về đâu?
- [x] Vào trong, về domain
- [ ] Ra ngoài, về phía hạ tầng
- [ ] Về tầng API, nơi khởi động app
- [ ] Hai chiều qua các interface
> Domain không biết DB hay HTTP.

## Quy tắc "mèo chỉ được nhận nuôi khi còn available" thuộc tầng nào?
- [x] Domain
- [ ] Application
- [ ] API
- [ ] Infrastructure
> Đây là quy tắc nghiệp vụ.

## Fat controller là gì?
- [x] Controller ôm cả nghiệp vụ và truy vấn
- [ ] Controller có quá nhiều endpoint khác nhau
- [ ] Controller nhận quá nhiều service qua constructor
- [ ] Controller trả thẳng entity ra response
> Khó test và khó thay đổi.

## DbContext của EF Core đã đóng vai trò gì?
- [x] Unit of Work, DbSet gần giống repository
- [ ] Identity Map thay cho second-level cache
- [ ] Specification, DbSet là query object
- [ ] Data Mapper, còn repository phải tự viết
> Thêm lớp bọc cần có lý do.

## CQRS mức vừa đủ là?
- [x] Tách model đọc và ghi, không bắt buộc hai DB
- [ ] Tách database đọc và ghi, đồng bộ bằng event
- [ ] Mỗi command và query đi qua một bus riêng
- [ ] Lưu event làm nguồn sự thật, đọc từ projection
> Chỉ tách khi mang lại lợi ích.

## Value object khác entity?
- [x] So sánh theo giá trị, không có định danh
- [ ] Có định danh riêng và so theo id
- [ ] Được lưu thành bảng riêng có khóa chính
- [ ] Thay đổi được trong suốt vòng đời
> Ví dụ Money, Address.

## Anemic domain model là?
- [x] Đối tượng chỉ có dữ liệu, quy tắc nằm rải bên ngoài
- [ ] Domain phụ thuộc trực tiếp vào EF Core
- [ ] Một aggregate chứa quá nhiều đối tượng
- [ ] Đối tượng giữ cả quy tắc lẫn truy vấn SQL
> Quy tắc dễ bị lặp và bỏ sót.

## Ranh giới module tốt nghĩa là?
- [x] Module giao tiếp qua hợp đồng công khai
- [ ] Module đọc bảng của nhau qua `DbContext` chung
- [ ] Module giao tiếp qua entity dùng chung
- [ ] Mỗi module là một thư mục trong cùng project
> Đổi bên trong không lan ra ngoài.

## Trong layered architecture, tầng nào chứa quy tắc nghiệp vụ thuần?
- [x] Domain
- [ ] Application
- [ ] Infrastructure
- [ ] Presentation
> Domain không biết HTTP hay database.

## Dấu hiệu của fat controller là gì?
- [x] Logic nghiệp vụ nằm trong controller
- [ ] Controller gọi một handler rồi ánh xạ kết quả
- [ ] Controller kiểm định dạng đầu vào của request
- [ ] Controller lấy id người dùng từ token
> Khó test và khó tái sử dụng.

## Dependency rule của Clean Architecture là gì?
- [x] Phụ thuộc chỉ hướng vào phía trong
- [ ] Domain tham chiếu Infrastructure qua interface
- [ ] Application tham chiếu project chứa SQL
- [ ] Tầng trong biết tầng ngoài, không ngược lại
> Tầng trong không biết tầng ngoài.

## Interface IEmailSender nên được định nghĩa ở đâu?
- [x] Tầng Application sử dụng nó
- [ ] Tầng Infrastructure, cạnh lớp cài đặt
- [ ] Tầng API, cạnh chỗ đăng ký DI
- [ ] Một project Shared cho mọi tầng
> Đảo ngược phụ thuộc.

## Khi nào bốn lớp Clean Architecture là thừa?
- [x] Ứng dụng CRUD rất đơn giản
- [ ] Nghiệp vụ nhiều trạng thái và quy tắc
- [ ] Có nhiều nhà cung cấp ngoài cần thay
- [ ] Nhiều đội cùng sửa quy tắc nghiệp vụ
> Lớp và mapping là cái giá phải trả.

## Entity khác value object ở điểm nào?
- [x] Entity có định danh riêng
- [ ] Entity so sánh theo toàn bộ giá trị
- [ ] Value object được theo dõi bằng id
- [ ] Entity không được đổi sau khi tạo
> Value object so theo giá trị.

## Invariant là gì?
- [x] Điều kiện nghiệp vụ phải luôn đúng
- [ ] Điều kiện kiểm một lần khi nhận request
- [ ] Giá trị không được gán lại sau khi tạo
- [ ] Ràng buộc chỉ cần đúng sau khi job chạy
> Mô hình có trách nhiệm bảo vệ nó.

## Vì sao nên có request.Approve() thay vì setter công khai?
- [x] Quy tắc được kiểm tra tại một chỗ
- [ ] Để EF Core theo dõi được thay đổi trạng thái
- [ ] Để tự mở transaction cho mỗi lần duyệt
- [ ] Để tránh hai người cùng duyệt một đơn
> Tránh logic rải rác.

## Domain model "anemic" là gì?
- [x] Chỉ có dữ liệu, thiếu hành vi
- [ ] Có hành vi nhưng không lưu dữ liệu nào
- [ ] Gộp quá nhiều hành vi vào một aggregate
- [ ] Chỉ gồm value object bất biến
> Logic bị đẩy hết ra service.

## Trong EF Core, DbContext tương ứng với mẫu nào?
- [x] Unit of Work
- [ ] Active Record
- [ ] Data Transfer Object
- [ ] Domain Service
> DbSet gần với repository.

## Vì sao IRepository<T> generic bọc EF thường kém giá trị?
- [x] Thêm lớp mà che mất sức mạnh LINQ
- [ ] Nó khiến EF không dùng được transaction
- [ ] Nó buộc mọi truy vấn phải tải cả bảng
- [ ] Nó làm mock trong test không viết được
> EF đã là repository.

## Repository hợp lý nên tổ chức theo gì?
- [x] Aggregate
- [ ] Bảng
- [ ] Endpoint
- [ ] Màn hình
> Theo đơn vị nghiệp vụ cần nhất quán.

## Trong CQRS, Command khác Query thế nào?
- [x] Command đổi trạng thái, Query chỉ đọc
- [ ] Command trả DTO, Query trả entity để sửa
- [ ] Command chạy qua queue, Query chạy đồng bộ
- [ ] Command dùng EF, Query bắt buộc dùng Dapper
> Tách ý định ghi và đọc.

## CQRS "vừa đủ" có cần hai database không?
- [x] Không, tách ở mức code là được
- [ ] Có, một database ghi và một replica đọc
- [ ] Có, vì read model phải lưu ở kho riêng
- [ ] Không, nhưng bắt buộc có event sourcing
> Tách DB là bước nặng, chỉ làm khi cần.

## Query phía đọc trong CQRS có thể làm gì?
- [x] Projection thẳng ra DTO
- [ ] Nạp aggregate đầy đủ rồi map trong bộ nhớ
- [ ] Đi qua phương thức domain để kiểm quy tắc
- [ ] Ghi lại read model trong lúc đang đọc
> Đọc không cần qua domain.

## Ownership dữ liệu trong modular monolith nghĩa là gì?
- [x] Mỗi bảng thuộc đúng một module
- [ ] Mọi module được đọc, chỉ một module được ghi
- [ ] Mỗi module có một server database riêng
- [ ] Module nào tạo dòng thì sở hữu dòng đó
> Module khác đi qua giao diện công khai.

## Công cụ nào giúp kiểm tra ranh giới module tự động?
- [x] Test kiến trúc như ArchUnitNET
- [ ] Analyzer đo độ phủ test
- [ ] Công cụ so OpenAPI trong CI
- [ ] EXPLAIN trên từng truy vấn
> Vi phạm ranh giới làm test đỏ.

## Characterization test dùng để làm gì?
- [x] Khóa hành vi hiện tại trước khi refactor
- [ ] Kiểm hành vi mong muốn sau khi sửa bug
- [ ] Kiểm từng lớp mới được tách ra
- [ ] Đo hiệu năng trước khi refactor
> Làm lưới an toàn.

## Refactor là gì?
- [x] Đổi cấu trúc, giữ nguyên hành vi
- [ ] Đổi cấu trúc và sửa luôn bug gặp phải
- [ ] Đổi cấu trúc và hợp đồng API cho gọn
- [ ] Viết lại phần cũ với hành vi tốt hơn
> Hành vi bên ngoài không đổi.

## Vì sao không trộn refactor với thêm tính năng trong một commit?
- [x] Khó review và khó tìm nguồn lỗi
- [ ] Git không revert được một phần commit nào
- [ ] Characterization test chỉ chạy được cho một loại
- [ ] CI không thể build commit sửa nhiều file
> Tách ra để review và revert dễ.

## Sếp nghiệp vụ hiểu và có quyền đổi quy tắc "tối đa 3 đơn đang chờ". Đặt ở đâu?
- [x] Domain
- [ ] API
- [ ] Cấu hình pipeline HTTP
- [ ] Infrastructure
> Quy tắc nghiệp vụ thuộc lõi.

## Mở `.csproj` của Domain thấy gói `Npgsql`. Kết luận?
- [ ] Đúng nếu chỉ dùng kiểu dữ liệu của gói
- [ ] Bình thường vì entity cần được lưu
- [ ] Chỉ sai khi Domain tự mở kết nối
- [x] Luật phụ thuộc đã bị phá
> Tham chiếu trong mã đã đi ra ngoài.

## Bắt lỗi `23505` từ unique index "một đơn duyệt" thì trả gì?
- [ ] 200 vì đơn kia đã được duyệt thành công
- [ ] Tự retry cho tới khi lệnh chạy được
- [x] Cùng lỗi nghiệp vụ như khi domain từ chối
- [ ] 500 vì database ném ngoại lệ ngoài dự kiến
> Người dùng không cần biết lớp nào đã chặn.

## `ExecuteUpdateAsync` đứng trước một `SaveChanges` và muốn cả hai cùng thành bại. Cần gì?
- [ ] Đổi thứ tự để `SaveChanges` chạy đầu
- [ ] Không cần gì vì cùng một `DbContext`
- [x] Mở transaction bao cả hai
- [ ] Gọi `SaveChanges` thêm một lần trước
> `ExecuteUpdateAsync` chạy ngay, không đợi `SaveChanges`.

## Khi nào endpoint và `DbContext` là đủ, không cần bốn tầng?
- [ ] Phần nhiều người cùng sửa luật
- [ ] Luồng duyệt đơn nhiều trạng thái
- [ ] Phần gọi cổng thanh toán ngoài
- [x] CRUD danh mục không có quy tắc
> Một ứng dụng có thể dùng hai mức kiến trúc.

## Trộn sửa bug vào commit refactor gây khó gì?
- [ ] Git không cho revert commit có nhiều loại thay đổi
- [ ] Characterization test không chạy được trên commit đó
- [ ] Công cụ biên dịch phải dựng lại toàn bộ project
- [x] Người review không biết hành vi đổi có chủ đích không
> Tách ra thì mỗi commit chỉ cần trả lời một câu hỏi.

## Nên refactor phần code nào trước?
- [ ] Xấu nhất, kể cả khi không ai đụng tới
- [ ] Phần mới viết gần đây nhất của nhóm
- [ ] File dài nhất trong toàn bộ repository
- [x] Vừa khó đọc vừa bị sửa thường xuyên
> Công sức sinh lời ở chỗ hay thay đổi.

## Làm sao giữ module này không đọc bảng module kia một cách chắc nhất?
- [x] Cấp quyền database theo schema của module
- [ ] Ghi quy tắc vào README và nhắc khi review
- [ ] Tách mỗi module thành một thư mục riêng
- [ ] Đặt tiền tố tên module vào tên từng bảng
> Vi phạm thành lỗi ngay khi chạy.

## Dấu hiệu tầng trừu tượng thừa?
- [x] Sửa nhỏ phải đụng nhiều tệp chỉ chuyển tiếp
- [ ] Domain có test chạy không cần database
- [ ] Controller ngắn và chỉ gọi một service
- [ ] Quy tắc nghiệp vụ nằm gọn một chỗ
> Lớp không thêm giá trị.

## Value object nên?
- [ ] So sánh theo tham chiếu bộ nhớ
- [x] Bất biến và so bằng theo giá trị
- [ ] Có id riêng và thay đổi được
- [ ] Luôn ứng với một bảng riêng
> Ví dụ tiền, email.

## Aggregate nên nhỏ vì?
- [x] Ít dữ liệu phải tải và ít tranh chấp
- [ ] EF không hỗ trợ quan hệ một-nhiều
- [ ] Database giới hạn số dòng mỗi lần ghi
- [ ] Domain event chỉ gửi được từ lớp nhỏ
> Ranh giới nhất quán tối thiểu.

## Test kiến trúc chạy trong CI để?
- [ ] Thay thế hoàn toàn việc review mã
- [ ] Đo độ trễ của từng tầng trong mã
- [ ] Sinh tài liệu thiết kế tự động
- [x] Chặn phụ thuộc sai ngay khi mở PR
> Luật được máy kiểm.

## Đọc danh sách cho màn hình, cách gọn nhất?
- [x] Chiếu thẳng từ truy vấn ra DTO
- [ ] Qua repository trả entity được track
- [ ] Lấy tất cả rồi lọc ở tầng API
- [ ] Tải aggregate đầy đủ rồi map sang
> Đường đọc không cần quy tắc ghi.

## Event "đơn đã duyệt" gửi email. Email lỗi thì việc duyệt?
- [x] Vẫn giữ, email được thử lại sau
- [ ] Chạy lại toàn bộ từ bước kiểm đơn
- [ ] Treo tới khi máy chủ thư hồi phục
- [ ] Bị hủy để hai bên luôn khớp nhau
> Hiệu ứng phụ tách khỏi transaction chính.

## Trước khi đổi kiến trúc một module cũ, cần?
- [ ] Viết lại toàn bộ từ đầu cho sạch
- [x] Test ghi lại hành vi hiện tại
- [ ] Xóa các endpoint ít người dùng
- [ ] Đổi database sang loại khác
> Lưới an toàn.

## Ghi nợ kỹ thuật đã chấp nhận ở đâu là hợp lý?
- [ ] Tin nhắn riêng trong nhóm chat
- [x] Tài liệu quyết định kèm điều kiện xem lại
- [ ] Tên biến có thêm chữ `tam` ở cuối
- [ ] Trí nhớ của người viết đoạn mã đó
> Người sau tìm được.
