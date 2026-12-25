---
title: Test tuần 4: Hiệu năng ở tầng web và dữ liệu
---

## Trong pipeline chịu lỗi, timeout của từng lần gọi đặt ở đâu?
- [x] Bên trong lớp thử lại
- [ ] Bên ngoài lớp thử lại
- [ ] Không cần khi đã có thử lại
- [ ] Trong database
> Nhờ vậy một lần treo bị cắt và còn cơ hội thử lại.

## Lỗi nào KHÔNG nên thử lại?
- [x] 400 Bad Request
- [ ] 503 Service Unavailable
- [ ] Mất kết nối tạm thời
- [ ] 429 sau khi chờ Retry-After
> Yêu cầu sai thì gửi lại vẫn sai.

## Nhược điểm của việc truyền thẳng dữ liệu lớn từ database cho client chậm?
- [x] Kết nối database bị giữ suốt thời gian tải
- [ ] Tốn bộ nhớ gấp đôi
- [ ] Không dùng được với JSON
- [ ] Client không hủy được
> File lớn nên tạo ở nền và đưa lên object storage.

## 400 truy vấn mỗi giây, mỗi lượt giữ kết nối 50 ms. Trung bình cần bao nhiêu kết nối?
- [x] 20
- [ ] 400
- [ ] 8
- [ ] 200
> Định luật Little: 400 × 0,05.

## Cách nhanh nhất để nạp hàng trăm nghìn dòng vào PostgreSQL?
- [x] COPY nhị phân
- [ ] INSERT từng dòng, mỗi dòng một commit
- [ ] Tăng pool kết nối
- [ ] SELECT FOR UPDATE
> Cần xử lý trùng thì COPY vào bảng tạm rồi INSERT ... ON CONFLICT.

## Vì sao load test mô hình đóng dễ che vấn đề?
- [x] Server chậm thì người ảo gửi chậm lại, tải tự giảm
- [ ] Nó không đo được độ trễ
- [ ] Nó chỉ chạy một phút
- [ ] Nó luôn dùng cache
> Mô hình mở giữ nguyên tốc độ gửi.

## Vì sao không nên chạy hệ thống thường xuyên ở mức 90% sức chứa?
- [x] Độ trễ tăng vọt gần điểm bão hòa và không còn dư khi có đỉnh
- [ ] CPU sẽ hỏng
- [ ] GC bị tắt
- [ ] Kestrel từ chối kết nối ở 90%
> Thời gian chờ tỉ lệ với 1 / (1 − mức sử dụng).

## Header cache đúng cho phản hồi riêng của người đăng nhập?
- [x] private, no-store
- [ ] public, max-age=31536000
- [ ] public, immutable
- [ ] Không cần header nào
> Nếu để public, CDN có thể trả dữ liệu người này cho người khác.
