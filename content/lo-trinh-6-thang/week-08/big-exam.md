---
title: Test lớn 2 (tuần 5–8): Hiệu năng, cache, job
---

<!-- exercise -->
Trang danh sách mèo có p95 = 1,8 giây.
1. Nêu các bước đo để tìm nút thắt.
2. Thiết kế cache-aside: key, TTL, khi nào xóa.
3. Chống stampede thế nào?
4. Gửi email sau khi duyệt đơn mà không làm chậm API.

<!-- answer -->
1. Đo p50/p95 từng chặng; xem log SQL (N+1); `EXPLAIN (ANALYZE, BUFFERS)` query chậm; đo CPU, GC, thread pool bằng dotnet-counters.
2. Key `cats:list:{bộ lọc}:{trang}:v{phiên bản}`; TTL 60 giây cộng jitter; khi mèo đổi thì tăng phiên bản.
3. Lock theo key để một request nạp lại, hoặc làm mới sớm; TTL lệch ngẫu nhiên.
4. Ghi job vào bảng outbox trong cùng giao dịch duyệt đơn; BackgroundService đọc và gửi, retry có giới hạn, idempotent.
