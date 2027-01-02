---
title: Test tuần 1: C# nâng cao làm nền cho thiết kế
---

## Record có thuộc tính `ImmutableArray<string> Tags`. Hai đối tượng tạo từ hai mảng riêng có cùng nội dung. So `==` ra gì?
- [ ] `true`
- [ ] Ném ngoại lệ
- [ ] Không biên dịch
- [x] `false`
> `ImmutableArray` so theo mảng bên trong, không theo từng phần tử. Nó chữa được việc sửa nhầm nhưng không chữa được so bằng.

## Đơn hàng nháp chưa có địa chỉ, đơn đã đặt luôn có. Mô hình nào để trình biên dịch giúp nhiều nhất?
- [x] Hai kiểu `DraftOrder` và `PlacedOrder`
- [ ] Một kiểu với `string? Address` và chú thích
- [ ] Một kiểu với `string Address = ""` mặc định
- [ ] Một kiểu với cờ `bool HasAddress` đi kèm
> Hàm giao hàng nhận `PlacedOrder` thì không thể gọi với đơn nháp. Ba cách còn lại đều cần người gọi tự nhớ kiểm tra.

## Cột `status` kiểu số trong database có giá trị 9, enum trong mã chỉ có 0 tới 3. Ép kiểu sang enum cho gì?
- [ ] `InvalidCastException` lúc đọc dữ liệu
- [ ] Giá trị đầu tiên của enum
- [x] Giá trị enum không tên, không có lỗi
- [ ] Giá trị gần nhất là 3
> Enum chấp nhận mọi số của kiểu nền. Kiểm tra bằng `Enum.IsDefined` ở ranh giới và ném lỗi ở nhánh `_`.

## Thêm trạng thái mới vào cây record. Cách nào khiến **mọi nơi xử lý** không biên dịch được cho tới khi sửa?
- [ ] Đánh dấu mọi lớp con là `sealed`
- [ ] Thêm nhánh `_` ném `UnreachableException`
- [x] Gọi qua hàm `Match` có một tham số mỗi loại
- [ ] Khai báo lớp cha là `abstract`
> `Match` thêm tham số nên mọi lời gọi cũ thiếu đối số. Nhánh `_` chỉ báo lúc chạy.

## Lớp `Box<T>` có phương thức `T Get()`. Vì sao `Box<Cat>` vẫn không gán được cho `Box<Animal>`?
- [ ] `Get` phải là phương thức `virtual`
- [x] Lớp không hỗ trợ biến thiên
- [ ] `Box<T>` thiếu ràng buộc `class`
- [ ] `Cat` phải cài đặt `Box<Animal>`
> Chỉ interface và delegate khai báo được `out`. Tách `interface IBox<out T>` rồi gán qua nó.

## Đoạn mã nào cần generic thật sự?
- [ ] Hàm nhận một `T` là `Exception` và ghi log
- [ ] Hàm nhận một `T` là `Stream` và đóng nó lại
- [x] Hàm nhận danh sách `T` và trả phần tử lớn nhất kiểu `T`
- [ ] Hàm nhận `T` là `Order` và trả tổng tiền
> Ở trường hợp đầu `T` nối tham số với kết quả. Ba hàm kia chỉ cần kiểu lớp cha ở tham số.

## Gán `object[] x = new string[1]; x[0] = new object();`. Khi nào biết lỗi?
- [ ] Lúc biên dịch, ở dòng gán mảng
- [ ] Lúc chạy, ở dòng gán mảng
- [x] Lúc chạy, ở dòng ghi phần tử
- [ ] Không bao giờ, mảng nhận được phần tử
> Mảng hiệp biến từ phiên bản đầu nên phép gán mảng hợp lệ. Mỗi lần ghi phải kiểm tra kiểu thật.

## Ứng dụng server CPU tăng đều mỗi ngày dù lưu lượng không đổi, khởi động lại thì hết. Nghi gì trong mã dùng event?
- [ ] Event bị gọi từ nhiều luồng cùng lúc
- [x] Người nghe cộng dồn vì không hủy đăng ký
- [ ] Người nghe đầu tiên ném lỗi mỗi lần gọi
- [ ] Delegate bị biên dịch lại sau mỗi lần gọi
> Mỗi lần phát phải gọi ngày càng nhiều hàm. Đếm bằng `GetInvocationList().Length` để xác nhận.

## Hàm trả `IEnumerable<Order>` từ trong khối `using var db = ...` bằng `return db.Orders.Where(...)`. Nơi gọi duyệt thì sao?
- [ ] Chạy đúng, truy vấn đã có kết quả sẵn
- [x] Lỗi vì `db` đã bị hủy
- [ ] Trả danh sách rỗng mà không báo lỗi
- [ ] Chạy đúng nhưng không theo dõi thay đổi
> Truy vấn chỉ chạy lúc duyệt, khi đó khối `using` đã kết thúc. Gọi `ToList()` bên trong hoặc để nơi gọi giữ `db`.

## Biến `count` tăng trong `Select(x => { count++; return x; })`, không ai duyệt kết quả. `count` bằng mấy với nguồn 5 phần tử?
- [ ] 5
- [ ] 1
- [x] 0
- [ ] 10
> LINQ lười: không duyệt thì không chạy. Duyệt hai lần sẽ là 10, vì vậy đừng để tác dụng phụ trong `Select`.

## `IAsyncEnumerable` gói API phân trang 100 dòng mỗi trang. Nơi dùng lấy 150 phần tử đầu. API bị gọi mấy lần?
- [x] 2
- [ ] 1
- [ ] 150
- [ ] Tới hết mọi trang
> Trang kế chỉ tải khi cần. 150 phần tử nằm trong hai trang đầu.

## Thiếu `[EnumeratorCancellation]` ở tham số token của iterator bất đồng bộ. Hậu quả?
- [ ] Hàm không biên dịch được vì thiếu thông tin
- [ ] Mọi lời gọi bị hủy ngay từ phần tử đầu
- [ ] Token bị dùng chung giữa nhiều người duyệt
- [x] Token từ `WithCancellation` không tới được thân hàm
> Trình biên dịch chỉ cảnh báo. Nơi dùng tưởng đã hủy nhưng lời gọi mạng vẫn chạy tới cùng.

## Vì sao attribute không hợp để chứa luật giảm giá theo khách hàng?
- [x] Chỉ nhận hằng số, không dùng được service
- [ ] Attribute bị xóa khi build bản Release
- [ ] Attribute chỉ gắn được vào phương thức
- [ ] Attribute chạy trước constructor của lớp
> Luật nghiệp vụ cần dữ liệu và cần kiểm thử. Attribute chỉ nên mô tả cấu trúc.

## `GetProperties()` quyết định thứ tự cột của tệp gửi đối tác. Cách làm chắc chắn?
- [ ] Tin rằng thứ tự luôn theo mã nguồn
- [ ] Sắp theo tên rồi báo đối tác đổi theo
- [x] Khai báo số thứ tự ngay trong attribute
- [ ] Chạy thử một lần rồi ghi lại thứ tự
> Tài liệu không cam kết thứ tự trả về. Hợp đồng với bên ngoài phải nằm rõ trong mã.

## Ứng dụng console ngắn hạn khởi động mất 4 giây, hồ sơ cho thấy phần lớn nằm ở `Expression.Compile`. Hướng xử lý tốt nhất?
- [ ] Gọi `Compile()` trên nhiều luồng hơn
- [ ] Tăng bộ nhớ tối đa cho tiến trình
- [x] Chuyển sang mã sinh lúc biên dịch
- [ ] Bọc mỗi lời gọi trong `Task.Run`
> Chi phí nằm ở số kiểu phải dựng mỗi lần khởi động. Mã sinh sẵn đưa nó về lúc build.

## Đồng nghiệp muốn gộp ba hàm gần giống nhau ở ba module thành một hàm generic. Nên hỏi gì trước?
- [ ] Chúng có cùng số dòng mã không
- [ ] Chúng có do cùng một người viết không
- [ ] Chúng có nằm trong cùng một tệp không
- [x] Chúng có thay đổi vì cùng một lý do không
> Giống nhau tình cờ thì sẽ rẽ nhánh, và hàm chung sẽ mọc đầy tham số. Trừu tượng sai khó gỡ hơn mã lặp.
