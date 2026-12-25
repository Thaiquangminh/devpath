---
title: Test tuần 5: NoSQL và chọn đúng kho dữ liệu
---

## Vì sao không dùng KEYS * trên Redis production?
- [x] Redis chạy lệnh bằng một luồng nên mọi khách phải chờ
- [ ] Lệnh này xóa dữ liệu
- [ ] Lệnh này cần quyền root
- [ ] Kết quả không chính xác
> Dùng SCAN để duyệt từng phần.

## Khóa cache nóng hết hạn và hàng nghìn request cùng tính lại gọi là gì?
- [x] Dồn cục (stampede)
- [ ] Split brain
- [ ] Write skew
- [ ] Bloat
> Chỉ cho một request tính, số còn lại dùng bản cũ.

## Khi nào nên nhúng thay vì tham chiếu trong MongoDB?
- [x] Luôn đọc cùng nhau và số lượng có chặn trên
- [ ] Danh sách tăng không giới hạn
- [ ] Dữ liệu dùng chung nhiều nơi
- [ ] Dữ liệu sửa liên tục từ nhiều chỗ
> Mảng tăng mãi là lỗi thiết kế phổ biến nhất.

## Thứ tự cột trong index theo quy tắc ESR?
- [x] So sánh bằng, sắp xếp, khoảng
- [ ] Khoảng, sắp xếp, so sánh bằng
- [ ] Theo bảng chữ cái
- [ ] Cột dài nhất trước
> Nhờ vậy không phải sắp xếp trong RAM.

## Vì sao LSM-tree ghi nhanh?
- [x] Chỉ ghi tuần tự các file không sửa lại
- [ ] Không cần đĩa
- [ ] Không cần sắp xếp
- [ ] Bỏ qua dữ liệu trùng khi ghi
> Đổi lại phải gộp file và đọc nhiều nơi hơn.

## N bằng 3 thì cặp ghi, đọc nào đảm bảo đọc thấy lần ghi mới nhất?
- [x] Ghi 2, đọc 2
- [ ] Ghi 1, đọc 1
- [ ] Ghi 1, đọc 2
- [ ] Ghi 2, đọc 1
> Cần R + W lớn hơn N.

## Đồng bộ PostgreSQL sang Elasticsearch thế nào cho không lệch?
- [x] Outbox hoặc CDC từ một nguồn sự thật
- [ ] Ứng dụng ghi lần lượt hai nơi
- [ ] Dùng transaction chung
- [ ] Chép tay mỗi tuần
> Ghi hai nơi từ ứng dụng sớm muộn cũng lệch.

## Câu hỏi đầu tiên khi định thêm một loại database mới?
- [x] Hệ hiện tại có làm được không, dựa trên số đo
- [ ] Công nghệ nào đang nổi
- [ ] Công ty lớn dùng gì
- [ ] Giấy phép là gì
> Mỗi hệ thống thêm vào là gánh nặng vận hành nhiều năm.
