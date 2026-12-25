---
title: Test tuần 4: Hạ tầng bằng mã
---

## Trong terraform plan, ký hiệu -/+ nghĩa là gì?
- [x] Xóa rồi tạo lại
- [ ] Sửa tại chỗ
- [ ] Chỉ đọc
- [ ] Không thay đổi
> Trên database thì có thể mất dữ liệu.

## State của Terraform dùng để làm gì?
- [x] Nối resource trong code với vật thật
- [ ] Lưu log ứng dụng
- [ ] Lưu bản sao code
- [ ] Tăng tốc mạng
> Mất state thì Terraform tưởng chưa có gì.

## Vì sao không để state trong git?
- [x] Chứa bí mật dạng chữ thường và không có khóa
- [ ] Vì file nhị phân
- [ ] Vì git không nhận JSON
- [ ] Vì làm chậm plan
> Dùng backend từ xa có mã hóa và khóa.

## Chuyển resource vào module mà không tạo lại thì dùng gì?
- [x] Khối moved
- [ ] terraform destroy
- [ ] Đổi tên bằng tay trên cloud
- [ ] Xóa state
> Khối này nằm trong code nên được review.

## Có người sửa tay hạ tầng trên console. Terraform phát hiện khi nào?
- [x] Ở lần plan tiếp theo
- [ ] Ngay lập tức
- [ ] Không bao giờ
- [ ] Khi hết hạn chứng chỉ
> Vì vậy nên chạy plan định kỳ.

## Đánh dấu sensitive = true thì giá trị trong state ra sao?
- [x] Vẫn là chữ thường
- [ ] Được mã hóa
- [ ] Bị xóa
- [ ] Được băm
> Nó chỉ ẩn giá trị trên màn hình.

## configMapGenerator của Kustomize gắn mã băm vào tên để làm gì?
- [x] Đổi cấu hình thì Pod tự được cập nhật
- [ ] Giấu nội dung
- [ ] Giảm dung lượng
- [ ] Tránh trùng namespace
> Tên đổi làm Deployment đổi theo.

## Cài một phần mềm có sẵn như Prometheus vào cụm thì thường dùng gì?
- [x] Helm chart
- [ ] Viết lại từ đầu
- [ ] docker run
- [ ] SSH vào từng máy
> Helm sinh ra để đóng gói và phân phối.

## Lợi ích bảo mật chính của GitOps kiểu kéo?
- [x] CI không cần quyền vào cụm
- [ ] Không cần git nữa
- [ ] Mã nguồn tự mã hóa
- [ ] Không cần review
> Cụm tự kéo cấu hình về.

## Bật selfHeal thì thay đổi tay trên cụm sẽ thế nào?
- [x] Bị đưa về đúng như trong git
- [ ] Được ghi vào git
- [ ] Được giữ mãi
- [ ] Làm cụm dừng
> Git là nguồn sự thật duy nhất.
