---
title: Test lớn 6 (tuần 21–24): Bảo mật dữ liệu, refactor, quan sát
---

<!-- exercise -->
1. Phân loại dữ liệu CatHub và cách bảo vệ.
2. Viết một ADR ngắn cho việc thêm Redis.
3. Nêu kế hoạch tìm nguyên nhân khi p99 tăng gấp đôi sau một lần deploy.

<!-- answer -->
1. Công khai (tên, ảnh mèo); cá nhân (email, địa chỉ): TLS, mã hóa khi lưu, phân quyền, không ghi log; secret: secret manager và xoay vòng.
2. Bối cảnh: đọc nhiều, p95 vượt mục tiêu. Quyết định: cache-aside cho danh sách. Hệ quả: thêm thành phần phải vận hành, dữ liệu trễ tối đa bằng TTL.
3. So metric trước và sau deploy; rollback nếu ảnh hưởng người dùng; dùng trace tìm span chậm; kiểm tra query plan; thêm guard hiệu năng.
