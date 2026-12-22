---
title: Test tuần 8: IaC, CI/CD và kiến trúc
---

## Lợi ích lớn nhất của hạ tầng bằng mã là gì?
- [x] Lặp lại được, có lịch sử và review như mã
- [ ] Không cần kiểm thử
- [ ] Không bao giờ có lỗi
- [ ] Không cần tài khoản AWS
> IaC cho môi trường giống nhau, có version và quy trình review.

## Vì sao nên đọc change set trước khi áp dụng thay đổi CloudFormation?
- [x] Để biết tài nguyên nào bị thay thế (xóa và tạo lại)
- [ ] Để bỏ qua kiểm tra
- [ ] Để đổi Region
- [ ] Để tắt log
> Một số thuộc tính đổi gây replacement, có thể mất dữ liệu.

## State của Terraform nên được lưu ở đâu cho đội?
- [x] Backend từ xa (ví dụ S3 có khóa), mã hóa, không commit vào Git
- [ ] Trong repo Git công khai
- [ ] Trên máy mỗi người một bản
- [ ] Trong tên bucket
> State chứa thông tin nhạy cảm và phải dùng chung có khóa.

## Ưu điểm chính của OIDC so với access key trong secrets của CI?
- [x] Token ngắn hạn theo từng lần chạy, giới hạn theo repo và nhánh, không có khóa dài hạn
- [ ] Nhanh hơn gấp 10 lần
- [ ] Không cần IAM role
- [ ] Cho phép mọi repo
> Không có bí mật tĩnh để lộ, và trust policy giới hạn được nguồn.

## Vì sao phải giới hạn iam:PassRole trong role triển khai?
- [x] Tránh pipeline gán một role mạnh hơn cho dịch vụ để leo thang đặc quyền
- [ ] Để giảm chi phí
- [ ] Để tăng tốc build
- [ ] Vì PassRole không tồn tại
> PassRole cho phép trao role cho dịch vụ; cần giới hạn đúng role.

## Sẵn sàng của ba thành phần nối tiếp 99,95%, 99,95% và 99,99% xấp xỉ bao nhiêu?
- [x] Khoảng 99,89%
- [ ] 99,99%
- [ ] 99,95%
- [ ] 100%
> Nhân các xác suất: thấp hơn từng thành phần.

## Chiến lược DR nào giữ dữ liệu luôn sao chép và hệ thống tối thiểu đang chạy, còn lại bật khi có sự cố?
- [x] Pilot Light
- [ ] Backup & Restore
- [ ] Active/Active
- [ ] Không có DR
> Pilot Light giữ lõi (như CSDL) chạy, các phần còn lại dựng khi cần.

## Trước khi mua Savings Plans nên làm gì?
- [x] Đo tải nền ổn định trong nhiều tuần rồi mới cam kết
- [ ] Mua theo dự đoán lạc quan nhất
- [ ] Mua cho mọi dịch vụ
- [ ] Không cần đo
> Cam kết sai quy mô gây lãng phí; dựa vào tải thật đã đo.
