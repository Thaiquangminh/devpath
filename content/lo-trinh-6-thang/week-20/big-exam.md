---
title: Test lớn 5 (tuần 17–20): Vận hành và system design
---

<!-- exercise -->
1. Đặt 2 SLO cho CatHub.
2. Thiết kế chat giữa người xin nuôi và admin: transport, lưu trữ, offline, chống trùng.
3. DB chính hỏng: bạn làm gì?

**Phần B. Đọc code và tìm lỗi (25 phút)**

4. Hub sau có ít nhất 5 vấn đề. Chỉ ra từng chỗ, nêu hậu quả, viết lại:

```csharp
public async Task Send(long conversationId, long senderId, string body)
{
    await Clients.All.SendAsync("message", senderId, body);
    var seq = await db.ScalarAsync<long>(
        "SELECT max(seq) FROM messages WHERE conversation_id = @conversationId", new { conversationId }) + 1;
    await db.ExecuteAsync(
        "INSERT INTO messages (conversation_id, seq, sender_id, client_msg_id, body) VALUES (@conversationId, @seq, @senderId, gen_random_uuid(), @body)",
        new { conversationId, seq, senderId, body });
}
```

**Phần C. Tình huống (25 phút)**

5. Sau một lần deploy, 4.000 người dùng mất kết nối rồi cùng nối lại, database CPU lên 100%. Nêu việc làm ngay và ba thay đổi để lần sau không tái diễn.
6. 2 giờ sáng cảnh báo "tuổi job cũ nhất trên 30 phút" kêu. Viết thứ tự kiểm tra và điều kiện để bạn gọi thêm người.
7. Một người dùng xóa tài khoản. Liệt kê những nơi còn dữ liệu của họ trong dịch vụ ảnh và chat, và cách dọn từng nơi.

**Phần D. Tính toán (10 phút)**

8. SLO 99,9% trong 30 ngày. Một sự cố làm 20% request lỗi suốt 45 phút, tải đều. Đã dùng bao nhiêu phần ngân sách lỗi?
9. 2.000.000 tin mỗi ngày, mỗi tin 500 byte kể cả index. Tính tin mỗi giây trung bình và dung lượng một năm.

### Phần bổ sung
1. Cổng thanh toán chậm 20 giây làm cả trang đặt hàng treo. Thiết kế lại timeout, retry, breaker.
2. Cảnh báo lỗi kêu lúc 2 giờ sáng. Kể 15 phút đầu của bạn.
3. Dịch vụ ảnh: một người nổi tiếng đăng ảnh, lượt xem tăng 100 lần. Điểm nào chịu trước?
4. Chat: người dùng thấy tin bị đảo thứ tự trên hai thiết bị. Nguyên nhân và cách sửa.
5. Viết SLO cho việc gửi tin chat, kèm cách đo và ngân sách lỗi.
6. Database bị xóa nhầm một bảng lúc 10:00, phát hiện lúc 10:40. Kế hoạch khôi phục.

<!-- answer -->
1. Ví dụ: 99,9% request không lỗi 5xx trong 30 ngày; 95% request đọc dưới 300ms.
2. WebSocket (SignalR) và backplane; lưu message với số thứ tự theo phòng; unique `client_message_id`; offline thì push và đồng bộ sau số thứ tự cuối.
3. Theo runbook: xác nhận, báo sự cố, failover hoặc restore theo thời điểm, kiểm tra dữ liệu theo RPO/RTO, rồi viết postmortem.

**Phần B**

4. Năm vấn đề:
   - `Clients.All` gửi tin riêng cho mọi người đang kết nối: lộ dữ liệu. Chỉ gửi cho thành viên hội thoại.
   - `senderId` do client khai: mạo danh được. Lấy từ `Context.UserIdentifier`.
   - Không kiểm tra người gửi thuộc hội thoại.
   - Phát trước khi ghi: ghi lỗi thì người nhận thấy tin không tồn tại.
   - `max(seq) + 1` trùng khi gửi song song và `NULL` ở hội thoại rỗng. Cấp bằng `UPDATE conversations ... RETURNING`.

   Thêm: `client_msg_id` sinh ở server nên client gửi lại sẽ thành hai tin; không trả ACK; không giới hạn độ dài `body`.

**Phần C**

5. Ngay: giới hạn tốc độ nhận kết nối hoặc bớt tải đồng bộ (trả trang nhỏ hơn). Sau: client nối lại có backoff và jitter; đóng kết nối theo đợt khi deploy; đồng bộ chỉ lấy phần sau `seq` cuối, có index; giới hạn số đồng bộ chạy cùng lúc.
6. Worker còn sống không → log lỗi và DLQ → job nào đang giữ lâu nhất → dependency nào chậm → khởi động lại hoặc tăng worker. Gọi thêm người khi có nguy cơ mất dữ liệu, ảnh hưởng người dùng tăng, hoặc quá 30 phút không hiểu nguyên nhân.
7. Database (ảnh, tin, participant, token push), object storage gồm mọi phiên bản, CDN, cache, backup (hết hạn theo lịch), log. Xóa bằng việc nền idempotent, ghi lại kết quả, nói rõ thời hạn của backup.

**Phần D**

8. Ngân sách là 0,1% của 43.200 phút, tức 43,2 phút lỗi toàn phần. Sự cố bằng `45 × 0,2 = 9` phút, dùng khoảng 21%.
9. Khoảng 23 tin/giây. `2.000.000 × 500 × 365 ≈ 365 GB/năm`.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. Timeout ngắn theo ngân sách request, retry có jitter chỉ khi có idempotency key, breaker, trả trạng thái "đang xử lý" và đối soát.
2. Xác nhận ảnh hưởng, nhận vai điều phối, xem thay đổi gần nhất, giảm thiệt hại (quay lui, tắt cờ), báo tình hình, ghi mốc thời gian.
3. Băng thông và tỉ lệ hit của CDN, khóa nóng ở cache metadata, rồi database; dùng CDN, gộp request khi nạp cache.
4. Sắp theo giờ client hoặc theo lúc tới; dùng `seq` do server cấp theo phòng, client sắp theo `seq` và lấp chỗ hổng.
5. Ví dụ: 99,9% tin được lưu và ACK dưới 500 ms trong 30 ngày; đo ở server và client; ngân sách 0,1% số tin.
6. Chặn ghi liên quan, PITR ra instance mới tại 09:59, xuất bảng, nạp lại, đối chiếu dữ liệu sau 10:00, ghi nhận RPO và RTO thật.
