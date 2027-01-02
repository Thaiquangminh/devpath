---
title: Test tuần 1: C# và .NET cốt lõi
---

## Phát biểu nào đúng về nơi lưu của struct?
- [x] Phụ thuộc vào thứ chứa nó; là trường của class thì nằm trên heap
- [ ] Nằm trên stack vì là kiểu giá trị, trừ khi quá 85.000 byte
- [ ] Nằm trên heap nếu khai báo bằng `new`, trên stack nếu không
- [ ] Nằm trên stack khi là biến cục bộ, kể cả khi bị lambda bắt
> Biến cục bộ thường ở stack, còn phần tử mảng, trường của class hay biến bị lambda bắt thì ở heap. `new` với struct không quyết định nơi lưu.

## Ghi đè Equals mà quên GetHashCode gây hậu quả gì?
- [x] Dictionary và HashSet có thể không tìm thấy khóa bằng nhau
- [ ] Dictionary vẫn đúng nhưng tra chậm vì phải so tuần tự
- [ ] Toán tử `==` và `Equals` cho hai kết quả khác nhau
- [ ] `Distinct` bỏ nhầm các phần tử không bằng nhau
> Hai đối tượng bằng nhau phải có cùng mã băm; khác mã băm thì vào ngăn khác và không bao giờ được so. Chậm là khi mọi mã băm giống nhau.

## Gọi phương thức được khai báo bằng new ở lớp con thông qua biến kiểu cha thì chạy bản nào?
- [x] Bản của lớp cha
- [ ] Bản của lớp con
- [ ] Bản của lớp con nếu lớp cha `virtual`
- [ ] Lỗi biên dịch vì gọi mơ hồ
> `new` chỉ che phương thức theo kiểu khai báo của biến; chỉ `override` mới thay thế khi gọi đa hình.

## Lợi ích chính của async trên máy chủ web là gì?
- [x] Không giữ luồng khi chờ I/O nên phục vụ được nhiều yêu cầu hơn
- [ ] Mỗi yêu cầu xong sớm hơn vì I/O chạy trên luồng riêng của nó
- [ ] Tận dụng nhiều nhân CPU cho phần tính toán trong yêu cầu
- [ ] Giảm số kết nối database vì chúng được trả lại khi đang chờ
> Từng yêu cầu không nhanh hơn, nhưng khả năng chịu tải tăng. Khi chờ I/O không có luồng nào bị giữ, kể cả luồng riêng.

## Vì sao tránh async void?
- [x] Nơi gọi không chờ được và ngoại lệ có thể làm sập tiến trình
- [ ] Mã chạy trên luồng gọi nên giao diện bị đứng khi chờ
- [ ] Ngoại lệ bị gói trong Task mà không ai đọc tới
- [ ] Trình biên dịch bỏ qua `await` bên trong phương thức
> Chỉ nên dùng cho trình xử lý sự kiện giao diện. Ngoại lệ không được gói vào Task nào, nó ném thẳng lên context.

## Vì sao .NET vẫn có thể rò rỉ bộ nhớ?
- [x] Đối tượng không còn cần nhưng vẫn bị tham chiếu nên GC không dọn
- [ ] Hai đối tượng trỏ vòng vào nhau nên GC không dọn được
- [ ] Đối tượng ở gen 2 chỉ được dọn khi tiến trình thoát
- [ ] GC không dọn bộ nhớ của đối tượng có `IDisposable`
> Event chưa hủy đăng ký và cache static là hai thủ phạm hay gặp. GC của .NET dò từ gốc nên tham chiếu vòng không phải vấn đề.

## Gọi ToList() trước Where trên một IQueryable gây ra điều gì?
- [x] Tải toàn bộ dữ liệu về bộ nhớ rồi mới lọc
- [ ] SQL vẫn có `WHERE`, nhưng chạy thêm một lượt để đếm
- [ ] Truy vấn chạy hai lần: một lần đầy đủ, một lần có lọc
- [ ] Dữ liệu được lọc ở database nhưng tracking bị tắt
> Phần sau `ToList` chạy trong bộ nhớ, không dịch sang SQL. Chỉ có một truy vấn, và nó lấy cả bảng.

## Cần khóa một đoạn mã có await bên trong thì dùng gì?
- [x] SemaphoreSlim với WaitAsync
- [ ] `lock` trên một đối tượng `readonly`
- [ ] `Monitor.Enter` rồi `Exit` trong `finally`
- [ ] `Mutex` với `WaitOne` trước `await`
> `lock`, `Monitor` và `Mutex` đều gắn với luồng, mà sau `await` có thể đã sang luồng khác.

## Hàm nhận một `class` rồi gán tham số bằng đối tượng mới, không dùng `ref`. Nơi gọi thấy gì?
- [x] Vẫn là đối tượng cũ
- [ ] Đối tượng mới vừa gán
- [ ] Đối tượng cũ đã bị sửa
- [ ] Biến thành `null`
> Tham chiếu được chép theo giá trị: gán lại không ảnh hưởng nơi gọi, còn sửa thuộc tính thì có.

## `const` trong thư viện đổi giá trị, ứng dụng gọi không biên dịch lại. Ứng dụng thấy gì?
- [x] Giá trị cũ đã chép vào nó
- [ ] Giá trị mới đọc từ thư viện
- [ ] Giá trị cũ tới khi JIT dịch lại
- [ ] Lỗi vì sai chữ ký thư viện
> `const` được chép lúc biên dịch, JIT chỉ thấy con số đã chép. `static readonly` mới được đọc từ thư viện lúc chạy.

## Gọi phương thức bị che bằng `new` qua biến kiểu cha. Bản nào chạy?
- [x] Bản của lớp cha
- [ ] Bản của lớp con
- [ ] Bản nào cũng được
- [ ] Lỗi khi biên dịch
> `new` không tham gia đa hình, nên kiểu khai báo của biến quyết định. Trình biên dịch chỉ cảnh báo khi quên ghi `new`.

## Service tự `new SmtpClient()` bên trong nên khó test. Nguyên tắc nào bị bỏ qua?
- [x] Dependency Inversion
- [ ] Single Responsibility
- [ ] Interface Segregation
- [ ] Liskov Substitution
> Lớp cấp cao phụ thuộc thẳng vào lớp cụ thể thay vì trừu tượng, nên không thay được bằng bản giả.

## `async` có làm một request đơn lẻ xử lý nhanh hơn không?
- [x] Không, nó giúp phục vụ được nhiều hơn
- [ ] Có, vì phần chờ I/O chạy song song
- [ ] Có, nếu máy chủ còn nhân CPU rảnh
- [ ] Không, nó chỉ giúp mã dễ đọc hơn
> Lợi ích là không giữ luồng khi chờ. Các việc trong một request vẫn nối tiếp, trừ khi chủ động chạy đồng thời.

## `Task.WhenAll` có hai tác vụ cùng lỗi, `await` ném gì?
- [x] Lỗi đầu tiên
- [ ] `AggregateException`
- [ ] Lỗi xảy ra sau cùng
- [ ] Cả hai, lần lượt
> `await` chỉ ném một lỗi. Muốn xem đủ thì đọc `task.Exception`; `AggregateException` chỉ hiện ra khi dùng `.Wait()` hoặc `.Result`.

## Chạy hai truy vấn song song trên cùng một `DbContext` thì sao?
- [x] Lỗi vì context không an toàn đa luồng
- [ ] Chạy được nhưng thay đổi có thể ghi đè nhau
- [ ] EF xếp hàng nên thời gian bằng chạy tuần tự
- [ ] Chạy được nếu cả hai truy vấn đều chỉ đọc
> EF ném `InvalidOperationException` cả với truy vấn chỉ đọc. Cần hai context riêng.

## Thư viện dùng chung `await` mà không cần quay lại context cũ. Thêm gì?
- [x] `ConfigureAwait(false)`
- [ ] `Task.Yield()`
- [ ] `Task.Run` bao ngoài
- [ ] `ContinueWith` không context
> Chủ yếu dành cho thư viện. `Task.Run` đẩy việc sang luồng khác chứ không nói gì về nơi tiếp tục sau `await`.

## Duyệt cùng một `IEnumerable` từ `Where` hai lần thì sao?
- [x] Bộ lọc chạy lại lần nữa
- [ ] Dùng kết quả đã lưu lần đầu
- [ ] Không ra phần tử nào nữa
- [ ] Lỗi vì enumerator đã hết
> Thực thi trễ: mỗi `foreach` lấy một enumerator mới và lọc lại từ đầu.

## `AsEnumerable()` đặt trước `Where` trên `DbSet` gây gì?
- [x] Kéo cả bảng về rồi lọc trong bộ nhớ
- [ ] Vẫn lọc ở SQL, chỉ tắt tracking
- [ ] Tải cả bảng ngay tại `AsEnumerable()`
- [ ] Lọc ở SQL rồi lọc lại trong bộ nhớ
> Phần sau chạy bằng delegate, không dịch sang SQL. Bản thân `AsEnumerable` chưa tải gì; dữ liệu chỉ được đọc khi duyệt. Tắt tracking là việc của `AsNoTracking`.

## Tạo `HttpClient` mới cho mỗi request rồi `Dispose`, tải cao thì gặp gì?
- [x] Cạn cổng kết nối
- [ ] Dùng mãi địa chỉ DNS cũ
- [ ] Cạn luồng trong pool
- [ ] Bộ nhớ LOH bị phân mảnh
> Kết nối đã đóng còn nằm ở `TIME_WAIT`. DNS cũ là vấn đề ngược lại, khi giữ một `HttpClient` mãi. `IHttpClientFactory` xử lý cả hai.

## Từ .NET 5 trở đi, đối tượng sống sót qua gen 0 được đưa đi đâu?
- [x] Gen 1
- [ ] Gen 2
- [ ] Vẫn ở gen 0
- [ ] Large Object Heap
> GC theo thế hệ, mỗi lần sống sót lên một bậc. LOH dành cho đối tượng lớn, quyết định theo kích thước lúc cấp phát.

## `object o = 5; long n = (long)o;` cho kết quả gì?
- [x] Ném `InvalidCastException`
- [ ] `n` bằng 5
- [ ] Lỗi biên dịch
- [ ] `n` bằng 0
> Unboxing phải đúng kiểu đã gói, ở đây là `int`. Viết `(long)(int)o` hoặc `Convert.ToInt64(o)`.

## `record Order(int Id, List<string> Items)`. `var b = a with { Id = 2 }; b.Items.Add("x");`. `a.Items` thế nào?
- [x] Cũng có `"x"`
- [ ] Giữ nguyên như cũ
- [ ] Thành `null`
- [ ] Ném lỗi vì record bất biến
> `with` chép nông, hai record chung một danh sách. Record chỉ khóa việc gán lại thuộc tính, không khóa nội dung bên trong.

## Lớp `ReportService` có 9 tham số trong constructor. Đây là dấu hiệu của gì?
- [x] Lớp ôm quá nhiều trách nhiệm
- [ ] Thiếu DI container đủ mạnh
- [ ] Phải chuyển sang service locator
- [ ] Phải gom chúng vào một biến static
> Constructor dài là triệu chứng nhìn thấy được, nên tách lớp. Service locator hay static chỉ **giấu** phụ thuộc đi.

## 5 lời gọi `await` nối tiếp tới 5 API độc lập, mỗi cái 100 ms. Đổi sang `Task.WhenAll`. Điều cần cẩn thận nhất?
- [x] Các lời gọi có dùng chung `DbContext` không
- [ ] Phải có ít nhất 5 nhân CPU để chạy
- [ ] Kết quả trả về bị đảo thứ tự
- [ ] Tổng thời gian vẫn là 500 ms
> Chờ I/O không cần nhân CPU, và `WhenAll` trả kết quả đúng thứ tự truyền vào. Thứ hay vỡ là trạng thái dùng chung không an toàn đa luồng.

## `static readonly List<string> Logs` được nhiều request cùng `Add`. Triệu chứng có thể gặp?
- [x] Mất phần tử hoặc lỗi chỉ số ngẫu nhiên
- [ ] Luôn ném ngoại lệ ở lần `Add` thứ hai
- [ ] Không sao, vì `readonly` làm nó an toàn
- [ ] Mỗi request thấy một danh sách riêng
> `readonly` chỉ khóa việc gán lại biến. `List<T>` không an toàn đa luồng, và danh sách này còn tăng mãi thành rò rỉ.

## Finalizer của một lớp chạy lúc nào?
- [x] Sau khi GC thấy đối tượng không ai dùng
- [ ] Ngay khi biến ra khỏi phạm vi
- [ ] Ngay sau khi gọi `Dispose`
- [ ] Khi gán biến bằng `null`
> Thời điểm không đoán được, có khi rất lâu sau. `Dispose` đúng cách còn gọi `GC.SuppressFinalize` để khỏi chạy finalizer.

## `Dictionary` tra cứu trung bình O(1). Khi nào nó tệ thành O(n)?
- [x] Khi rất nhiều khóa có cùng mã băm
- [ ] Khi có trên một triệu phần tử
- [ ] Khi khóa là chuỗi thay vì số
- [ ] Khi vừa tăng kích thước xong
> Mọi khóa rơi vào một ngăn thì phải dò từng cái, ví dụ `GetHashCode` luôn trả 1. Mở rộng tốn O(n) một lần nhưng chia đều ra vẫn là O(1).

## Người phỏng vấn hỏi điều bạn không biết về GC. Cách trả lời nào ghi điểm nhất?
- [x] Nói rõ phần chưa biết và cách sẽ kiểm chứng
- [ ] Đoán một câu trả lời thật tự tin
- [ ] Chuyển ngay sang chủ đề mình giỏi
- [ ] Nói rằng công việc thật không cần tới
> Người phỏng vấn thường đào tới giới hạn hiểu biết. Họ xem cách bạn suy luận; đoán sai một cách chắc chắn làm mất tin cậy cho cả các câu đúng.
