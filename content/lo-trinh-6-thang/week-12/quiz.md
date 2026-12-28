---
title: Test tuần 12: Architecture và clean boundaries
---

## Trong Clean Architecture, chiều phụ thuộc hướng về đâu?
- [x] Vào trong, về domain
- [ ] Ra hạ tầng
- [ ] Về UI
- [ ] Hai chiều
> Domain không biết DB hay HTTP.

## Quy tắc "mèo chỉ được nhận nuôi khi còn available" thuộc tầng nào?
- [x] Domain
- [ ] Controller
- [ ] Frontend
- [ ] Migration
> Đây là quy tắc nghiệp vụ.

## Fat controller là gì?
- [x] Controller ôm cả nghiệp vụ và truy vấn
- [ ] Controller có nhiều route
- [ ] File lớn do comment
- [ ] Controller không có constructor
> Khó test và khó thay đổi.

## DbContext của EF Core đã đóng vai trò gì?
- [x] Unit of Work, DbSet gần giống repository
- [ ] Load balancer
- [ ] Message broker
- [ ] Logger
> Thêm lớp bọc cần có lý do.

## CQRS mức vừa đủ là?
- [x] Tách model đọc và ghi, không bắt buộc hai DB
- [ ] Bắt buộc event sourcing
- [ ] Hai ngôn ngữ
- [ ] Hai frontend
> Chỉ tách khi mang lại lợi ích.

## Value object khác entity?
- [x] So sánh theo giá trị, không có định danh
- [ ] Luôn có id
- [ ] Luôn là bảng riêng
- [ ] Luôn thay đổi được
> Ví dụ Money, Address.

## Anemic domain model là?
- [x] Đối tượng chỉ có dữ liệu, quy tắc nằm rải bên ngoài
- [ ] Domain quá nhiều method
- [ ] Không có database
- [ ] Domain dùng enum
> Quy tắc dễ bị lặp và bỏ sót.

## Ranh giới module tốt nghĩa là?
- [x] Module giao tiếp qua hợp đồng công khai
- [ ] Truy cập thẳng bảng của nhau
- [ ] Mọi class public
- [ ] Dùng chung biến static
> Đổi bên trong không lan ra ngoài.

## Trong layered architecture, tầng nào chứa quy tắc nghiệp vụ thuần?
- [x] Domain
- [ ] Presentation
- [ ] Infrastructure
- [ ] Middleware
> Domain không biết HTTP hay database.

## Dấu hiệu của fat controller là gì?
- [x] Logic nghiệp vụ nằm trong controller
- [ ] Controller chỉ gọi một service rồi trả về
- [ ] Controller dùng DTO cho đầu vào và ra
- [ ] Controller có thuộc tính phân quyền rõ
> Khó test và khó tái sử dụng.

## Dependency rule của Clean Architecture là gì?
- [x] Phụ thuộc chỉ hướng vào phía trong
- [ ] Domain phải tham chiếu tới hạ tầng
- [ ] Mọi tầng được tham chiếu lẫn nhau
- [ ] Controller truy cập thẳng database
> Tầng trong không biết tầng ngoài.

## Interface IEmailSender nên được định nghĩa ở đâu?
- [x] Tầng Application sử dụng nó
- [ ] Tầng Infrastructure cài đặt nó
- [ ] Trong thư viện SMTP bên ngoài
- [ ] Trong controller gọi tới nó
> Đảo ngược phụ thuộc.

## Khi nào bốn lớp Clean Architecture là thừa?
- [x] Ứng dụng CRUD rất đơn giản
- [ ] Nghiệp vụ nhiều quy tắc phức tạp
- [ ] Cần thay nhiều nhà cung cấp ngoài
- [ ] Cần test domain không có database
> Lớp và mapping là cái giá phải trả.

## Entity khác value object ở điểm nào?
- [x] Entity có định danh riêng
- [ ] Entity luôn bất biến tuyệt đối
- [ ] Value object có vòng đời và id
- [ ] Value object so sánh theo địa chỉ
> Value object so theo giá trị.

## Invariant là gì?
- [x] Điều kiện nghiệp vụ phải luôn đúng
- [ ] Biến không được phép khai báo lại
- [ ] Cấu hình chỉ đọc khi khởi động
- [ ] Index không bao giờ được xây lại
> Mô hình có trách nhiệm bảo vệ nó.

## Vì sao nên có request.Approve() thay vì setter công khai?
- [x] Quy tắc được kiểm tra tại một chỗ
- [ ] Setter công khai làm code không biên dịch
- [ ] Phương thức tự tạo transaction phân tán
- [ ] EF Core không đọc được thuộc tính có set
> Tránh logic rải rác.

## Domain model "anemic" là gì?
- [x] Chỉ có dữ liệu, thiếu hành vi
- [ ] Có quá nhiều hành vi trong một lớp
- [ ] Không được lưu xuống database nào
- [ ] Chỉ dùng value object bất biến
> Logic bị đẩy hết ra service.

## Trong EF Core, DbContext tương ứng với mẫu nào?
- [x] Unit of Work
- [ ] Circuit Breaker
- [ ] Load Balancer
- [ ] Outbox
> DbSet gần với repository.

## Vì sao IRepository<T> generic bọc EF thường kém giá trị?
- [x] Thêm lớp mà che mất sức mạnh LINQ
- [ ] Nó làm EF không mở được transaction
- [ ] Nó khiến mọi truy vấn chạy đồng bộ
- [ ] Nó không dùng được với dependency injection
> EF đã là repository.

## Repository hợp lý nên tổ chức theo gì?
- [x] Aggregate
- [ ] Từng bảng
- [ ] Từng cột
- [ ] Từng controller
> Theo đơn vị nghiệp vụ cần nhất quán.

## Trong CQRS, Command khác Query thế nào?
- [x] Command đổi trạng thái, Query chỉ đọc
- [ ] Command chỉ đọc, Query dùng để ghi
- [ ] Command chạy nền, Query chạy đồng bộ
- [ ] Command dùng SQL, Query dùng NoSQL
> Tách ý định ghi và đọc.

## CQRS "vừa đủ" có cần hai database không?
- [x] Không, tách ở mức code là được
- [ ] Có, bắt buộc một đọc một ghi
- [ ] Có, kèm theo event sourcing đầy đủ
- [ ] Có, mỗi query một database riêng
> Tách DB là bước nặng, chỉ làm khi cần.

## Query phía đọc trong CQRS có thể làm gì?
- [x] Projection thẳng ra DTO
- [ ] Bắt buộc nạp aggregate đầy đủ
- [ ] Cập nhật trạng thái khi đọc
- [ ] Gọi lại command để lấy dữ liệu
> Đọc không cần qua domain.

## Ownership dữ liệu trong modular monolith nghĩa là gì?
- [x] Mỗi bảng thuộc đúng một module
- [ ] Mọi module JOIN thoải mái mọi bảng
- [ ] Mỗi người dùng sở hữu một database
- [ ] Một module sở hữu toàn bộ các bảng
> Module khác đi qua giao diện công khai.

## Công cụ nào giúp kiểm tra ranh giới module tự động?
- [x] Test kiến trúc như ArchUnitNET
- [ ] Công cụ load test như k6
- [ ] Trình quản lý container Docker
- [ ] Lệnh EXPLAIN của PostgreSQL
> Vi phạm ranh giới làm test đỏ.

## Characterization test dùng để làm gì?
- [x] Khóa hành vi hiện tại trước khi refactor
- [ ] Đo latency p99 của endpoint mới viết
- [ ] Kiểm tra giao diện trên nhiều trình duyệt
- [ ] Sinh dữ liệu giả cho môi trường staging
> Làm lưới an toàn.

## Refactor là gì?
- [x] Đổi cấu trúc, giữ nguyên hành vi
- [ ] Thêm tính năng mới cho người dùng
- [ ] Sửa schema và đổi kết quả API
- [ ] Viết lại hệ thống bằng ngôn ngữ khác
> Hành vi bên ngoài không đổi.

## Vì sao không trộn refactor với thêm tính năng trong một commit?
- [x] Khó review và khó tìm nguồn lỗi
- [ ] Git không cho phép commit hai loại
- [ ] Trình biên dịch sẽ báo lỗi xung đột
- [ ] Test không chạy được trên commit lớn
> Tách ra để review và revert dễ.
