---
title: Test tuần 2: ASP.NET Core và EF Core
---

## Vì sao UseExceptionHandler đặt ở đầu pipeline?
- [x] Để bắt được lỗi của mọi middleware đứng sau
- [ ] Để nó ghi log trước khi request được định tuyến
- [ ] Để nó chạy sau cùng khi phản hồi quay ngược ra
- [ ] Để nó kịp khóa header trước các middleware khác
> Middleware chỉ bao được những gì nằm sau nó. Đúng là nó chạy sau cùng ở chiều ra, nhưng đó là hệ quả chứ không phải lý do.

## Người dùng đã đăng nhập nhưng không đủ quyền thì trả mã nào?
- [x] 403
- [ ] 401
- [ ] 407
- [ ] 422
> 401 là chưa xác thực; 403 là đã biết ai nhưng không cho phép.

## DbContext thường đăng ký với vòng đời nào?
- [x] Scoped
- [ ] Singleton
- [ ] Transient
- [ ] Pooled singleton
> Mỗi request một context, vì nó không an toàn đa luồng. Transient làm các service trong một request không chung transaction và bộ theo dõi.

## Singleton nhận một service scoped qua constructor gọi là lỗi gì?
- [x] Captive dependency
- [ ] Circular dependency
- [ ] Service locator
- [ ] Scope leak
> Service sống ngắn bị giữ suốt đời ứng dụng. Sửa bằng `IServiceScopeFactory`. Circular dependency là hai service cần lẫn nhau.

## Dấu hiệu rõ nhất của N+1 trong log SQL là gì?
- [x] Cùng một câu truy vấn lặp lại nhiều lần với tham số khác nhau
- [ ] Một truy vấn có nhiều `JOIN` trả về rất nhiều dòng trùng nhau
- [ ] Một truy vấn chạy lâu dù chỉ trả về vài dòng
- [ ] Cùng một câu truy vấn giống hệt cả tham số lặp lại nhiều lần
> Một truy vấn lấy danh sách, rồi mỗi dòng thêm một truy vấn với id khác. Giống cả tham số là do thiếu cache; nhiều dòng trùng là tích Descartes.

## AsSplitQuery giải quyết vấn đề gì?
- [x] Tích Descartes khi Include nhiều danh sách
- [ ] N+1 khi lazy loading trong vòng lặp
- [ ] Truy vấn dài quá giới hạn tham số
- [ ] Kết quả quá lớn để theo dõi hết
> Nó tách một JOIN lớn thành một truy vấn cho mỗi danh sách. Số truy vấn cố định, khác với N+1.

## Phát biểu nào đúng về payload của JWT đã ký?
- [x] Ai có token cũng đọc được, chỉ không sửa được
- [ ] Chỉ bên có khóa ký mới đọc được nội dung
- [ ] Ai có token cũng đọc và sửa được nếu còn hạn
- [ ] Không đọc được vì đã băm bằng SHA-256
> Payload chỉ là base64url; chữ ký chống sửa chứ không giấu nội dung.

## Cách chuẩn để chống thanh toán hai lần khi client gửi lại yêu cầu?
- [x] Idempotency key lưu với ràng buộc duy nhất
- [ ] Khóa nút bấm ngay sau lần gửi đầu tiên
- [ ] So người dùng và số tiền trong 5 phút gần nhất
- [ ] Gói lời gọi cổng thanh toán trong transaction
> Mạng có thể tự gửi lại nên phải chặn ở server. So số tiền sẽ chặn nhầm người mua hai lần thật; transaction không hoàn tác được lời gọi ra ngoài.

## Lỗi ném ở middleware đứng trước `UseExceptionHandler`. Kết quả?
- [x] 500 thân rỗng, handler không bắt được
- [ ] Handler vẫn bắt, vì nó bao cả pipeline
- [ ] 500 kèm `ProblemDetails` mặc định
- [ ] Kết nối bị đóng, client không nhận mã nào
> Handler chỉ bắt phần đứng sau nó. Lỗi phía trước rơi tới Kestrel, nơi chỉ trả 500 trơn.

## Ghi header sau khi phản hồi đã bắt đầu gửi thì sao?
- [x] Ném lỗi vì header đã bị khóa
- [ ] Header bị bỏ qua, chỉ có cảnh báo
- [ ] Header được gửi thành trailer cuối thân
- [ ] Phản hồi chuyển sang mã 500
> Header đã đi trước thân nên không sửa được nữa, và mã trạng thái cũng vậy. Trailer phải khai báo riêng.

## Cache dùng chung đăng ký `Singleton` phải bảo đảm gì?
- [x] An toàn đa luồng
- [ ] Bất biến
- [ ] Không giữ trạng thái
- [ ] Tạo trễ
> Mọi request dùng chung một đối tượng. Cache buộc phải có trạng thái và thay đổi được, miễn là truy cập đồng thời vẫn đúng.

## Đọc cấu hình đổi lúc chạy trong một singleton. Dùng gì?
- [x] `IOptionsMonitor<T>`
- [ ] `IOptionsSnapshot<T>`
- [ ] `IOptions<T>`
- [ ] `IOptionsFactory<T>`
> Snapshot là scoped nên không tiêm được vào singleton. `IOptions<T>` chỉ đọc một lần.

## Lớp có 10 tham số constructor thường báo hiệu gì?
- [x] Làm quá nhiều việc
- [ ] Cần gom tham số vào một DTO
- [ ] Nên tiêm `IServiceProvider`
- [ ] Vòng đời đăng ký chưa đúng
> Nên tách trách nhiệm. Gom tham số hay tiêm `IServiceProvider` chỉ giấu số phụ thuộc đi.

## Vòng lặp 100 đơn, mỗi đơn gọi thêm truy vấn lấy khách. Sửa?
- [x] Lấy bằng một truy vấn chiếu sang DTO
- [ ] Thêm `AsNoTracking` vào truy vấn trong vòng lặp
- [ ] Chạy các truy vấn bằng `Task.WhenAll`
- [ ] Thêm index cho khóa ngoại của khách
> Đó là N+1: vấn đề là số lượt đi về. Index làm từng truy vấn nhanh hơn nhưng vẫn 101 truy vấn; `WhenAll` trên một context thì lỗi.

## Cập nhật trạng thái 100.000 đơn mà không cần nạp chúng. Dùng?
- [x] `ExecuteUpdateAsync`
- [ ] `AsNoTracking` rồi `UpdateRange`
- [ ] `SaveChanges` theo lô 1.000 đơn
- [ ] `Attach` từng đơn chỉ có id
> Một câu `UPDATE` ở database, không cần đưa đơn nào vào bộ nhớ. Các cách kia vẫn phải tạo từng đối tượng.

## Đưa chuỗi người dùng vào SQL thô trong EF Core an toàn bằng gì?
- [x] `FromSql` với chuỗi nội suy
- [ ] `FromSqlRaw` với chuỗi nội suy
- [ ] `ExecuteSqlRaw` với `string.Format`
- [ ] Tự nhân đôi dấu nháy đơn
> `FromSql` biến phần nội suy thành tham số. Cùng cú pháp `$"..."` nhưng `FromSqlRaw` nhận một chuỗi đã ghép sẵn.

## Chạy `Migrate()` lúc khởi động trên nhiều máy có rủi ro gì?
- [x] Các máy tranh nhau đổi lược đồ
- [ ] Các máy tạo migration khác nhau
- [ ] Migration chạy lại từ đầu trên mỗi máy
- [ ] Database bị khóa ở chế độ chỉ đọc
> Nên là một bước riêng khi triển khai. Bảng lịch sử giúp không chạy lại từ đầu, nhưng ứng dụng vẫn cần quyền đổi lược đồ và các máy phải chờ nhau.

## `DELETE` cùng một tài nguyên hai lần: lần sau trả 404. Còn idempotent không?
- [x] Còn, vì trạng thái cuối giống nhau
- [ ] Không, vì client nhận hai kết quả khác nhau
- [ ] Không, trừ khi dùng idempotency key
- [ ] Còn, vì 404 không phải lỗi
> Idempotent nói về trạng thái của server. `DELETE` vốn idempotent nên không cần khóa riêng.

## Yêu cầu nhận xong nhưng xử lý mất vài phút. Mã phù hợp?
- [x] 202
- [ ] 201
- [ ] 204
- [ ] 102
> Đã nhận, xử lý sau. 201 là đã tạo xong, 204 là đã làm xong và không có gì để trả.

## Web cùng tên miền với API. Lựa chọn lưu phiên hợp lý?
- [x] Cookie `HttpOnly`, `Secure`, `SameSite`
- [ ] JWT trong `localStorage`, hạn 15 phút
- [ ] Cookie thường, để JavaScript đọc và gửi kèm
- [ ] JWT trong `sessionStorage`, gửi qua header
> JavaScript không đọc được cookie `HttpOnly`, nên XSS không lấy cắp được phiên. Hai kho lưu trữ kia đều đọc được bằng script.

## Client nhận 401 từ API. Hành động nào hợp lý nhất?
- [x] Làm mới token hoặc đăng nhập lại
- [ ] Báo người dùng xin thêm quyền
- [ ] Thử lại y nguyên sau vài giây
- [ ] Sửa dữ liệu rồi gửi lại
> 401 là chưa xác thực được danh tính. Thiếu quyền là 403, dữ liệu sai là 400 hoặc 422.

## Middleware bảo trì trả 503 và không gọi `next`. Đặt nó ở đâu để trang tĩnh vẫn mở được?
- [x] Sau `UseStaticFiles`, trước các endpoint
- [ ] Trước mọi middleware khác trong chuỗi
- [ ] Sau `MapControllers` ở cuối tệp
- [ ] Vị trí nào cũng cho cùng kết quả
> `UseStaticFiles` trả tệp xong là dừng, request khác mới tới middleware bảo trì. Đặt trước tất cả thì trang tĩnh cũng nhận 503.

## `BackgroundService` tạo **một** scope ở đầu `ExecuteAsync` và dùng mãi. Vấn đề là gì?
- [x] `DbContext` sống mãi, tích dần đối tượng
- [ ] Scope tự hết hạn sau vài phút không dùng
- [ ] Container cấm tạo scope ngoài request
- [ ] Mỗi vòng lặp nhận một `DbContext` mới
> Scope sống bao lâu thì service scoped sống bấy lâu: bộ theo dõi phình ra và dữ liệu cũ dần. Tạo scope mới trong **từng** vòng lặp.

## `if (await q.CountAsync() > 0)` trên bảng lớn nên đổi thành gì?
- [x] `if (await q.AnyAsync())`
- [ ] `if ((await q.ToListAsync()).Any())`
- [ ] `if (await q.LongCountAsync() > 0)`
- [ ] `if (q.AsEnumerable().Any())`
> `AnyAsync` dịch thành `EXISTS`, gặp dòng đầu tiên là dừng. `ToListAsync` còn tải hết các dòng về bộ nhớ.

## Dùng `xmin` làm cột phiên bản, bắt được `DbUpdateConcurrencyException`. Cách xử lý nào **sai**?
- [x] Bắt lỗi rồi bỏ qua, trả 200
- [ ] Trả 409 để người dùng tải lại
- [ ] Đọc lại dữ liệu rồi thử lại có giới hạn
- [ ] Cho người dùng xem khác biệt để chọn
> Lỗi này nghĩa là thay đổi **chưa** được lưu. Nuốt lỗi khiến người dùng tưởng đã lưu xong.

## API danh sách nhận `pageSize` từ client. Thiếu bước nào thì dễ bị làm sập nhất?
- [x] Chặn mức tối đa ở server
- [ ] Trả tổng số trang trong header
- [ ] Đặt giá trị mặc định là 20
- [ ] Kiểm tra số trang bắt đầu từ 1
> Gửi `pageSize=10000000` là server cố tải cả bảng. Giá trị mặc định chỉ có tác dụng khi client không gửi gì.

## Đổi tên trường JSON `name` thành `fullName` trong API đang có nhiều client. Cách an toàn?
- [x] Trả cả hai trường một thời gian rồi mới bỏ
- [ ] Đổi ngay, vì client sẽ tự nhận trường mới
- [ ] Đổi ngay và báo mã 301 cho client cũ
- [ ] Giữ mã 200 nên không ảnh hưởng client
> Đổi tên là thay đổi phá vỡ: client cũ đọc `name` sẽ không thấy gì. Thêm trường mới thì không vỡ, rồi bỏ trường cũ theo lịch đã báo.

## Lấy `userId` từ đâu khi xử lý `POST /orders` của người đang đăng nhập?
- [x] Từ claim của danh tính đã xác thực
- [ ] Từ trường `userId` trong thân request
- [ ] Từ tham số `userId` trên đường dẫn
- [ ] Từ header `X-User-Id` do client gửi
> Mọi thứ client tự điền đều sửa được, nên có thể đặt đơn dưới tên người khác. Claim đã được server kiểm tra cùng phiên hoặc token.
