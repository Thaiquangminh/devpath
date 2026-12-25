---
title: Test tuần 2: CI/CD và phát hành
---

## Test lúc đỏ lúc xanh nên xử lý thế nào?
- [x] Tách khỏi cổng chặn, giao người sửa có hạn
- [ ] Bấm chạy lại mãi
- [ ] Xóa hết test
- [ ] Tăng thời gian chờ của CI
> Để lâu thì đội mất niềm tin vào CI.

## Vì sao ghim action theo SHA thay vì tag?
- [x] Tag có thể bị trỏ sang code khác
- [ ] SHA chạy nhanh hơn
- [ ] Tag không chạy trên Linux
- [ ] SHA tự cập nhật
> Vụ tj-actions/changed-files năm 2025 xảy ra theo cách đó.

## Tiêu đề PR đưa thẳng vào lệnh run bằng ${{ }} có nguy cơ gì?
- [x] Chèn lệnh vào shell
- [ ] Sai múi giờ
- [ ] Làm hỏng cache
- [ ] Mất log
> Đưa qua biến môi trường để shell coi là dữ liệu.

## OIDC trong CI thay thế cho điều gì?
- [x] Khóa cloud dài hạn lưu trong secrets
- [ ] File Dockerfile
- [ ] Bảo vệ nhánh
- [ ] Test tích hợp
> Mỗi job nhận quyền tạm, hết hạn là vô dụng.

## 'Build một lần' nghĩa là gì?
- [x] Cùng một artifact đi qua mọi môi trường
- [ ] Mỗi môi trường build riêng một lần
- [ ] Chỉ build khi phát hành lớn
- [ ] Mỗi ngày build một lần
> Thứ đã test chính là thứ lên production.

## Test khói sau triển khai nên kiểm tra cả gì ngoài mã 200?
- [x] Phiên bản đang chạy
- [ ] Màu giao diện
- [ ] Số dòng code
- [ ] Tên nhánh git
> Bản cũ vẫn trả 200 khi triển khai hỏng âm thầm.

## Điểm mạnh nhất của xanh/lam là gì?
- [x] Quay lại gần như tức thì
- [ ] Tốn ít tài nguyên nhất
- [ ] Không cần load balancer
- [ ] Tự đổi schema
> Bộ cũ vẫn còn đó, chỉ cần chuyển luồng.

## Đổi tên cột an toàn khi hệ thống đang chạy thì làm thế nào?
- [x] Thêm cột mới, ghi cả hai, chuyển đọc, rồi mới xóa cột cũ
- [ ] RENAME ngay lúc triển khai
- [ ] Xóa cột cũ trước
- [ ] Tắt database năm phút
> Bản cũ và mới luôn có lúc chạy cùng nhau.

## ALTER TABLE ở PostgreSQL đang chờ khóa thì các SELECT đến sau ra sao?
- [x] Cũng phải xếp hàng chờ
- [ ] Chạy bình thường
- [ ] Bị hủy ngay
- [ ] Đọc từ bản sao
> Vì vậy cần đặt lock_timeout.

## Canary nên so sánh bản mới với gì?
- [x] Bản cũ chạy cùng lúc
- [ ] Số liệu tuần trước
- [ ] Môi trường staging
- [ ] Cảm nhận của đội
> So cùng lúc mới loại được khác biệt theo giờ.
