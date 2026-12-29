---
title: Test tuần 1: Runtime và bộ nhớ
---

## Vì sao các request đầu tiên sau khi triển khai thường chậm?
- [x] Mã còn ở Tier 0, các pool và cache chưa nóng
- [ ] Server GC phải lập đủ heap khi nhận request đầu tiên
- [ ] Kestrel tăng dần số kết nối cho tới mức cấu hình
- [ ] Assembly được tải từ đĩa lại ở mỗi request đầu
> Làm nóng trước khi báo readiness giúp giảm hiện tượng này. Assembly chỉ nạp một lần, còn heap đã lập từ lúc khởi động.

## Chi phí của một lần GC chủ yếu tỉ lệ với gì?
- [x] Số đối tượng còn sống phải đi qua
- [ ] Tổng số byte đã cấp phát
- [ ] Số đối tượng đã thành rác
- [ ] Kích thước tối đa của heap
> Rác chết sớm rất rẻ; cache lớn sống lâu mới đắt.

## Container bị diệt với mã 137 và không có OutOfMemoryException. Điều gì có khả năng nhất?
- [x] Tổng bộ nhớ tiến trình vượt giới hạn của container
- [ ] Heap .NET chạm trần 75% nên runtime tự thoát
- [ ] Liveness probe hỏng nên container được khởi động lại
- [ ] Tràn stack làm tiến trình bị hệ điều hành dừng
> Heap chạm trần thì có `OutOfMemoryException`; tràn stack có thông báo và mã thoát khác. Bộ nhớ ngoài heap như stack luồng và bộ đệm native cũng được tính vào giới hạn.

## Span khác Memory ở điểm nào?
- [x] Span không giữ được qua await và không làm trường của class
- [ ] `Span` chỉ trỏ vào stack, `Memory` chỉ trỏ vào heap
- [ ] `Span` cho ghi, còn `Memory` chỉ cho đọc
- [ ] `Span` không cấp phát, còn `Memory` cấp mảng mới
> `Span` là ref struct, bản thân nó chỉ sống trên stack nhưng trỏ được vào cả heap, stack lẫn bộ nhớ native. Loại chỉ đọc là `ReadOnlyMemory`.

## Mảng mượn từ ArrayPool cần lưu ý gì?
- [x] Có thể dài hơn yêu cầu và còn dữ liệu cũ
- [ ] Đúng độ dài yêu cầu nhưng còn dữ liệu cũ
- [ ] Có thể dài hơn yêu cầu, phần thừa đã xóa về 0
- [ ] Chỉ dùng được trên luồng đã mượn nó
> Phải tự `Return` trong `finally` và chỉ dùng phần đã ghi. Pool chung an toàn đa luồng, mượn và trả ở luồng khác nhau vẫn được.

## Hai kết quả benchmark chênh nhau ít hơn sai số thì kết luận gì?
- [x] Coi như bằng nhau
- [ ] Bản nhỏ hơn nhanh hơn một chút
- [ ] Phải bỏ cả hai kết quả
- [ ] Bản có `StdDev` nhỏ hơn thì nhanh hơn
> Chọn bản dễ đọc hơn. `StdDev` nói độ dao động, không nói tốc độ.

## Hàm chiếm 10% thời gian request, làm nhanh gấp đôi thì request giảm bao nhiêu?
- [x] Khoảng 5%
- [ ] Khoảng 10%
- [ ] Khoảng 20%
- [ ] Khoảng 2%
> 0,9 + 0,1/2 = 0,95. 10% là khi hàm nhanh vô hạn.

## Native AOT phù hợp nhất với trường hợp nào?
- [x] Hàm serverless hoặc công cụ dòng lệnh cần khởi động nhanh
- [ ] API chạy liên tục nhiều ngày cần thông lượng cao nhất
- [ ] Ứng dụng quét assembly để tự đăng ký dịch vụ
- [ ] Dịch vụ nền sinh mã lúc chạy bằng `Reflection.Emit`
> Chạy lâu dài thì JIT với Dynamic PGO có thể nhanh hơn. AOT không sinh mã lúc chạy và hạn chế reflection.

## Đo tốc độ bằng cách nhấn F5 trong IDE. Sai chính ở đâu?
- [x] Chạy bản Debug, chưa tối ưu
- [ ] Trình gỡ lỗi làm GC chạy thường hơn
- [ ] Chỉ đo được một lần mỗi lần bấm
- [ ] IDE chiếm CPU nên số đo dao động

> Bản Debug tắt tối ưu nên có thể chậm hơn nhiều lần, và thứ hạng giữa hai cách viết cũng đổi. Luôn đo ở Release.

## Cột nào cho biết mỗi lần gọi cấp phát bao nhiêu?
- [x] `Allocated`
- [ ] `Gen0`
- [ ] `Error`
- [ ] `Median`

> Cần `[MemoryDiagnoser]`. `Gen0` là số lần dọn gen 0 trên 1.000 lần gọi, không phải số byte.

## Đối tượng sống đúng bằng một request chậm rồi chết. Vì sao tốn?
- [x] Đã kịp lên thế hệ cao mới thành rác
- [ ] Nó giữ khóa của GC cho tới khi request xong
- [ ] Nó được cấp thẳng vào gen 2 vì sống lâu
- [ ] Nó buộc gen 0 phải quét lại nhiều lần

> Qua vài lần GC thì nó đã lên gen 2, rồi mới thành rác. GC không biết trước đối tượng nào sẽ sống lâu.

## Bộ đệm ghim cấp phát lặp đi lặp lại gây gì?
- [x] Cản GC dồn bộ nhớ
- [ ] Làm GC phải chép chúng ở mỗi lần dọn
- [ ] Đẩy chúng lên gen 2 sớm hơn
- [ ] Khiến finalizer chạy chậm

> Đối tượng ghim không dời được nên để lại lỗ quanh nó. Cấp một lần, dùng lâu, hoặc dùng Pinned Object Heap.

## `OutOfMemoryException` xuất hiện khi container còn dư bộ nhớ. Giải thích?
- [x] Heap .NET chạm trần riêng của nó
- [ ] LOH bị phân mảnh tới mức đầy container
- [ ] Stack của các luồng chiếm hết phần còn lại
- [ ] GC chưa kịp chạy khi cấp phát dồn dập

> Mặc định 75% giới hạn. Trước khi ném ngoại lệ này, runtime đã thử dọn hết mức; vượt trần của container thì bị diệt với mã 137.

## Vì sao giữ `Span<T>` qua `await` không biên dịch được?
- [x] Nó là `ref struct`, không lên heap được
- [ ] `await` có thể tiếp tục ở luồng khác
- [ ] Trình biên dịch chưa hỗ trợ `Span` trong `async`
- [ ] Span có thể trỏ vào mảng đã bị GC dời đi

> Máy trạng thái nằm trên heap. GC cập nhật tham chiếu trong span khi dời mảng nên điều đó không sao; đổi luồng cũng vậy.

## Vẫn dùng mảng sau khi đã trả về pool thì sao?
- [x] Dữ liệu bị nơi khác ghi đè
- [ ] Ném `ObjectDisposedException`
- [ ] Đọc được giá trị 0
- [ ] Pool cấp mảng mới thay thế

> Lỗi âm thầm, khó tìm: nơi khác mượn đúng mảng đó và ghi vào.

## `sealed` giúp tối ưu nào?
- [x] Devirtualization
- [ ] Cấp phát trên stack
- [ ] Bỏ kiểm tra biên
- [ ] Loop unrolling

> Biết chắc không có lớp con nên gọi ảo thành gọi thẳng, rồi có thể inline.

## Hàm chạy một lần với vòng lặp dài vẫn được tối ưu nhờ?
- [x] OSR
- [ ] Tier 1 ở nền
- [ ] Dynamic PGO
- [ ] ReadyToRun

> Thay mã ngay trên stack trong lúc vòng lặp đang chạy. Tier 1 ở nền chỉ có ích cho lần gọi sau.

## Tối ưu hàm chiếm 0,1% thời gian request mang lại gì?
- [x] Người dùng gần như không thấy
- [ ] Thông lượng tăng, độ trễ như cũ
- [ ] Chỉ p99 giảm rõ
- [ ] Giảm nhiều khi tải cao

> Định luật Amdahl: giảm tối đa 0,1%, ở mức tải nào cũng vậy.

## `List<T>` sẽ chứa một triệu phần tử. Nên làm gì khi tạo?
- [x] Đặt sẵn `capacity`
- [ ] Dùng `LinkedList<T>` thay thế
- [ ] Thêm theo lô bằng `AddRange`
- [ ] Gọi `TrimExcess` sau khi thêm

> Biết trước kích thước thì chỉ cấp một mảng, tránh nhiều mảng LOH bỏ đi.

## Mảng từ pool từng chứa mật khẩu. Khi trả cần?
- [x] `clearArray: true`
- [ ] Gán biến về `null`
- [ ] Không trả, để GC dọn
- [ ] `Array.Clear` sau khi trả

> Người mượn sau thấy được dữ liệu cũ. Xóa **sau** khi trả thì có thể xóa nhầm dữ liệu của người mượn mới.

## Muốn biết một hàm đang chạy ở Tier 0 hay Tier 1 mà không cài công cụ. Cách nào?
- [x] Đặt `DOTNET_JitDisasmSummary=1`
- [ ] Đọc `MethodBase.GetMethodImplementationFlags`
- [ ] Xem kích thước tệp `.dll` sau khi dựng
- [ ] Gọi `RuntimeHelpers.PrepareMethod`
> Từ .NET 8, runtime bản thường ghi được danh sách hàm đã dịch kèm mức dịch (kết hợp `DOTNET_JitStdOutFile`). `PrepareMethod` chỉ ép dịch trước, không cho biết mức.

## Đoạn này dùng để đo tốc độ `Hash`. Sai ở đâu?
```csharp
var w = Stopwatch.StartNew();
Hash(data);
Console.WriteLine(w.ElapsedMilliseconds);
```
- [x] Chỉ đo một lần gọi, gồm cả JIT
- [ ] `Stopwatch` bị ảnh hưởng khi NTP chỉnh giờ
- [ ] Phải gọi `GC.Collect()` ngay trước khi đo
- [ ] `ElapsedMilliseconds` tính cả thời gian luồng khác
> Lần đầu gồm dịch hàm và nạp dữ liệu vào cache CPU, lại chỉ có một mẫu. `Stopwatch` là đồng hồ đơn điệu nên NTP không ảnh hưởng.

## GC gen 0 làm sao biết đối tượng gen 2 đang trỏ xuống một đối tượng gen 0?
- [x] Write barrier đã đánh dấu vùng nhớ đó
- [ ] Nó quét toàn bộ gen 2 nhưng rất nhanh
- [ ] Đối tượng gen 0 giữ danh sách ai trỏ tới nó
- [ ] Đối tượng đó tự lên gen 2 lúc được gán
> Mỗi lần gán tham chiếu, runtime chạy thêm một đoạn mã nhỏ để đánh dấu. Nếu phải quét cả gen 2 thì chia thế hệ không còn ý nghĩa.

## Hai dịch vụ cùng giới hạn 512 MB. Một bên ném `OutOfMemoryException`, một bên bị mã 137. Điều tra khác nhau ở điểm nào?
- [x] Bên đầu xem heap, bên sau xem cả bộ nhớ native
- [ ] Bên đầu xem số luồng, bên sau xem số kết nối
- [ ] Bên đầu xem LOH, bên sau chỉ xem gen 2
- [ ] Hai bên như nhau, chụp dump heap là đủ
> Ngoại lệ nghĩa là heap chạm trần của nó. Bị diệt nghĩa là **tổng** bộ nhớ tiến trình vượt giới hạn; dump heap có thể hoàn toàn bình thường.

## `MemoryPool<byte>.Shared.Rent(100)` trả `IMemoryOwner<byte>`. Điều gì vẫn phải tự lo?
- [x] Cắt lấy đúng 100 byte đã xin
- [ ] Tự gọi `Return` cho mảng bên trong
- [ ] Sao chép dữ liệu trước mỗi `await`
- [ ] Ghim bộ nhớ trước khi đọc từ stream
> `Memory` có thể dài hơn số đã xin. Trả mảng thì chỉ cần `Dispose` chủ sở hữu, và `Memory` đi qua `await` bình thường.

## Bộ đệm tối đa 200 byte, dùng xong ngay trong một hàm đồng bộ gọi rất nhiều. Cách hợp?
- [x] `stackalloc` với độ dài cố định
- [ ] `ArrayPool.Rent` rồi `Return` trong `finally`
- [ ] Một mảng `static` dùng chung cho mọi luồng
- [ ] `new byte[200]`, vì nhỏ hơn ngưỡng LOH
> Nhỏ, ngắn hạn, kích thước biết trước là đúng chỗ của `stackalloc`. Pool vẫn đúng nhưng thêm chi phí mượn trả; mảng `static` thì các luồng ghi đè nhau.

## Ứng dụng console chạy 40 ms rồi thoát, được gọi hàng nghìn lần mỗi ngày. Cải thiện nào đáng thử nhất?
- [x] Phát hành Native AOT
- [ ] Bật Server GC
- [ ] Dùng Dynamic PGO
- [ ] Thêm vòng làm nóng khi khởi động
> Phần lớn 40 ms là khởi động runtime và JIT. PGO và làm nóng cần thời gian chạy dài mới có lợi, ở đây chỉ làm chậm thêm.

## Sau khi thay `Split` bằng span, `Allocated` về 0 nhưng thời gian gần như không đổi. Có đáng giữ không?
- [x] Có thể, nếu đường này nóng và GC đang nặng
- [ ] Không, thời gian là thước đo duy nhất
- [ ] Có, vì không cấp phát luôn nhanh hơn khi có tải
- [ ] Không, vì số 0 chứng tỏ phép đo bị hỏng
> Benchmark đơn lẻ không cho thấy hết chi phí GC khi nhiều request chạy cùng lúc. Phải đo lại toàn hệ thống để biết, không mặc định là có lợi.
