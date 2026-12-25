---
title: Test tuần 1: Mô hình dữ liệu và SQL nâng cao
---

## Vì sao kiểm tra trùng email ở ứng dụng là chưa đủ?
- [x] Hai request cùng lúc có thể cùng thấy là chưa có
- [ ] Ứng dụng không đọc được database
- [ ] Email không so sánh được
- [ ] Database luôn chậm hơn
> Chỉ ràng buộc UNIQUE mới chặn được trường hợp đua.

## Điều gì xảy ra khi NOT IN gặp một giá trị NULL trong danh sách?
- [x] Kết quả thành không biết nên không dòng nào được trả về
- [ ] NULL bị bỏ qua
- [ ] Báo lỗi cú pháp
- [ ] Trả về mọi dòng
> Dùng NOT EXISTS để tránh.

## Vì sao lưu giá vào dòng hàng của đơn không phải trùng lặp?
- [x] Đó là giá tại thời điểm mua, không đổi theo giá hiện hành
- [ ] Vì số không chiếm chỗ
- [ ] Vì để join nhanh hơn
- [ ] Vì PostgreSQL yêu cầu
> Hỏi xem khi giá gốc đổi thì giá trị này có phải đổi theo không.

## Dùng gì để chặn hai lịch đặt phòng chồng giờ?
- [x] Exclusion constraint trên phòng và khoảng thời gian
- [ ] CHECK trên từng dòng
- [ ] Khóa ngoại
- [ ] Index thường
> CHECK chỉ nhìn được một dòng.

## sum bị nhân lên sau khi thêm một join, vì sao?
- [x] Quan hệ một nhiều thứ hai làm mỗi dòng lặp lại
- [ ] Kiểu dữ liệu tràn
- [ ] Thiếu ORDER BY
- [ ] Index hỏng
> Gộp từng bên trước khi join.

## Kiểu nào nên dùng cho thời điểm xảy ra sự kiện?
- [x] timestamptz
- [ ] timestamp
- [ ] text
- [ ] date
> Nó đại diện cho một khoảnh khắc, không phụ thuộc múi giờ của phiên.

## Nhược điểm chính của UUID v4 làm khóa chính?
- [x] Ngẫu nhiên nên ghi rải khắp index
- [ ] Dễ bị trùng
- [ ] Không dùng được làm khóa ngoại
- [ ] Chỉ dùng được với JSON
> UUID v7 tăng theo thời gian nên khắc phục được.

## Phần nào nên để trong JSONB?
- [x] Thuộc tính linh hoạt, ít khi lọc hoặc ràng buộc
- [ ] Trạng thái đơn hàng
- [ ] Khóa ngoại tới khách
- [ ] Tổng tiền cần cộng báo cáo
> Thứ hay lọc và cần ràng buộc phải là cột.
