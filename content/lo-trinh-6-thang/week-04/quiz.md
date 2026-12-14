---
title: Test tuần 4: HTTP, API và .NET backend
---

## Method nào không idempotent theo quy ước HTTP?
- [x] POST
- [ ] GET
- [ ] PUT
- [ ] DELETE
> Gọi POST nhiều lần có thể tạo nhiều tài nguyên.

## Tạo tài nguyên thành công nên trả status nào?
- [x] 201 Created
- [ ] 200 OK kèm lỗi
- [ ] 204 Reset
- [ ] 302 Found
> 201 đi kèm header Location trỏ tới tài nguyên mới.

## 401 khác 403 thế nào?
- [x] 401 chưa xác thực, 403 đã xác thực nhưng không có quyền
- [ ] Ngược lại
- [ ] Cả hai là lỗi server
- [ ] 401 chỉ dành cho GET
> Xác thực trả lời "bạn là ai", phân quyền trả lời "bạn được làm gì".

## Lỗi validation của Web API nên trả theo định dạng chuẩn nào?
- [x] Problem Details (application/problem+json)
- [ ] HTML trang lỗi
- [ ] Chuỗi stack trace
- [ ] 200 kèm success=false
> Problem Details giúp client xử lý lỗi thống nhất.

## Vì sao không nên gọi .Result trên Task trong request?
- [x] Chặn thread, dễ cạn thread pool
- [ ] Làm mất kiểu trả về
- [ ] Task sẽ chạy lại
- [ ] Không biên dịch được
> Block thread đang chờ I/O làm giảm khả năng phục vụ.

## Service chứa DbContext nên đăng ký lifetime nào?
- [x] Scoped
- [ ] Singleton
- [ ] Static
- [ ] Transient dùng chung toàn app
> DbContext không an toàn đa luồng, sống theo từng request.

## Singleton nhận một service Scoped qua constructor gây ra gì?
- [x] Service scoped bị giữ sống suốt vòng đời app
- [ ] Không sao
- [ ] Tự chuyển thành transient
- [ ] Chỉ chậm khi khởi động
> Đây là lỗi captive dependency.

## Structured logging là gì?
- [x] Log kèm trường có tên, truy vấn được
- [ ] Log ghi vào file XML
- [ ] Log chỉ khi lỗi
- [ ] Log nối chuỗi
> Dùng template như "Cat {CatId}" thay vì nội suy chuỗi.
