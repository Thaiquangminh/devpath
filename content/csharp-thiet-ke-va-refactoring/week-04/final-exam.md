---
title: Bài test cuối khóa: C#, thiết kế và refactoring
---

<!-- exercise -->
Làm trong 90 phút. Mỗi câu nêu lựa chọn, lý do và **một trường hợp bạn sẽ chọn khác**.

1. Hệ thống truyền mã khách và mã đơn đều bằng `string`. Tháng trước có một lần truyền nhầm làm hoàn tiền sai người. Đề xuất cách sửa và kế hoạch chuyển dần cho 180 nơi gọi.
2. `static event Action<Order> OrderPaid` được màn hình và dịch vụ đăng ký. Sau vài ngày bộ nhớ tăng, một email bị gửi nhiều lần. Giải thích cả hai và sửa.
3. Lớp `OrderService` có 14 phụ thuộc trong constructor. Trình bày cách quyết định tách hay không, và tách theo đường nào.
4. Viết một lớp con vi phạm nguyên tắc thay thế (Liskov) mà vẫn biên dịch, nêu hậu quả ở nơi gọi và cách thiết kế lại.
5. Có ba cổng thanh toán, sắp thêm cổng thứ tư. Mỗi cổng cần ghi log, thử lại và đo thời gian. Vẽ các lớp, nêu thứ tự bọc và điều kiện để thử lại an toàn.
6. Đơn hàng có 6 trạng thái, `if` kiểm tra trạng thái rải ở 11 chỗ, thỉnh thoảng đơn đã hủy vẫn được giao. Thiết kế lại, kể cả khi hai người bấm cùng lúc.
7. Một đồng nghiệp muốn thêm mediator, repository chung và factory cho ứng dụng nội bộ 5 màn hình. Viết câu trả lời dưới 120 từ.
8. Tác vụ tính lương 700 dòng dùng `DateTime.Now`, gọi `static Db`, không có kiểm thử. Bạn phải thêm một loại phụ cấp trong 3 ngày. Lập kế hoạch từng ngày.
9. Bỏ `Newtonsoft.Json` ở 300 tệp trong khi đội vẫn phát hành hằng ngày. Nêu các bước, cách đo và ngày kết thúc.
10. Review đoạn sau, mỗi vấn đề một góp ý có nhãn:

```csharp
public async Task<IActionResult> Import(IFormFile file)
{
    var rows = Parse(file.OpenReadStream());
    if (!rows.Any()) return BadRequest();
    rows.ToList().ForEach(async r =>
    {
        try { await _db.Products.AddAsync(Map(r)); await _db.SaveChangesAsync(); }
        catch (Exception) { }
    });
    return Ok($"Đã nhập {rows.Count()} sản phẩm");
}

static IEnumerable<string> Parse(Stream stream)
{
    using var reader = new StreamReader(stream);
    while (reader.ReadLine() is { } line) yield return line;
}
```

<!-- answer -->
Tự chấm 20 điểm, mỗi câu 2 điểm: 1 điểm cho cách làm đúng, 1 điểm cho lý do và trường hợp ngoại lệ. Đạt từ 14.

1. `readonly record struct CustomerId(string Value)` và `OrderId`, kiểm tra định dạng lúc tạo. Chuyển dần: thêm overload nhận kiểu mới, overload cũ gọi sang và gắn `[Obsolete]` có `DiagnosticId`; chuyển nơi gọi theo từng module; đổi cảnh báo thành lỗi; xóa. Chuyển đổi chỉ ở ranh giới (API, database). Không đáng làm cho một script nhỏ.
2. Sự kiện `static` giữ tham chiếu tới mọi bên đăng ký nên màn hình đã đóng không được thu dọn. Mỗi lần mở lại đăng ký thêm một lần nên email gửi nhiều lần. Sửa: hủy đăng ký trong `Dispose`, hoặc bỏ sự kiện `static`, dùng đối tượng phát có vòng đời rõ. Việc gửi email quan trọng thì đi qua outbox, không qua sự kiện trong bộ nhớ.
3. Xem 14 phụ thuộc dùng chung ở những phương thức nào: vẽ bảng phương thức × phụ thuộc, các cụm tách rời là đường cắt. Xem git: những phương thức nào đổi cùng nhau. Không tách nếu mọi phương thức cùng dùng hầu hết phụ thuộc. Khi đó vấn đề là luật nằm sai chỗ. Gom 14 thứ vào một lớp `Dependencies` chỉ giấu vấn đề đi.
4. Ví dụ `ReadOnlyAccount : Account` ném lỗi ở `Withdraw`, hoặc lớp con siết điều kiện đầu vào. Nơi gọi chạy đúng với lớp cha thì hỏng với lớp con, rồi mọc `if (x is ReadOnlyAccount)`. Thiết kế lại bằng hai interface hẹp: đọc số dư và rút tiền.
5. Interface theo điều nghiệp vụ cần, mỗi cổng một adapter dịch kiểu của họ. Bọc: đo thời gian tổng ở ngoài, thử lại ở trong, log từng lần thử ở trong cùng. Thử lại chỉ an toàn khi mọi lần gửi cùng một idempotency key, và hết giờ nghĩa là **chưa biết** nên phải hỏi lại. Chọn cổng theo mã lưu cùng đơn, để hoàn tiền đúng nơi.
6. Một bảng chuyển trạng thái, một phương thức duy nhất đổi trạng thái, `private set`. Thay từng chỗ trong 11 chỗ, mỗi chỗ một commit. Hai người cùng lúc: cột phiên bản hoặc `UPDATE ... WHERE status = 'Paid'` và kiểm tra số dòng. Lưu lịch sử. Hai hoặc ba trạng thái thì `if` là đủ.
7. Có bốn ý: ghi nhận mục đích; hỏi vấn đề cụ thể nào đang gặp; chi phí mỗi lần thêm trường phải sửa thêm mấy tệp; dấu hiệu nào sẽ khiến ta thêm sau này (ví dụ màn hình thứ hai dùng lại cùng luật). Trừ điểm nếu chỉ viết "over-engineering".
8. Ngày 1: tách ba khe hở bằng lệnh của IDE, chạy trên dữ liệu đã che của vài tháng, lưu bản duyệt, xử lý chỗ không ổn định. Ngày 2: viết phụ cấp thành hàm riêng có kiểm thử, thêm một dòng gọi, đọc mọi dòng lệch cùng kế toán. Ngày 3: chạy song song với kỳ trước, chuẩn bị cách quay lui. Không viết lại tác vụ trong 3 ngày này.
9. Interface nhỏ theo nhu cầu nơi gọi; cấm dùng mới bằng `BannedSymbols.txt` và mốc theo tệp chỉ được giảm; chuyển dần cùng việc thường ngày, codemod cho mẫu lặp nhiều; chạy song song hai bộ ghi trên một phần phản hồi, lưu ví dụ lệch; bật theo phần trăm; xóa gói. Đo bằng số tệp còn lại mỗi tuần và số lần lệch. Có tên người phụ trách và ngày xóa.
10. Ít nhất năm trong các ý sau. **Chặn**: `ForEach` với lambda `async` không được chờ, phản hồi trả về trước khi lưu và `_db` có thể đã bị hủy. **Chặn**: nhiều việc cùng dùng một `DbContext`, vốn không an toàn khi chạy song song. **Chặn**: `catch` trống nên báo "đã nhập" cả những dòng lỗi. **Chặn**: `rows` là `IEnumerable` lười, `Any()`, `ToList()`, `Count()` duyệt ba lần; lượt đầu đã đóng stream nên lượt sau ném `ArgumentException` vì stream không còn đọc được. **Chặn**: thiếu giới hạn kích thước tệp và kiểm tra quyền. **Đề nghị**: lưu theo lô trong một transaction; báo lại dòng nào lỗi; tệp lớn thì đưa vào hàng đợi. Cách sửa gốc: `var rows = Parse(...).ToList();` rồi `foreach` có `await`.
