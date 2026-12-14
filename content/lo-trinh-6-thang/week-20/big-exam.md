---
title: Test lớn 5 (tuần 17–20): Vận hành và system design
---

<!-- exercise -->
1. Đặt 2 SLO cho CatHub.
2. Thiết kế chat giữa người xin nuôi và admin: transport, lưu trữ, offline, chống trùng.
3. DB chính hỏng: bạn làm gì?

<!-- answer -->
1. Ví dụ: 99,9% request không lỗi 5xx trong 30 ngày; 95% request đọc dưới 300ms.
2. WebSocket (SignalR) và backplane; lưu message với số thứ tự theo phòng; unique `client_message_id`; offline thì push và đồng bộ sau số thứ tự cuối.
3. Theo runbook: xác nhận, báo sự cố, failover hoặc restore theo thời điểm, kiểm tra dữ liệu theo RPO/RTO, rồi viết postmortem.
