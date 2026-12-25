---
title: Test tuần 3: Kubernetes
---

## Xóa một Pod thuộc Deployment thì sao?
- [x] Pod mới được tạo thay thế
- [ ] Ứng dụng mất hẳn
- [ ] Deployment bị xóa theo
- [ ] Service đổi địa chỉ
> Hệ thống luôn sửa thực tế cho khớp mong muốn.

## Service tìm Pod bằng gì?
- [x] Nhãn
- [ ] Tên Pod
- [ ] Địa chỉ IP cố định
- [ ] Tên image
> Nhãn không khớp thì Service không có Pod nào.

## Readiness probe hỏng thì chuyện gì xảy ra?
- [x] Pod ngừng nhận traffic
- [ ] Container bị khởi động lại
- [ ] Pod bị xóa
- [ ] Máy bị khởi động lại
> Khởi động lại là việc của liveness.

## Vì sao liveness không nên kiểm tra database?
- [x] Database chậm sẽ làm mọi Pod bị khởi động lại
- [ ] Vì database không hỗ trợ HTTP
- [ ] Vì tốn tiền
- [ ] Vì Kubernetes cấm
> Khởi động lại không chữa được database, chỉ làm tệ hơn.

## Secret trong Kubernetes mặc định được bảo vệ thế nào?
- [x] Chỉ mã hóa base64
- [ ] Mã hóa AES bằng mật khẩu riêng
- [ ] Không ai đọc được
- [ ] Tự đổi mỗi ngày
> Cần thêm mã hóa etcd và phân quyền.

## Container vượt memory limit thì sao?
- [x] Bị giết (OOMKilled)
- [ ] Bị chạy chậm lại
- [ ] Được cấp thêm
- [ ] Chuyển sang máy khác
> CPU thì bị bóp chậm, bộ nhớ thì bị giết.

## preStop ngủ vài giây để làm gì?
- [x] Chờ danh sách địa chỉ cập nhật trước khi ứng dụng tắt
- [ ] Để tiết kiệm CPU
- [ ] Để xóa log
- [ ] Để tải image mới
> Bỏ đi thì có request vẫn tới Pod đang tắt.

## HPA tính phần trăm CPU trên cái gì?
- [x] requests.cpu
- [ ] CPU của cả máy
- [ ] limits.memory
- [ ] Số Pod tối đa
> Không khai báo requests thì HPA không hoạt động.

## Pod Pending, Events ghi 'Insufficient cpu'. Nguyên nhân?
- [x] Không máy nào còn đủ CPU để đặt chỗ
- [ ] Ứng dụng bị treo
- [ ] Image sai tên
- [ ] Thiếu ConfigMap
> Xem lại requests hoặc thêm máy.

## Mặc định, Pod trong cụm gọi được Pod nào?
- [x] Mọi Pod, kể cả khác namespace
- [ ] Chỉ Pod cùng Deployment
- [ ] Chỉ Pod cùng máy
- [ ] Không Pod nào
> Cần NetworkPolicy để giới hạn.
