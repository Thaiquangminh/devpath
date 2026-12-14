---
title: Test tuần 16: AWS triển khai ứng dụng
---

## Migration production nên chạy thế nào?
- [x] Qua pipeline, có backup và kế hoạch lùi
- [ ] Gõ tay trực tiếp
- [ ] Mỗi instance tự chạy đồng thời
- [ ] Không cần thử
> Tránh chạy đua và thao tác nhầm.

## Đổi tên cột không downtime theo cách nào?
- [x] Expand rồi contract qua nhiều bước
- [ ] Đổi tên ngay giờ cao điểm
- [ ] Xóa bảng
- [ ] Tắt API
> Code cũ và mới cùng chạy được.

## Upload file lớn lên S3 nên đi đường nào?
- [x] Client dùng presigned URL
- [ ] Qua API rồi giữ trong RAM
- [ ] Lưu base64 vào DB
- [ ] Gửi email
> API chỉ cấp quyền.

## Giới hạn thời gian chạy tối đa của một lần gọi Lambda?
- [x] 15 phút
- [ ] 1 phút
- [ ] 24 giờ
- [ ] Không giới hạn
> Việc dài hơn cần giải pháp khác.

## Cold start là gì?
- [x] Độ trễ khi Lambda phải tạo môi trường mới
- [ ] Máy chủ quá lạnh
- [ ] Lỗi mạng
- [ ] Hết quota S3
> Ảnh hưởng request đầu.

## Lambda đọc SQS lỗi một phần batch nên làm gì?
- [x] Báo riêng các message lỗi
- [ ] Ném lỗi cho cả batch mãi
- [ ] Bỏ qua hết
- [ ] Xóa queue
> Tránh xử lý lại message đã xong.

## Health check của ALB thất bại liên tục thì sao?
- [x] Ngừng gửi traffic tới target đó
- [ ] Xóa VPC
- [ ] Tăng giá
- [ ] Không gì cả
> ECS còn thay task lỗi.

## Nên đặt cảnh báo chi phí khi nào?
- [x] Trước khi tạo tài nguyên
- [ ] Sau khi nhận hóa đơn
- [ ] Không cần
- [ ] Mỗi năm một lần
> AWS Budgets giúp phát hiện sớm.
