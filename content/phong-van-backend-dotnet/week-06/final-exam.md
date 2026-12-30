---
title: Bài test cuối khóa: Vòng phỏng vấn backend .NET hoàn chỉnh
---

<!-- exercise -->
Làm trong 90 phút, ghi âm hoặc nhờ người hỏi. Không nhìn tài liệu.

**Phần A: hỏi nhanh (20 phút, mỗi câu tối đa 90 giây)**
1. Ghi đè `Equals` mà quên `GetHashCode` thì sao?
2. Vì sao .NET có GC mà vẫn rò rỉ bộ nhớ?
3. Middleware khác filter thế nào?
4. `rank` và `dense_rank`?
5. Vì sao có index mà database không dùng?
6. Write skew là gì?
7. Transactional outbox giải quyết điều gì?
8. Liveness và readiness?

**Phần B: xử lý tình huống (30 phút)**
9. API chạy tốt với 50 người dùng, tới 500 người thì hết giờ hàng loạt, CPU chỉ 20%. Trình bày cách điều tra và ba nguyên nhân khả dĩ nhất.
10. Khách báo bị trừ tiền hai lần. Bạn làm gì ngay, và sửa thiết kế ra sao?

**Phần C: thiết kế (30 phút)**
11. Thiết kế flash sale: 1.000 sản phẩm, 200.000 người bấm mua trong một phút, không được bán quá số lượng.

**Phần D: hành vi (10 phút)**
12. Kể một quyết định kỹ thuật bạn từng làm mà sau này thấy sai.

Các phần dưới đây làm thêm trong 60 phút, chấm riêng 10 điểm.

**Phần E: đọc mã (25 phút).** Đoán kết quả, rồi giải thích.

13.
```csharp
var actions = new List<Func<int>>();
for (var i = 0; i < 3; i++) actions.Add(() => i);
Console.WriteLine(string.Join(",", actions.Select(a => a())));
```

14.
```csharp
record Cart(List<string> Items);
var a = new Cart(["cá"]);
var b = a with { };
b.Items.Add("sữa");
Console.WriteLine($"{a.Items.Count} {a == b} {a == new Cart(["cá", "sữa"])}");
```

15. Người dùng gõ `abba` vào hàm tìm chuỗi con dài nhất không lặp ký tự dưới đây. Kết quả là gì, sai ở đâu?
```csharp
if (last.TryGetValue(s[i], out var seen)) start = seen + 1;
```

**Phần F: tìm lỗi trong thiết kế (20 phút).**

16. "Thanh toán: API kiểm tra trong bảng xem đơn đã trả chưa, chưa thì gọi cổng thanh toán, xong thì đánh dấu đã trả. Gọi lỗi thì thử lại 5 lần liền." Nêu ít nhất ba lỗ hổng và thiết kế lại.
17. "Liveness probe gọi database và ba dịch vụ phụ thuộc, để Kubernetes biết hệ thống có khỏe không." Chuyện gì xảy ra khi database chậm?

**Phần G: ước lượng (15 phút).**

18. Ứng dụng chat: 5 triệu người mỗi ngày, mỗi người gửi 50 tin, mỗi tin 300 byte. Tính tin mỗi giây, đỉnh gấp 4, dung lượng một năm chưa tính bản sao.

### Phần bổ sung
1. Sau phát hành, tỉ lệ lỗi 5xx là 3%. Nói thành lời những việc bạn làm trong 15 phút đầu.
2. Đổi tên cột đang dùng mà không dừng hệ thống: trình bày các bước phát hành.
3. Thiết kế hệ gửi thông báo 1 triệu người, không gửi trùng, OTP phải tới trước.
4. Người phỏng vấn bảo “thiết kế của bạn sẽ sập ở điểm này”. Bạn phản ứng ra sao?
5. Kể một lần bạn gây lỗi, theo STAR, trong hai phút.
6. Được đề nghị lương thấp hơn mong đợi 15%. Trả lời thế nào?

<!-- answer -->
Tự chấm 30 điểm, đạt khi từ 21 điểm.

**Phần A** (mỗi câu 1 điểm):
1. `Dictionary`, `HashSet` không tìm thấy khóa bằng nhau.
2. Đối tượng vẫn bị tham chiếu: event, static, cache không giới hạn.
3. Middleware chạy cho mọi request, chỉ biết `HttpContext`; filter biết action và tham số.
4. Đồng hạng: `rank` bỏ số kế tiếp, `dense_rank` thì không.
5. Lọc còn quá nhiều dòng, bọc hàm quanh cột, sai cột đầu, thống kê cũ.
6. Hai transaction đọc cùng dữ liệu, ghi hai dòng khác nhau, cộng lại phá quy tắc; cần Serializable hoặc khóa các dòng đã đọc.
7. Tránh lưu database thành công mà gửi thông điệp thất bại.
8. Liveness hỏng thì khởi động lại; readiness hỏng thì ngừng nhận request.

**Phần B** (mỗi câu 5 điểm):

9. CPU thấp nghĩa là **đang chờ**. Xem trace để biết chờ ở đâu; `dotnet-counters` xem hàng đợi thread pool; số kết nối database đang dùng. Nguyên nhân khả dĩ: chặn luồng bằng `.Result`; cạn pool kết nối do truy vấn chậm hoặc giữ kết nối lâu; dịch vụ ngoài chậm mà không có timeout; tranh chấp khóa. Sửa từng thứ, **đo lại** bằng load test.

10. Ngay lập tức: đối chiếu với nhà cung cấp thanh toán, hoàn tiền, tìm những khách khác cùng bị, thông báo rõ ràng. Sửa: idempotency key từ client truyền tới cả nhà cung cấp, ràng buộc `UNIQUE`, trạng thái đơn chỉ chuyển một chiều bằng `UPDATE` có điều kiện, xử lý webhook idempotent, đối soát hằng ngày kèm cảnh báo.

**Phần C** (8 điểm), các ý cần có:
- Làm rõ: mỗi người mua mấy món, giữ hàng bao lâu, có cần đúng thứ tự bấm không.
- 200.000 lượt chỉ có 1.000 người thắng: **từ chối sớm** càng nhiều càng tốt. Trang tĩnh ở CDN, phòng chờ ảo, giới hạn theo người dùng, chống bot.
- Trừ kho nguyên tử ở một nơi: `DECR` hoặc script Lua trên Redis, rồi đẩy đơn vào hàng đợi; hoặc `UPDATE ... WHERE stock > 0` nếu lưu lượng đã được chặn bớt.
- Database là nguồn đúng cuối cùng, có `CHECK (stock >= 0)` và `UNIQUE (user_id, sale_id)`.
- Giữ hàng có hạn, không thanh toán thì trả kho.
- Lỗi: Redis mất dữ liệu thì dựng lại từ đơn đã lưu; consumer idempotent.
- Giao diện nói thật: "Đang xử lý", rồi báo kết quả.
- Đánh đổi: chấp nhận bán thiếu vài món còn hơn bán quá.

**Phần D** (4 điểm): nhận trách nhiệm, nêu bối cảnh lúc quyết định, hậu quả, cách sửa và bài học. Nói "tôi chưa từng quyết định sai" được 0 điểm.

**Chấm phần bổ sung: 10 điểm riêng, đạt khi từ 7.**

**Phần E** (3 điểm):
13. `3,3,3`: ba lambda dùng chung một biến `i`.
14. `2 True False`: `with` chép nông nên chung danh sách; dòng cuối là hai danh sách khác nhau dù nội dung giống.
15. Ra **3**, đúng phải là 2. Mốc trái bị kéo lùi. Thêm điều kiện `seen >= start`.

**Phần F** (5 điểm):
16. (3 điểm) Kiểm tra rồi mới làm: hai request cùng lúc trả tiền hai lần. Không có idempotency key gửi sang cổng. Thử lại liền nhau, không chờ, không jitter. Gọi thành công mà đánh dấu lỗi thì mất dấu. Thiết kế lại: khóa idempotency với `UNIQUE`; lưu trạng thái "đang xử lý" và commit; gọi cổng kèm khóa, thử lại có chờ lũy thừa; cập nhật trạng thái; nhận webhook idempotent; đối soát định kỳ.
17. (2 điểm) Database chậm làm mọi pod rớt liveness và bị khởi động lại cùng lúc; khởi động lại lại dồn kết nối vào database. Liveness chỉ kiểm tra tiến trình còn sống; phụ thuộc ngoài đưa vào readiness, và cân nhắc kỹ vì mọi pod cùng rớt thì không còn ai phục vụ.

**Phần G** (2 điểm):
18. 250 triệu tin mỗi ngày ÷ 100.000 ≈ **2.500 mỗi giây**, đỉnh **10.000**. 250 triệu × 300 byte = 75 GB mỗi ngày, khoảng **27 TB mỗi năm**.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. Xác nhận phạm vi ảnh hưởng, báo cho đội, quay lui hoặc tắt cờ tính năng, theo dõi chỉ số, rồi mới điều tra bằng log và trace.
2. Thêm cột mới, ghi cả hai, chép dữ liệu cũ theo lô, chuyển đọc, ngừng ghi cột cũ, xóa ở bản sau.
3. Hàng đợi riêng theo kênh và ưu tiên, khóa duy nhất `(sự kiện, người nhận, kênh)`, outbox, thử lại và dead-letter, giới hạn tốc độ nhà cung cấp.
4. Cảm ơn, hỏi rõ kịch bản, kiểm lại giả định, đề xuất cách sửa và nói cái giá; không cãi, không bỏ cuộc.
5. Đủ bốn phần, nhận phần của mình, giảm thiệt hại trước, thay đổi hệ thống để không lặp lại, có kết quả.
6. Cảm ơn, nêu căn cứ từ mặt bằng và phạm vi việc, đưa khoảng, hỏi cả gói và thời điểm xét lương, xin một hai ngày.
