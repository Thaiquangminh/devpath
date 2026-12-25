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
