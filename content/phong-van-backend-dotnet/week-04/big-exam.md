---
title: Test lớn 1 (tuần 1–4): Vòng phỏng vấn kỹ thuật
---

<!-- exercise -->
Nhờ một người bạn hỏi, hoặc tự ghi âm. Mỗi câu nói tối đa 3 phút, không nhìn tài liệu:
1. Kể hành trình của một request từ trình duyệt tới database của ứng dụng bạn đang làm.
2. `async` giúp gì cho máy chủ web? Vì sao `.Result` nguy hiểm?
3. Ba vòng đời của DI và một lỗi bạn có thể gặp với chúng.
4. Một trang danh sách đơn hàng mất 6 giây. Trình bày cách tìm nguyên nhân và sửa.
5. Hai người cùng mua món hàng cuối cùng. Làm sao không bán âm kho? Nêu ít nhất hai cách và so sánh.
6. Vẽ luồng xử lý ảnh tải lên: API, lưu trữ, hàng đợi, worker, trạng thái.
7. Đọc đoạn mã này và nêu mọi vấn đề: `public async void Pay(int id) { var o = _db.Orders.First(x => x.Id == id); _http.PostAsync(_url, null).Wait(); o.Paid = true; _db.SaveChanges(); }`

<!-- answer -->
Tự chấm 10 điểm, đạt khi từ 7 điểm.
1. (1 điểm) Đủ DNS, TCP, TLS, cân bằng tải, Kestrel, middleware, action, pool kết nối, truy vấn; nêu được một chỗ có thể chậm.
2. (1 điểm) Trả luồng khi chờ I/O, tăng khả năng chịu tải; `.Result` chặn luồng, cạn thread pool, có thể deadlock khi có `SynchronizationContext`.
3. (1 điểm) Transient, scoped, singleton; captive dependency và cách dùng `IServiceScopeFactory`.
4. (2 điểm) Bắt đầu bằng **đo**: tracing, log SQL. Nêu các giả thuyết N+1, thiếu index, tải thừa, không phân trang; `EXPLAIN ANALYZE`; sửa; đo lại.
5. (2 điểm) `UPDATE ... WHERE stock > 0` nguyên tử; khóa `FOR UPDATE`; cột phiên bản kèm thử lại; giữ chỗ có thời hạn. So sánh theo mức tranh chấp.
6. (1 điểm) Lưu file, ghi trạng thái "đang xử lý", gửi thông điệp qua outbox, trả 202; worker idempotent, có dead-letter queue.
7. (2 điểm) `async void`; `.Wait()` chặn luồng; không kiểm tra mã trả về; đã thanh toán nhưng lưu có thể hỏng; gọi hai lần trả tiền hai lần (thiếu idempotency key, không kiểm tra `Paid`); không kiểm tra đơn của ai; `First` ném lỗi khi không có; dùng API đồng bộ của EF; thiếu `CancellationToken`. Nêu được 5 ý là đủ điểm.
