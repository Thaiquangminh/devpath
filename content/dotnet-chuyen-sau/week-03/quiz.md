---
title: Test tuần 3: Chẩn đoán ứng dụng đang chạy
---

## Việc nên làm trước khi khởi động lại một API đang treo?
- [x] Lấy dump hoặc stack của một máy để giữ bằng chứng
- [ ] Rút máy đó khỏi cân bằng tải rồi khởi động lại
- [ ] Ghi lại giờ xảy ra để tra log sau
- [ ] Bật log mức Debug rồi chờ treo lần nữa
> Khởi động lại làm mất toàn bộ trạng thái cần để tìm nguyên nhân. Rút khỏi cân bằng tải là tốt, nhưng phải lấy bằng chứng trước đã.

## Dấu hiệu đáng tin của rò rỉ bộ nhớ trong .NET?
- [x] Heap sau mỗi lần dọn gen 2 vẫn tăng đều khi tải ổn định
- [ ] Bộ nhớ tiến trình tăng rồi không giảm khi hết tải
- [ ] Gen 2 chạy thường xuyên hơn lúc mới khởi động
- [ ] Heap ngay trước mỗi lần dọn gen 2 cao dần
> Bộ nhớ cao có thể chỉ vì GC chưa cần trả lại. Phải nhìn phần **còn sống** sau khi dọn, không nhìn lúc trước khi dọn.

## Lệnh nào cho biết ai đang giữ một đối tượng?
- [x] gcroot
- [ ] `dumpobj`
- [ ] `dumpheap -type`
- [ ] `objsize`
> `gcroot` in chuỗi tham chiếu từ gốc tới đối tượng. `dumpobj` thì xem nội dung, tức là nó giữ ai chứ không phải ai giữ nó.

## Trong flame graph CPU nên tìm gì?
- [x] Khối có bề ngang rộng
- [ ] Chồng khối cao nhất
- [ ] Khối xuất hiện ở nhiều chỗ
- [ ] Khối ngoài cùng bên trái
> Bề ngang là tỉ lệ thời gian CPU. Vị trí trái phải không có ý nghĩa thời gian.

## Hàm async treo mà mọi stack luồng đều sạch thì dùng lệnh nào?
- [x] dumpasync
- [ ] `threads`
- [ ] `threadpool`
- [ ] `parallelstacks`
> Hàm async đang chờ không giữ luồng nào, nên mọi lệnh nhìn từ phía luồng đều không thấy.

## ReDoS là gì?
- [x] Biểu thức chính quy quay lui bùng nổ khi gặp chuỗi độc hại
- [ ] Người dùng gửi mẫu regex của họ để dò dữ liệu trong hệ thống
- [ ] Chuỗi quá dài làm regex đọc hết bộ nhớ của tiến trình
- [ ] Nhiều request cùng dịch một biểu thức nên nghẽn CPU
> Mẫu là của mình, chỉ **dữ liệu** là độc hại, và chuỗi vài chục ký tự đã đủ. Dùng `NonBacktracking`, giới hạn độ dài và thời gian.

## Vì sao không gắn user_id làm nhãn metric?
- [x] Tạo quá nhiều chuỗi thời gian
- [ ] Làm lộ danh tính người dùng
- [ ] Metric chỉ nhận nhãn kiểu số
- [ ] Không tính được p99 theo nhãn
> Mỗi tổ hợp nhãn là một chuỗi riêng; để id ở trace và log. Lộ danh tính cũng đáng lo, nhưng log và trace cũng có nên không phải lý do riêng.

## Một cảnh báo gọi người trực dậy phải thỏa điều gì?
- [x] Cần người xử lý ngay và phản ánh ảnh hưởng tới người dùng
- [ ] Dựa trên tài nguyên sắp cạn, để kịp xử lý trước khi hỏng
- [ ] Đã lặp lại nhiều lần trong tuần và chưa có người nhận
- [ ] Có ngưỡng cố định và được mọi đội thống nhất từ trước
> Cảnh báo không cần hành động ngay làm người trực quen bỏ qua. Tài nguyên cạn dần thì báo trong giờ làm việc.

## CPU cao, muốn biết hàm nào tốn. Công cụ?
- [x] `dotnet-trace`
- [ ] `dotnet-counters`
- [ ] `dotnet-stack`
- [ ] `dotnet-dump`

> Rồi mở flame graph. `dotnet-stack` là một khoảnh khắc, không nói hàm nào tốn nhiều **thời gian**.

## Hai bản gcdump cho thấy `OrderView` tăng đều. Bước tiếp?
- [x] Dùng `gcroot` xem ai giữ nó
- [ ] Tìm chỗ `new OrderView` nhiều nhất
- [ ] Lấy thêm bản gcdump thứ ba
- [ ] Gọi `dumpobj` từng đối tượng

> Tạo nhiều không phải là lỗi, không được **thả ra** mới là lỗi. Tìm chuỗi tham chiếu từ gốc.

## Tiến trình sập lúc 3 giờ sáng, không ai kịp lấy dump. Lần sau?
- [x] Bật tự ghi dump khi sập
- [ ] Chạy `dotnet-trace` liên tục
- [ ] Tăng thời hạn giữ log
- [ ] Lấy dump định kỳ mỗi giờ

> Đặt `DOTNET_DbgEnableMiniDump=1` và gắn ổ đĩa bền. Dump định kỳ thì làm tiến trình dừng nhiều lần mà vẫn lỡ khoảnh khắc sập.

## Vì sao nhiều ngoại lệ bị bắt rồi bỏ qua vẫn là vấn đề?
- [x] Ném và bắt ngoại lệ rất tốn
- [ ] Chúng làm `finally` không chạy
- [ ] Chúng giữ tham chiếu tới stack mãi
- [ ] Chúng luôn được ghi vào log hệ thống

> Mỗi lần ném phải dựng stack trace và lần ngược stack, tốn hơn trả giá trị hàng trăm lần. Đừng dùng làm luồng điều khiển.

## Hai luồng mỗi bên giữ một khóa và chờ khóa kia. Lệnh thấy được?
- [x] `syncblk`
- [ ] `dumpasync`
- [ ] `threadpool`
- [ ] `clrthreads`

> `syncblk` cho biết ai giữ khóa nào. `dumpasync` dành cho hàm async đang chờ, không phải `lock`.

## `MemoryCache` không đặt giới hạn, khóa theo từ khóa tìm kiếm. Rủi ro?
- [x] Bộ nhớ tăng không có trần
- [ ] Tra cứu chậm dần khi có nhiều mục
- [ ] Mục cũ trả về sau khi dữ liệu đã đổi
- [ ] Hai từ khóa gần giống dùng chung kết quả

> Bộ nhớ tăng không có trần vì từ khóa là vô hạn. Dữ liệu cũ là chuyện của hạn dùng, có cả khi đã đặt giới hạn.

## Muốn gắn `order_id` để tìm sự cố của một đơn. Đặt ở đâu?
- [x] Trace và log
- [ ] Nhãn metric, có giới hạn
- [ ] Tên của span
- [ ] Exemplar trong tên metric

> Metric không chịu được độ đa dạng cao, và tên span cũng nên ít giá trị. Đặt `order_id` làm thuộc tính của span và trường của log.

## CPU 100% một nhân, stack luồng đó đứng trong `while (!done) { }`. Sửa?
- [x] Chờ bằng tín hiệu thay vì quay vòng
- [ ] Đánh dấu `done` là `volatile`
- [ ] Thêm `Thread.Yield()` trong vòng
- [ ] Chạy vòng lặp bằng `Task.Run`

> Ví dụ `TaskCompletionSource` hay `Channel`. `volatile` giúp thấy giá trị mới nhưng vẫn đốt CPU trong lúc chờ.

## Log viết `$"Đơn {id} lỗi"`. Mất gì?
- [x] Trường `id` để lọc
- [ ] Mức log
- [ ] Stack trace
- [ ] Tên lớp ghi log

> Chỉ còn một chuỗi phẳng, muốn lọc theo đơn thì phải tìm chữ. Các phần kia vẫn được ghi đủ.

## Cảnh báo nên dựa trên điều gì?
- [x] Điều người dùng cảm nhận được
- [ ] Mức dùng CPU và bộ nhớ
- [ ] Số ngoại lệ được ném ra
- [ ] Lưu lượng so với tuần trước

> Tỉ lệ lỗi và độ trễ. Tài nguyên và số ngoại lệ dùng để tìm nguyên nhân sau khi đã có cảnh báo.

## `dotnet-gcdump` trên máy đang phục vụ có ảnh hưởng gì?
- [x] Gây một lần GC gen 2
- [ ] Dừng tiến trình tới khi ghi xong toàn bộ RAM
- [ ] Bật ghi sự kiện cấp phát từ đó về sau
- [ ] Làm các hàm quay về Tier 0

> Nó ép một lần GC gen 2 để đi qua các đối tượng còn sống. Ghi toàn bộ RAM là dump đầy đủ.

## `CancellationTokenRegistration` trên token sống suốt đời ứng dụng mà không dispose. Hậu quả?
- [x] Đối tượng trong callback bị giữ mãi
- [ ] Callback chạy nhiều lần khi token bị hủy
- [ ] Token không hủy được nữa
- [ ] Callback chạy khi đối tượng đã bị dọn

> Token sống mãi nên danh sách callback của nó cũng vậy. Mỗi request thêm một mục là một kiểu rò rỉ hay gặp.

## API chậm dần suốt tuần, khởi động lại thì nhanh. Hai nhóm nguyên nhân nên nghĩ tới trước?
- [x] Bộ nhớ hoặc luồng tích lũy dần
- [ ] Truy vấn thiếu index hoặc mạng chậm
- [ ] JIT chưa tối ưu hoặc cache còn trống
- [ ] Cấu hình sai hoặc bản phát hành lỗi
> Khởi động lại mà khỏi nghĩa là trạng thái **trong tiến trình** hỏng dần. Thiếu index thì khởi động lại vẫn chậm; JIT và cache trống thì chậm lúc mới chạy.

## Cả tuần sau khi khởi động lại, không ai biết vì sao API từng treo. Sai ở quy trình nào?
- [x] Không giữ stack hoặc dump trước khi khởi động lại
- [ ] Không bật log mức Debug từ đầu trên mọi máy
- [ ] Không tăng tài nguyên ngay khi thấy treo
- [ ] Không để máy treo cho tới khi tìm ra lỗi
> Lấy stack mất vài giây. Phục vụ người dùng vẫn là ưu tiên, nên giữ một máy đã rút khỏi tải để điều tra, không phải để cả hệ thống treo.

## Đoạn này rò rỉ ở đâu, biết `lifetime` là singleton?
```csharp
class Report(IHostApplicationLifetime lifetime)
{
    byte[] _data = new byte[1_000_000];
    public void Run() =>
        lifetime.ApplicationStopping.Register(() => Save(_data));
}
```
- [x] Callback giữ `Report` tới khi ứng dụng tắt
- [ ] `_data` nằm trong LOH nên không dọn được
- [ ] `lifetime` bị giữ bởi từng `Report`
- [ ] `Register` tạo một luồng mới mỗi lần gọi
> Token sống suốt đời ứng dụng giữ callback, callback giữ `this`. Giữ kết quả của `Register` rồi `Dispose` khi xong. LOH vẫn được dọn cùng gen 2.

## Trace cho thấy `GET /orders` mất 900 ms, gồm 60 span truy vấn nối tiếp, mỗi span 12 ms. Bệnh gì?
- [x] N+1: truy vấn trong vòng lặp
- [ ] Thiếu index trên bảng đơn hàng
- [ ] Pool kết nối quá nhỏ
- [ ] Database quá tải nên trả lời chậm
> Từng truy vấn 12 ms là nhanh, vấn đề là **số lượng**. Thiếu index thì một span dài; cạn pool thì có khoảng chờ trước span.

## Trace cho thấy 800 ms trống trước span truy vấn đầu tiên, truy vấn chỉ 5 ms. Nên nghi gì?
- [x] Chờ lấy kết nối hoặc chờ luồng rảnh
- [ ] Truy vấn trả về quá nhiều dòng
- [ ] Mạng tới người dùng bị chậm
- [ ] Câu lệnh SQL chưa được chuẩn bị trước
> Khoảng trống là thời gian không ai đo: chờ pool kết nối, chờ khóa, cạn luồng. Kích thước kết quả và mạng tới người dùng nằm **sau** truy vấn.

## Metric `orders.created` gắn nhãn `channel` (3 giá trị), `city` (60) và `sku` (20.000). Nên bỏ nhãn nào?
- [x] `sku`
- [ ] `channel`
- [ ] `city`
- [ ] Không cần bỏ, vì mỗi nhãn đều hữu hạn
> 3 × 60 × 20.000 = 3,6 triệu chuỗi, bỏ `sku` còn 180. Hữu hạn chưa đủ, phải là **tích** đủ nhỏ. Số liệu theo mã hàng nên lấy từ database.

## Cảnh báo tỉ lệ lỗi trên 1% kêu lúc 3 giờ sáng vì 1 trong 40 request lỗi. Sửa quy tắc thế nào?
- [x] Thêm điều kiện số request tối thiểu
- [ ] Nâng ngưỡng lên 10% cho cả ngày
- [ ] Tắt cảnh báo vào ban đêm
- [ ] Đổi sang cảnh báo theo CPU
> Ít mẫu thì tỉ lệ nhảy mạnh. Nâng ngưỡng chung làm ban ngày bỏ lọt sự cố thật, tắt ban đêm thì mất luôn sự cố lúc đó.

## Hàm A `lock (x)` rồi `lock (y)`, hàm B `lock (y)` rồi `lock (x)`. Vì sao test chạy cả nghìn lần vẫn qua?
- [x] Chỉ kẹt khi hai bên xen nhau đúng lúc
- [ ] Runtime tự phát hiện và nhả một khóa
- [ ] Hai khóa khác nhau thì không thể kẹt
- [ ] Test chạy bản Debug nên khóa không có tác dụng
> Mỗi bên phải giữ xong khóa đầu trước khi bên kia lấy khóa sau. .NET không tự gỡ deadlock như PostgreSQL. Sửa bằng một thứ tự lấy khóa duy nhất.
