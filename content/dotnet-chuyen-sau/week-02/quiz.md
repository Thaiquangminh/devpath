---
title: Test tuần 2: Async và đồng thời chuyên sâu
---

## Một hàm async chạy thế nào trước await đầu tiên chưa xong?
- [x] Đồng bộ trên luồng của nơi gọi
- [ ] Trên một luồng lấy từ thread pool
- [ ] Bất đồng bộ, theo luồng chính
- [ ] Trên luồng gọi, nhưng chỉ khi có `await`
> Việc nặng CPU ở đầu hàm vẫn chặn nơi gọi, dù nơi gọi có `await` hay không.

## Trả thẳng Task từ hàm có using gây lỗi gì?
- [x] Tài nguyên bị hủy trước khi tác vụ hoàn thành
- [ ] Tài nguyên chỉ được giải phóng khi GC chạy tới
- [ ] Ngoại lệ của tác vụ bị `using` nuốt mất
- [ ] Tác vụ chạy đồng bộ nên chặn luồng gọi
> Phải `await` bên trong phạm vi của `using`, nếu không nó hủy ngay khi hàm trả về.

## Triệu chứng điển hình của cạn thread pool là gì?
- [x] Phản hồi rất chậm trong khi CPU thấp
- [ ] Phản hồi chậm và CPU cao
- [ ] Phản hồi nhanh nhưng nhiều lỗi 500
- [ ] Bộ nhớ tăng dần tới khi sập
> Luồng đều đang bị chặn chờ, việc mới phải xếp hàng. CPU cao mà chậm thì là việc tính toán.

## Vì sao Parallel.ForEach với lambda async là lỗi?
- [x] Lambda thành async void nên vòng lặp không chờ việc xong
- [ ] `Parallel.ForEach` chạy lần lượt khi thấy `await`
- [ ] Mỗi lambda giữ một luồng cho tới khi `await` xong
- [ ] Lỗi trong lambda bị gom vào `AggregateException`
> Lambda thành `async void` nên vòng lặp kết thúc trước khi việc xong. Dùng `Parallel.ForEachAsync`.

## Hàng đợi không giới hạn nguy hiểm vì sao?
- [x] Bên xử lý chậm thì bộ nhớ tăng tới khi sập
- [ ] Bên ghi phải chờ khi hàng đợi quá dài
- [ ] Mỗi lần thêm tốn O(n) khi hàng đợi lớn
- [ ] Các mục cũ nhất bị bỏ mà không báo
> Giới hạn mới tạo ra việc chờ hoặc bỏ mục; không giới hạn thì bộ nhớ tăng tới khi sập.

## SKIP LOCKED trong câu lấy việc để làm gì?
- [x] Nhiều worker không lấy trùng và không chờ nhau
- [ ] Worker chờ dòng đang khóa rồi lấy dòng kế tiếp
- [ ] Đọc được cả dòng mà worker khác chưa commit
- [ ] Khóa cả bảng trong thời gian rất ngắn
> Dòng đang bị worker khác khóa sẽ được bỏ qua, không chờ và cũng không đọc nội dung chưa commit.

## Dữ liệu đọc rất nhiều, đổi rất hiếm nên chia sẻ thế nào?
- [x] Dựng bản bất biến mới rồi thay tham chiếu
- [ ] `ConcurrentDictionary`, sửa từng mục khi đổi
- [ ] `ReaderWriterLockSlim` quanh mỗi lần đọc
- [ ] `ThreadLocal` để mỗi luồng một bản
> Người đọc không cần khóa và luôn thấy một bản trọn vẹn. Mỗi luồng một bản thì tốn bộ nhớ và khó cập nhật.

## Phát biểu đúng về ConcurrentDictionary?
- [x] Từng thao tác an toàn nhưng chuỗi kiểm tra rồi ghi thì không
- [ ] Kiểm tra rồi ghi là an toàn nếu cùng một khóa
- [ ] Hàm truyền vào `GetOrAdd` chạy đúng một lần cho mỗi khóa
- [ ] Duyệt `foreach` ném lỗi khi có luồng khác sửa
> Dùng `GetOrAdd` hoặc `AddOrUpdate` thay cho kiểm tra rồi ghi. Duyệt trong lúc sửa là được phép, chỉ là không thấy đúng một thời điểm.

## `await` trên tác vụ đã xong có đổi luồng không?
- [x] Không, chạy tiếp ngay
- [ ] Có, nếu không có `ConfigureAwait(false)`
- [ ] Có, sang luồng đã làm xong tác vụ
- [ ] Không, nhưng nhường cho việc khác trước

> Tác vụ xong rồi thì không có gì để chờ, hàm chạy tiếp như mã thường.

## Lỗi trong `_ = SaveAuditAsync();` đi đâu?
- [x] Bị nuốt, không ai thấy
- [ ] Ném ra ở lần `await` kế tiếp
- [ ] Vào `AppDomain.UnhandledException`
- [ ] Middleware bắt lỗi ghi vào log

> Lỗi nằm trong `Task` không ai `await`. Nó chỉ có thể hiện ở `TaskScheduler.UnobservedTaskException` khi GC chạy, mà mặc định không ai nghe.

## Cache trúng 99%, hàm trả kết quả có sẵn hàng triệu lần. Kiểu trả hợp?
- [x] `ValueTask<T>`
- [ ] `Task<T>`
- [ ] `IAsyncEnumerable<T>`
- [ ] `Lazy<Task<T>>`

> Tránh cấp phát khi có sẵn. `Task<T>` vẫn đúng nhưng mỗi lần trả thường phải cấp một đối tượng.

## Pool thêm luồng khi nghẽn với tốc độ nào?
- [x] Chậm, khoảng một hai luồng mỗi giây
- [ ] Ngay, tới `MaxThreads`
- [ ] Mỗi khi một việc phải chờ quá 1 mili giây
- [ ] Chỉ khi CPU trên 80%

> Vượt mức tối thiểu thì pool thêm dần để dò mức tốt nhất, nên chặn luồng gây hậu quả lâu. Riêng chặn bằng `.Result`/`.Wait()` trên `Task` thì từ .NET 6 được bù nhanh hơn, nhưng vẫn không kịp khi tải lớn.

## `Task.Run(() => db.Query())` trong request ASP.NET giúp gì cho cạn luồng?
- [x] Không, vẫn chiếm một luồng pool
- [ ] Có, vì request không còn giữ luồng
- [ ] Có, nếu dùng thêm `ConfigureAwait(false)`
- [ ] Không, còn chiếm hai luồng cùng lúc

> Chỉ đổi luồng này lấy luồng khác: luồng của request được trả lại, nhưng một luồng pool khác đứng chờ truy vấn.

## `Channel` giữ việc gửi hóa đơn, tiến trình sập. Kết quả?
- [x] Mất các việc còn trong hàng
- [ ] Mất việc đang làm, việc trong hàng còn
- [ ] Việc chạy lại khi pod khởi động
- [ ] Không mất, nếu `Channel` có giới hạn

> `Channel` nằm trong bộ nhớ, có giới hạn hay không cũng mất. Việc không được phép mất thì lưu vào database hoặc hàng đợi bền.

## Khi dừng êm, gọi `Writer.Complete()` để làm gì?
- [x] Báo không còn việc mới để vét nốt
- [ ] Hủy các việc đang chạy dở
- [ ] Chờ tới khi worker xử lý xong
- [ ] Từ chối đọc thêm từ hàng đợi

> Bên đọc vẫn lấy nốt mục còn lại rồi kết thúc khi hết hàng. Nó chỉ chặn **ghi**, còn chờ xong là việc của worker.

## Hai luồng lấy khóa A, B theo thứ tự ngược nhau. Hậu quả?
- [x] Có thể deadlock
- [ ] Chạy đúng nhưng chậm hơn
- [ ] Một luồng nhận lỗi và nhả khóa
- [ ] Hai luồng cùng vào được một khóa

> Mỗi luồng giữ một khóa và chờ khóa kia. .NET không tự phát hiện như database, nên chúng treo mãi. Luôn lấy theo một thứ tự.

## Đếm số request từ nhiều luồng, cách nhẹ nhất?
- [x] `Interlocked.Increment`
- [ ] `lock` quanh `count++`
- [ ] Biến `volatile` với `count++`
- [ ] `ConcurrentQueue` rồi đếm

> Một thao tác nguyên tử. `volatile` không gộp ba bước đọc, cộng, ghi thành một.

## Cờ `ready` thấy `true` mà dữ liệu còn trống. Vì sao?
- [x] Thứ tự ghi có thể bị đảo
- [ ] Hai biến nằm ở hai dòng cache
- [ ] `bool` được ghi làm hai bước
- [ ] Luồng đọc giữ bản chụp cũ

> Lệnh ghi `ready` có thể được thấy trước lệnh ghi dữ liệu khi thiếu rào chắn. Dùng `lock` hoặc `Volatile.Write`.

## `ConcurrentDictionary.Count` ở đường nóng có vấn đề gì?
- [x] Phải khóa toàn bộ để đếm
- [ ] Trả về số gần đúng khi đang ghi
- [ ] Phải duyệt mọi phần tử để đếm
- [ ] Cấp một mảng tạm mỗi lần gọi

> Nó lấy **mọi** khóa bên trong để cộng cho đúng, nên các luồng ghi phải chờ. Kiểm tra rỗng thì dùng `IsEmpty`.

## Áp lực ngược giúp gì khi bên xử lý chậm hơn bên gửi?
- [x] Bên gửi phải chậm lại thay vì dồn mãi
- [ ] Bên xử lý được cấp thêm luồng
- [ ] Mục dư được chuyển xuống đĩa
- [ ] Bên gửi biết mục nào bị bỏ

> Giới hạn hàng đợi khiến bên gửi phải chờ, nhờ vậy bộ nhớ ổn định và sự quá tải lộ ra sớm.

## Gọi ba API độc lập, mỗi cái 200 ms. Đoạn này mất bao lâu?
```csharp
var a = await GetA();
var b = await GetB();
var c = await GetC();
```
- [x] Khoảng 600 ms
- [ ] Khoảng 200 ms
- [ ] Khoảng 400 ms
- [ ] Tùy số nhân CPU
> Mỗi `await` chờ xong mới tới dòng sau. Muốn khoảng 200 ms thì gọi cả ba trước rồi `await Task.WhenAll`.

## `Task.WhenAll` cho 10.000 lời gọi HTTP tới cùng một dịch vụ. Vấn đề chính?
- [x] Dồn cả 10.000 lời gọi vào cùng lúc
- [ ] Tạo 10.000 luồng trong thread pool
- [ ] Chỉ chạy được tuần tự nên rất chậm
- [ ] Kết quả trả về không đúng thứ tự
> Không có giới hạn đồng thời nào. Dùng `Parallel.ForEachAsync` với `MaxDegreeOfParallelism`. I/O bất đồng bộ không cần 10.000 luồng, và `WhenAll` giữ đúng thứ tự kết quả.

## Một trong ba tác vụ của `Task.WhenAll` lỗi sau 10 ms, hai cái kia cần 5 giây. `await` trả về khi nào?
- [x] Sau khoảng 5 giây
- [ ] Sau 10 ms, hai cái kia bị hủy
- [ ] Sau 10 ms, hai cái kia chạy tiếp ở nền
- [ ] Không bao giờ, vì có tác vụ lỗi
> `WhenAll` chờ **tất cả** xong rồi mới ném lỗi. Muốn dừng sớm thì tự truyền token và hủy khi có lỗi đầu tiên.

## `SemaphoreSlim` được `WaitAsync` rồi việc bên trong ném ngoại lệ, không có `finally`. Hậu quả?
- [x] Mất dần chỗ, cuối cùng mọi người chờ mãi
- [ ] Chỗ được trả lại khi hàm kết thúc
- [ ] Lần `WaitAsync` kế tiếp ném lại ngoại lệ đó
- [ ] Semaphore tự đặt lại về số ban đầu
> `SemaphoreSlim` không biết ai đang giữ nên không tự nhả như `lock`. Luôn đặt `Release()` trong `finally`.

## Vì sao trình biên dịch cấm `await` trong khối `lock`?
- [x] Phần sau có thể chạy ở luồng khác
- [ ] `lock` chỉ dùng được trong hàm trả `void`
- [ ] `await` làm khóa tự động bị nhả
- [ ] Máy trạng thái không lưu được đối tượng khóa
> `Monitor` gắn với luồng: phải nhả ở đúng luồng đã lấy. Cần chờ bất đồng bộ thì dùng `SemaphoreSlim`.

## Worker trong `BackgroundService` ném ngoại lệ không bắt. Mặc định từ .NET 6, ứng dụng ra sao?
- [x] Cả ứng dụng dừng lại
- [ ] Worker được chạy lại tự động
- [ ] Chỉ worker đó chết, API vẫn chạy
- [ ] Ngoại lệ hiện ở request kế tiếp
> `BackgroundServiceExceptionBehavior` mặc định là `StopHost`. Trước .NET 6 thì worker chết âm thầm còn API vẫn chạy.

## Đọc cấu hình đúng một lần dù nhiều luồng cùng hỏi, việc đọc là bất đồng bộ. Dùng?
- [x] `Lazy<Task<Config>>`
- [ ] `Lazy<Config>` với `.Result` bên trong
- [ ] `ConcurrentDictionary.GetOrAdd` với hàm đọc
- [ ] Biến `volatile` kiểm tra `null` trước khi đọc
> Mọi luồng nhận cùng một `Task` và cùng `await`. `GetOrAdd` có thể chạy hàm nhiều lần; `.Result` thì chặn luồng. Lưu ý `Task` lỗi cũng bị giữ lại.

## API trả 202 rồi đưa việc vào `Channel`. Triển khai bản mới lúc kênh còn 200 mục. Điều kiện để không mất?
- [x] Vét xong trước khi hết `ShutdownTimeout`
- [ ] Kênh phải là loại không giới hạn
- [ ] Bản mới đọc tiếp kênh của bản cũ
- [ ] Phải có ít nhất hai worker cùng đọc
> Kênh nằm trong bộ nhớ của tiến trình cũ, bản mới không thấy. Nếu không chắc vét kịp hoặc việc không được mất thì phải ghi vào nơi bền trước khi trả 202.
