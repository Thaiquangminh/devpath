---
title: Test tuần 2: Lưu trữ, index và bộ tối ưu
---

## UPDATE trong PostgreSQL thực chất làm gì?
- [x] Ghi một phiên bản dòng mới và đánh dấu bản cũ hết hạn
- [ ] Sửa ngay tại chỗ
- [ ] Xóa cả trang rồi ghi lại
- [ ] Chỉ ghi vào WAL
> Bản cũ thành dòng chết chờ VACUUM.

## Điều kiện để UPDATE được HOT?
- [x] Không đổi cột có index và trang còn chỗ
- [ ] Bảng có khóa ngoại
- [ ] Dùng SSD
- [ ] Bảng nhỏ hơn 1 GB
> Khi đó index không phải sửa.

## Truy vấn lọc a bằng một giá trị và sắp xếp theo b nên có index nào?
- [x] (a, b)
- [ ] (b, a)
- [ ] (a) và (b) riêng
- [ ] (b)
> Bằng trước, sắp xếp sau.

## Vì sao điều kiện date(created_at) = ngày không dùng được index trên created_at?
- [x] Cột bị bọc trong hàm
- [ ] date không phải kiểu dữ liệu
- [ ] Index chỉ dùng cho số
- [ ] Thiếu quyền
> Viết thành khoảng nửa mở trên chính cột đó.

## Bộ tối ưu quét cả bảng dù có index khi điều kiện khớp 90% dòng. Đánh giá?
- [x] Hợp lý, vì đọc tuần tự rẻ hơn nhảy từng dòng
- [ ] Lỗi, cần ép dùng index
- [ ] Index bị hỏng
- [ ] Thiếu RAM
> Index chỉ lợi khi lấy phần nhỏ của bảng.

## BRIN hợp với bảng nào?
- [x] Bảng rất lớn ghi theo thứ tự thời gian
- [ ] Bảng nhỏ cập nhật liên tục
- [ ] Cột email ngẫu nhiên
- [ ] Cột JSONB
> Nó cần thứ tự vật lý tương quan với giá trị.

## Dấu hiệu quan trọng nhất cần tìm trong EXPLAIN ANALYZE?
- [x] Số dòng đoán lệch xa số dòng thật
- [ ] cost lớn
- [ ] Tên bảng dài
- [ ] Có chữ Hash
> Đoán sai số dòng là gốc của phần lớn kế hoạch tệ.

## Nên ưu tiên sửa truy vấn nào?
- [x] Truy vấn có tổng thời gian lớn nhất
- [ ] Truy vấn dài nhất
- [ ] Truy vấn chạy một lần mỗi tháng
- [ ] Truy vấn có nhiều join nhất
> Nhanh nhưng chạy hàng triệu lần vẫn đáng sửa hơn.
