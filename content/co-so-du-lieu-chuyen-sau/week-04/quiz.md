---
title: Test tuần 4: Vận hành database
---

## Thêm cột có giá trị mặc định là hằng số trên bảng lớn thì sao?
- [x] Tức thì, nhưng vẫn cần khóa trong chốc lát
- [ ] Viết lại cả bảng
- [ ] Không làm được
- [ ] Chặn đọc nhiều giờ
> Default thay đổi theo từng dòng như gen_random_uuid mới phải viết lại.

## Vì sao dùng NOT VALID rồi VALIDATE?
- [x] Bước quét dữ liệu cũ không chặn đọc ghi
- [ ] Để bỏ qua dữ liệu sai mãi mãi
- [ ] Vì nhanh gấp đôi
- [ ] Vì PostgreSQL bắt buộc
> Dòng mới bị kiểm tra ngay từ bước đầu.

## PITR cần những gì?
- [x] Một bản sao gốc và toàn bộ WAL từ lúc đó
- [ ] Chỉ pg_dump mới nhất
- [ ] Một replica đồng bộ
- [ ] Log của ứng dụng
> Phát lại WAL tới đúng thời điểm mong muốn.

## Có người xóa nhầm bảng, nên khôi phục ở đâu?
- [x] Ra máy khác rồi lấy riêng bảng đó về
- [ ] Đè lên production
- [ ] Trên replica
- [ ] Trong cùng database
> Đè lên là mất mọi thứ ghi sau thời điểm đó.

## Split brain là gì?
- [x] Hai máy cùng tưởng mình là máy chính và cùng nhận ghi
- [ ] Replica trễ
- [ ] Hết kết nối
- [ ] Index hỏng
> Phải cô lập máy cũ trước khi thăng cấp máy mới.

## Lý do tốt nhất để phân vùng theo thời gian?
- [x] Xóa dữ liệu cũ tức thì bằng cách bỏ cả phân vùng
- [ ] Mọi truy vấn đều nhanh hơn
- [ ] Không cần index
- [ ] Tăng số kết nối
> Truy vấn không lọc theo cột phân vùng còn chậm hơn.

## 20 pod dùng Npgsql với cấu hình pool mặc định có thể mở bao nhiêu kết nối?
- [x] Tới 2.000
- [ ] 20
- [ ] 100
- [ ] Không giới hạn được
> Mặc định Maximum Pool Size là 100 cho mỗi pod.

## PgBouncer chế độ transaction không dùng được với gì?
- [x] SET theo phiên và advisory lock theo phiên
- [ ] SELECT
- [ ] Transaction
- [ ] Index
> Mỗi transaction có thể chạy trên một kết nối thật khác nhau.
