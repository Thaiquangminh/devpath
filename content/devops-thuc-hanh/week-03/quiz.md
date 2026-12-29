---
title: Test tuần 3: Kubernetes
---

## Xóa một Pod thuộc Deployment thì sao?
- [x] Pod mới được tạo thay thế
- [ ] Deployment còn lại ít hơn một Pod
- [ ] Pod cũ được khởi động lại tại chỗ
- [ ] Service tạo Pod mới
> Hệ thống luôn sửa thực tế cho khớp mong muốn.

## Service tìm Pod bằng gì?
- [x] Nhãn
- [ ] Tên Deployment
- [ ] Địa chỉ IP khai sẵn
- [ ] Cổng của container
> Nhãn không khớp thì Service không có Pod nào.

## Readiness probe hỏng thì chuyện gì xảy ra?
- [x] Pod ngừng nhận traffic
- [ ] Container bị khởi động lại
- [ ] Pod bị xóa và tạo mới
- [ ] Rollout tự quay về bản trước
> Khởi động lại là việc của liveness.

## Vì sao liveness không nên kiểm tra database?
- [x] Database chậm sẽ làm mọi Pod bị khởi động lại
- [ ] Liveness không mở được kết nối mạng
- [ ] Kiểm database làm lộ chuỗi kết nối
- [ ] Probe chạy quá thưa nên không kịp phát hiện
> Khởi động lại không chữa được database, chỉ làm tệ hơn.

## Secret trong Kubernetes mặc định được bảo vệ thế nào?
- [x] Chỉ mã hóa base64
- [ ] Mã hóa bằng khóa riêng của namespace
- [ ] Chỉ admin cụm đọc được
- [ ] Lưu trong bộ nhớ, không ghi vào etcd
> Cần thêm mã hóa etcd và phân quyền.

## Container vượt memory limit thì sao?
- [x] Bị giết (OOMKilled)
- [ ] Bị bóp CPU
- [ ] Được mượn thêm và không sao
- [ ] Pod chuyển sang `Pending`
> CPU thì bị bóp chậm, bộ nhớ thì bị giết.

## preStop ngủ vài giây để làm gì?
- [x] Chờ danh sách địa chỉ cập nhật trước khi ứng dụng tắt
- [ ] Cho ứng dụng kịp khởi động xong
- [ ] Để liveness không giết nó sớm
- [ ] Chờ database đóng hết kết nối đang mở của Pod này
> Bỏ đi thì có request vẫn tới Pod đang tắt.

## HPA tính phần trăm CPU trên cái gì?
- [x] requests.cpu
- [ ] CPU của cả máy
- [ ] limits.cpu
- [ ] Số nhân mà tiến trình nhìn thấy
> Không khai báo requests thì HPA không hoạt động.

## Pod Pending, Events ghi 'Insufficient cpu'. Nguyên nhân?
- [x] Không máy nào còn đủ CPU để đặt chỗ
- [ ] Pod vượt CPU limit khi đang chạy
- [ ] Ứng dụng đang dùng quá nhiều CPU
- [ ] HPA đã đạt số Pod tối đa
> Xem lại requests hoặc thêm máy.

## Mặc định, Pod trong cụm gọi được Pod nào?
- [x] Mọi Pod, kể cả khác namespace
- [ ] Chỉ Pod cùng namespace
- [ ] Chỉ Pod có chung Service
- [ ] Không Pod nào, cho tới khi có policy
> Cần NetworkPolicy để giới hạn.

## Bạn sửa tay image của một Pod do Deployment quản rồi Pod đó bị thay. Bản sửa còn không?
- [x] Không, Pod mới theo mẫu của Deployment
- [ ] Còn, vì Deployment học theo Pod đang chạy
- [ ] Còn cho tới lần `apply` kế tiếp
- [ ] Còn, nếu Pod mới lên đúng máy cũ

> Muốn đổi thì sửa trạng thái mong muốn.

## `CrashLoopBackOff` nhưng `kubectl logs` trống vì container vừa khởi động lại. Xem gì?
- [x] `kubectl logs --previous`
- [ ] `kubectl describe node`
- [ ] `kubectl logs -f` rồi chờ
- [ ] `kubectl get events` của cả cụm và không xem log

> Log của lần chạy trước mới chứa lỗi.

## Database chậm khiến liveness (có kiểm database) hỏng ở mọi Pod. Chuyện tiếp theo?
- [x] Mọi Pod khởi động lại, tình hình xấu thêm
- [ ] Service chuyển sang database dự phòng
- [ ] Chỉ traffic bị ngắt, Pod vẫn giữ nguyên
- [ ] Kubernetes tạm dừng liveness khi mọi Pod cùng hỏng

> Việc ngừng gửi traffic là của readiness.

## Đổi ConfigMap gắn thành file, ứng dụng chỉ đọc lúc khởi động. Cần làm gì?
- [x] Khởi động lại cuốn chiếu Deployment
- [ ] Chờ kubelet cập nhật file là đủ
- [ ] Sửa thẳng file trong từng Pod
- [ ] Tạo lại Service trỏ tới Pod

> `kubectl rollout restart`, hoặc gắn mã băm vào tên ConfigMap.

## Cập nhật gây lỗi 502 trong vài giây dù ứng dụng tắt êm và `maxUnavailable: 0`. Còn thiếu gì?
- [x] Khoảng chờ `preStop` trước SIGTERM
- [ ] Liveness probe cho Pod mới
- [ ] `maxSurge: 0` khi cập nhật
- [ ] PodDisruptionBudget

> Danh sách địa chỉ cập nhật chậm hơn việc tắt Pod.

## Hai Pod của cùng dịch vụ đều nằm trên một máy, máy chết là mất cả hai. Phòng bằng?
- [x] `topologySpreadConstraints`
- [ ] PodDisruptionBudget
- [ ] Tăng `maxSurge`
- [ ] `priorityClassName`

> PDB không chống được máy chết đột ngột; rải Pod thì có. PDB không chi phối việc xếp Pod lên máy.

## gRPC client giữ một kết nối, thêm 5 Pod mà tải không chia đều. Cách xử lý?
- [x] Cân bằng ở tầng 7 theo từng request
- [ ] Thêm Pod cho tới khi kết nối chia đều
- [ ] Dùng Service loại `NodePort`
- [ ] Bật HPA theo số kết nối

> Service chia theo kết nối, không theo request.

## Namespace muốn cụm từ chối Pod chạy root. Làm gì?
- [x] Gắn mức `restricted` của Pod Security
- [ ] Đặt `NetworkPolicy` chặn mọi chiều
- [ ] Đặt `ResourceQuota` cho namespace
- [ ] Tắt `automountServiceAccountToken`

> Nhãn `pod-security.kubernetes.io/enforce: restricted`.

## StatefulSet khác Deployment ở điểm nào quan trọng cho database?
- [x] Mỗi Pod có tên và ổ đĩa cố định
- [ ] Pod được khởi động song song nên nhanh hơn
- [ ] Dữ liệu được tự sao chép giữa các Pod
- [ ] Không cần khai volume cho Pod nào

> Database cần danh tính và dữ liệu bền theo từng bản sao.

## `kubectl apply` xong nhưng không có Pod nào. Cách lần theo hợp lý?
- [x] Xem Events để biết kẹt ở bước nào
- [ ] Xem log của Pod chưa được tạo
- [ ] Xóa hết rồi `apply` lại nhiều lần
- [ ] Khởi động lại kubelet trên từng máy

> Deployment → ReplicaSet → Pod → scheduler → kubelet: tìm bước bị dừng.

## Deployment có 3 bản sao, không đặt `requests`, cả 3 Pod bị xếp vào một máy đã đầy. Thiếu gì cho scheduler?
- [x] `requests` để biết Pod cần bao nhiêu chỗ
- [ ] `limits` để Pod không bị bóp CPU
- [ ] `readinessProbe` để báo khi Pod bận
- [ ] Nhãn trùng với nhãn của máy

> Scheduler dựa vào `requests` để chọn máy.

## Ứng dụng không gọi API của Kubernetes. Cấu hình nào giảm thiệt hại nếu Pod bị chiếm?
- [x] `automountServiceAccountToken: false`
- [ ] `runAsNonRoot: false`
- [ ] `hostNetwork: true`
- [ ] `imagePullPolicy: Always` cho mọi container

> Không gắn token thì kẻ xấu không có sẵn chìa khóa vào API của cụm.
