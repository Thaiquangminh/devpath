---
title: Bài test cuối khóa: .NET chuyên sâu
---

<!-- exercise -->
Trả lời trong 75 phút, không mở tài liệu:
1. API có p99 8 giây, CPU 12%, bộ nhớ ổn định, số luồng tăng từ 20 lên 400. Chẩn đoán, nêu lệnh sẽ chạy và cách sửa.
2. Container 1 GB bị diệt mỗi 6 giờ, heap .NET chỉ 300 MB. Bạn điều tra thế nào?
3. Đọc mã: hàm mượn mảng từ `ArrayPool`, gọi `await SendAsync(buffer)`, có `Return` ở cuối nhưng không có `finally`. Nêu hậu quả khi gửi lỗi và cách sửa cho an toàn.
4. Thiết kế worker nhận 2.000 sự kiện mỗi giây, ghi PostgreSQL, không được mất khi tắt bình thường, có áp lực ngược.
5. Đối tác vận chuyển thỉnh thoảng treo 60 giây. Viết cấu hình chịu lỗi và giải thích từng con số.
6. Đồng nghiệp nói "đổi sang struct sẽ nhanh hơn". Bạn kiểm chứng ra sao?
7. Bạn có 2 tuần để tăng gấp đôi sức chứa một API. Lập kế hoạch.

### Phần bổ sung

8. Sau khi bật output cache cho trang "đơn hàng của tôi", có người thấy đơn của người khác. Giải thích, xử lý ngay và cách phòng.
9. API lỗi "connection pool has been exhausted" vào giờ cao điểm dù database CPU chỉ 20%. Nêu ba nguyên nhân khả dĩ và cách xác nhận.
10. Một service singleton đăng ký sự kiện cho mỗi request. Mô tả triệu chứng theo thời gian, quy trình tìm và cách sửa.
11. Đồng nghiệp đặt `ThreadPool.SetMinThreads(500, 500)` và đóng ticket treo. Bạn phản hồi thế nào?
12. Cả API gateway, service đơn hàng và service kho đều thử lại 3 lần. Kho chậm đi thì chuyện gì xảy ra? Sửa thế nào?
13. Viết kế hoạch load test cho một API trước đợt giảm giá: loại test, mô hình tải, dữ liệu, tiêu chí đạt.

<!-- answer -->
Tự chấm 14 điểm, mỗi câu 2 điểm, đạt từ 10:
1. Cạn thread pool. `dotnet-counters` xem hàng đợi, `dotnet-stack` hoặc dump tìm `.Result`, `.Wait()`. Sửa sang async; `SetMinThreads` chỉ để cầm cự.
2. Chênh lệch nằm ngoài heap: số luồng, bộ đệm native, thư viện native, phân mảnh. So RSS theo thời gian với heap và số luồng; thử tắt từng thành phần native; xem giới hạn heap.
3. Mảng không được trả nên pool phải cấp mảng mới, GC làm việc nhiều hơn (không rò rỉ vĩnh viễn, GC vẫn dọn). Sửa bằng `try/finally`, nhưng chỉ trả khi thao tác gửi đã thật sự kết thúc: trả trong khi nó còn dùng (do timeout phía ngoài) thì hai nơi cùng dùng một mảng.
4. `Channel` có giới hạn, gộp lô 500 hoặc 200 ms, ghi bằng `COPY` hoặc `INSERT` nhiều dòng, đóng kênh và ghi nốt khi tắt. Nêu rõ: tiến trình sập đột ngột vẫn mất, muốn chặt hơn thì dùng hàng đợi bền.
5. Timeout từng lần 1–2 giây dựa trên p99 bình thường, thử lại 1–2 lần có jitter nếu idempotent, tổng dưới ngưỡng người dùng chịu được, breaker, giới hạn số lời gọi đồng thời, phương án dự phòng.
6. Hỏi có phải đường nóng không, đo bằng BenchmarkDotNet với dữ liệu thật và `MemoryDiagnoser`, kiểm tra boxing và chi phí chép struct lớn, rồi đo lại toàn hệ thống.
7. Tuần 1: mục tiêu, load test, tìm nút thắt. Tuần 2: sửa 2–3 thứ lớn nhất, mỗi lần đo lại, phát hành dần. Song song tính phương án thêm máy và so chi phí với công sức.

### Phần bổ sung: đáp án và cách chấm

8. Khóa cache không tính tới người dùng nên phản hồi riêng bị dùng chung. Ngay: tắt cache cho endpoint đó và xóa cache, đánh giá dữ liệu đã lộ. Phòng: phản hồi riêng đặt `private` hoặc `no-store`, nếu cache ở server thì khóa theo người dùng, có test gọi bằng hai tài khoản.
9. Quên dispose kết nối; giữ kết nối trong lúc gọi API ngoài hoặc transaction dài; truy vấn chờ khóa. Xác nhận bằng metric pool của Npgsql, `pg_stat_activity` (nhiều phiên `idle in transaction` hoặc đang chờ khóa), trace cho thấy thời gian giữ.
10. Bộ nhớ sau gen 2 tăng dần theo số request, gen 2 dọn lâu hơn, sự kiện gọi ngày càng nhiều nơi nên chậm dần rồi sập. Hai bản gcdump dưới tải ổn định, `gcroot` thấy delegate. Sửa: hủy đăng ký khi dispose, hoặc bỏ sự kiện.
11. Đó là cách cầm cự, chưa chữa gốc: còn lời gọi chặn thì tải tăng sẽ lặp lại. Mở lại ticket, lấy `dotnet-stack` hoặc dump tìm `.Result`, `.Wait()`, chuyển sang async, theo dõi hàng đợi thread pool.
12. Một request có thể thành tới 27 lời gọi vào kho (nếu mỗi tầng thử tổng cộng 3 lần), đè chết dịch vụ đang yếu. Chỉ một tầng thử lại, có backoff và jitter, breaker, hạn chót đi theo request, giới hạn đồng thời.
13. Load test ở đỉnh dự kiến cộng dư, stress test tìm điểm gãy, spike test lúc mở bán, soak vài giờ. Mô hình mở. Dữ liệu cỡ thật, tham số ngẫu nhiên, máy bắn riêng, chỉ bắn hệ thống của mình và báo trước. Tiêu chí: p95, p99, tỉ lệ lỗi ở tải đỉnh.

Mỗi câu 2 điểm, tổng phần này 12, đạt từ 9.
