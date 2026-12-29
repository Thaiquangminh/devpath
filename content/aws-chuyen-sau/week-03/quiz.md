---
title: Test tuần 3: Compute
---

## Họ instance "t" có đặc điểm nào?
- [x] CPU dạng burst dùng credit, hợp tải nhẹ hoặc dev
- [ ] Chuyên GPU
- [ ] Tối ưu bộ nhớ cho cơ sở dữ liệu lớn
- [ ] Chỉ chạy được trên Windows
> Họ t dùng cơ chế CPU credit; hết credit thì bị bóp hiệu năng (standard) hoặc bị tính thêm phí (unlimited).

## Dữ liệu trên instance store sẽ ra sao khi máy bị dừng hoặc hỏng?
- [x] Mất
- [ ] Được sao lưu tự động sang S3
- [ ] Chuyển sang EBS
- [ ] Giữ nguyên mãi mãi
> Instance store gắn vật lý và tạm thời; dữ liệu cần bền phải để ở EBS, S3 hoặc DB.

## Cách trả tiền nào hợp nhất cho tải xử lý lô chịu được bị ngắt?
- [x] Spot
- [ ] Dedicated Host
- [ ] On-Demand cố định 3 năm
- [ ] Không thể giảm giá
> Spot rẻ nhưng có thể bị thu hồi sau 2 phút báo trước.

## Vì sao nên bật health check kiểu ELB cho Auto Scaling Group?
- [x] Máy còn chạy nhưng ứng dụng treo vẫn bị phát hiện và thay thế
- [ ] Để máy rẻ hơn
- [ ] Để bỏ cần security group
- [ ] Để tắt log
> Health check EC2 chỉ biết máy còn sống, không biết ứng dụng có phục vụ được hay không.

## Điều kiện nào cần để ứng dụng scale ngang tốt?
- [x] Stateless: session và file nằm ở dịch vụ dùng chung
- [ ] Lưu session trên đĩa của máy
- [ ] Đóng cứng địa chỉ IP của máy
- [ ] Chạy một máy duy nhất
> Máy nào cũng phải thay thế được; trạng thái đặt ở Redis, DB hoặc S3.

## Cold start của Lambda là gì?
- [x] Thời gian tạo môi trường thực thi mới khi chưa có môi trường nóng
- [ ] Thời gian chờ thanh toán
- [ ] Lỗi mạng của VPC
- [ ] Việc xóa hàm
> Khởi tạo runtime và mã lần đầu làm yêu cầu đầu chậm hơn.

## Khởi tạo client SDK nên đặt ở đâu trong hàm Lambda?
- [x] Ngoài handler, để dùng lại giữa các lần gọi
- [ ] Trong handler mỗi lần gọi
- [ ] Trong biến môi trường
- [ ] Không cần khởi tạo
> Môi trường được tái sử dụng nên khởi tạo ngoài handler tiết kiệm thời gian.

## Với yêu cầu mất hơn 30 giây, mẫu thiết kế phù hợp với API là gì?
- [x] Trả 202 kèm mã công việc, xử lý bất đồng bộ, client hỏi lại hoặc nhận thông báo
- [ ] Tăng timeout vô hạn
- [ ] Bắt client giữ kết nối
- [ ] Bỏ qua yêu cầu
> API Gateway có giới hạn thời gian; việc dài nên chạy nền.
