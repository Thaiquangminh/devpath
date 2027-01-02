---
title: Test tuần 4: Refactoring, mã cũ và code review
---

## Tệp `Pricing.cs` rất rối, hai năm không ai sửa. Tuần tới bạn phải thêm một loại phí vào đó. Khi nào refactor?
- [x] Ngay trước khi thêm phí, đủ cho phần sắp chạm vào
- [ ] Không bao giờ, vì tệp đó đã ổn định suốt hai năm
- [ ] Sau khi thêm phí, trong một sprint dọn dẹp riêng
- [ ] Ngay hôm nay, làm sạch cả tệp trước khi có yêu cầu
> Chi phí đọc chỉ phát sinh khi có người sửa. Làm trước thay đổi thì chính thay đổi đó dễ hơn.

## Một hàm có bốn tham số `street, ward, district, city` luôn đi cùng nhau ở 12 nơi. Cách sửa?
- [ ] Đổi thành mảng `string[]` bốn phần tử
- [x] Gom thành `record Address`
- [ ] Đặt giá trị mặc định cho cả bốn
- [ ] Nối thành một chuỗi cách nhau dấu phẩy
> Nhóm dữ liệu luôn đi cùng là một khái niệm chưa có tên. Mảng chuỗi làm mất tên và cho phép đảo thứ tự.

## Bạn đổi `throw new InvalidOperationException()` thành `throw new OrderException()` trong PR refactor. Cần kiểm tra gì?
- [ ] Nơi nào đang gọi constructor của `Order`
- [ ] Tên ngoại lệ mới có đúng quy ước đặt tên không
- [ ] Ngoại lệ mới có chạy nhanh hơn loại cũ không
- [x] Nơi nào đang bắt `InvalidOperationException`
> Loại ngoại lệ là một phần của hành vi. Một `catch` ở xa sẽ im lặng ngừng hoạt động.

## Dời lời gọi gửi email từ **sau** `SaveChanges` lên **trước** để gom mã. Hành vi mới nguy hiểm thế nào?
- [ ] Email được gửi hai lần cho mỗi đơn hàng
- [ ] `SaveChanges` không còn mở transaction nữa
- [x] Lưu lỗi thì khách vẫn nhận email xác nhận
- [ ] Email gửi chậm hơn vì phải chờ database
> Thứ tự tác dụng phụ là hành vi. So khớp giá trị trả về không bắt được, phải rà bằng mắt hoặc ghi lại trình tự gọi.

## Trong lớp cũ, `Guid.NewGuid()` nằm trong mã đơn được in ra. Cách nào giữ được khả năng phát hiện "hai chỗ phải cùng một mã"?
- [ ] Thay mọi GUID bằng cùng một nhãn `<guid>`
- [ ] Xóa các dòng có chứa GUID khỏi kết quả
- [ ] Chỉ so độ dài của kết quả thay cho nội dung
- [x] Đánh số lại theo thứ tự gặp: `<id-1>`, `<id-2>`
> Nhãn chung làm hai mã khác nhau trông giống nhau. Đánh số theo thứ tự giữ lại quan hệ bằng nhau.

## Muốn thêm ghi nhật ký quanh một phương thức cũ không kiểm thử được, không sửa bên trong nó. Kỹ thuật nào?
- [ ] Tách hàm cũ thành nhiều hàm nhỏ rồi chèn vào giữa
- [ ] Chép hàm cũ thành hai bản, trong đó một bản có ghi nhật ký
- [ ] Dùng kiểm thử đặc tả để thay cho việc ghi nhật ký
- [x] Đổi tên hàm cũ, hàm mới cùng tên gọi nó rồi ghi nhật ký
> Đó là "wrap method". Nơi gọi không đổi và phần ruột cũ không bị chạm vào.

## Lớp con `TestableX` ghi đè `protected virtual DateTime Now()`. Ai nên biết tới lớp con này?
- [x] Chỉ dự án kiểm thử
- [ ] Cấu hình DI của production
- [ ] Mọi lớp cần đọc giờ
- [ ] Trang cài đặt của người dùng
> Nó chỉ để chen đồ giả. Nếu production cần đồng hồ khác thì truyền `TimeProvider`.

## Chạy kiểm thử đặc tả trên máy bạn xanh, trên CI đỏ ở chỗ ngày và dấu phẩy thập phân. Nguyên nhân hay gặp?
- [ ] CI dùng ít nhân CPU hơn máy của bạn
- [x] Văn hóa và múi giờ của hai máy khác nhau
- [ ] Bản duyệt chưa được build ở chế độ Release
- [ ] CI không đọc được tệp có dấu tiếng Việt
> Mã cũ dùng ngầm thiết lập của máy. Đây cũng là lỗi thật nếu server production đổi vùng.

## Branch by abstraction: interface chép nguyên 30 phương thức của thư viện cũ. Hậu quả?
- [x] Cài đặt mới phải giả vờ giống thư viện cũ
- [ ] Nơi gọi không biên dịch được với interface đó
- [ ] Không dùng cờ cấu hình để chuyển đổi được
- [ ] Thư viện cũ không còn xóa được khỏi dự án
> Interface nên nói điều nơi gọi cần, thường chỉ vài phương thức. Nhờ vậy cài đặt mới tự do làm theo cách của nó.

## So song song báo lệch 0,4%, tất cả ở đơn có đúng 0,5 kg lẻ. Nghi ngờ đầu tiên?
- [x] Hai bản dùng quy tắc làm tròn khác nhau
- [ ] Hai bản đọc hai database khác nhau
- [ ] Tỉ lệ lấy mẫu của bản mới quá thấp
- [ ] Bản mới chạy chậm hơn nên trả số cũ
> Lệch tập trung ở điểm giữa là dấu vết của làm tròn. `Math.Round` mặc định về số chẵn.

## 12 chỗ dùng một API cũ, không dự kiến thêm. Nên viết codemod Roslyn không?
- [ ] Có, vì sửa tay luôn sinh lỗi gõ
- [ ] Có, để lần sau có sẵn công cụ
- [ ] Không, Roslyn không sửa được mã C#
- [x] Không, sửa tay nhanh hơn
> Codemod đáng khi có hàng trăm chỗ hoặc phải chạy lại nhiều lần. 12 chỗ mất khoảng 15 phút.

## CI dùng mốc nợ theo tệp. Bạn đổi tên `Report.cs` có 5 vi phạm thành `SalesReport.cs`. CI sẽ nói gì nếu công cụ không biết về đổi tên?
- [ ] Không có gì, vì tổng không đổi
- [x] Lỗi: tệp mới có 5 vi phạm
- [ ] Giảm 5, tự cập nhật mốc về 0
- [ ] Không build được vì thiếu tệp cũ
> Mốc khóa theo đường dẫn, tệp lạ có mốc 0. Chuyển dòng mốc sang tên mới trong cùng PR, người review thấy rõ.

## Xóa overload `Send(string)` và thay bằng `Send(string, int retries = 3)` trong thư viện nội bộ phát hành dạng NuGet. Đội khác thấy gì khi chỉ cập nhật DLL lúc chạy?
- [ ] Mã cũ tự dùng `retries = 3`
- [ ] Cảnh báo CS0618 lúc chạy
- [ ] Mã cũ chạy với `retries = 0`
- [x] `MissingMethodException` ở nơi gọi cũ
> Build lại thì nguồn vẫn tương thích, nhưng bản đã biên dịch tìm đúng chữ ký cũ. Giữ overload cũ để tránh.

## Trong PR có `return items.Select(x => Expensive(x));` và nơi gọi duyệt kết quả ba lần. Góp ý đúng?
- [x] `Expensive` chạy ba lượt, nên `ToList()` một lần
- [ ] `Select` không dùng được với hàm tốn thời gian
- [ ] Đổi sang `foreach` để tránh cấp phát lambda
- [ ] Không có gì, LINQ nhớ kết quả sau lần đầu
> LINQ trì hoãn và không nhớ kết quả. Ai trả `IEnumerable` nên nghĩ tới việc nó bị duyệt nhiều lần.

## PR sửa lỗi có dòng `catch (Exception ex) { throw ex; }`. Điều gì bị mất?
- [ ] Nội dung thông báo của ngoại lệ gốc
- [x] Nơi lỗi xảy ra ban đầu trong stack trace
- [ ] Loại của ngoại lệ gốc khi bắt ở trên
- [ ] Ngoại lệ bên trong `InnerException`
> Dùng `throw;` để giữ nguyên, hoặc bỏ hẳn khối `catch` nếu nó không làm gì thêm.

## Người viết PR nói "mã do AI sinh, chạy được rồi". Yêu cầu hợp lý của người review?
- [ ] Viết lại toàn bộ bằng tay trước khi được duyệt
- [ ] Ghi chú "AI" để được review theo chuẩn nhẹ hơn
- [x] Giải thích được từng quyết định như mã tự viết
- [ ] Chạy thêm một AI khác duyệt thay cho người
> Chuẩn không đổi theo nguồn gốc của mã. Người gửi PR chịu trách nhiệm cho nó lúc 2 giờ sáng.
