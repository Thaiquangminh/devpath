---
title: Test tuần 5: Vận hành
---

## RED gồm những gì?
- [x] Tốc độ request, tỉ lệ lỗi, thời gian xử lý
- [ ] RAM, Ethernet, Disk
- [ ] Release, Edit, Deploy
- [ ] Read, Execute, Delete
> Ba con số cho mỗi dịch vụ.

## Vì sao không dùng user_id làm nhãn trong Prometheus?
- [x] Tạo ra quá nhiều chuỗi số liệu
- [ ] Prometheus không nhận số
- [ ] Vì nhãn phải viết hoa
- [ ] Vì làm sai múi giờ
> Mã người dùng để ở log và dấu vết.

## Thứ tự đúng khi tính tổng tốc độ của một counter?
- [x] rate trước, sum sau
- [ ] sum trước, rate sau
- [ ] Chỉ cần sum
- [ ] Chỉ cần max
> Làm ngược sẽ có đỉnh giả khi Pod khởi động lại.

## SLO 99,9% trong 30 ngày cho phép hỏng hoàn toàn bao lâu?
- [x] Khoảng 43 phút
- [ ] Khoảng 7 giờ
- [ ] Khoảng 4 phút
- [ ] Khoảng 1 ngày
> 0,1% của 43.200 phút.

## Cảnh báo nào đáng đánh thức người trực?
- [x] Khách đang gặp lỗi và ngân sách bị tiêu nhanh
- [ ] CPU một máy 85%
- [ ] Có bản cập nhật mới
- [ ] Ổ đĩa đã dùng 40%
> Báo theo triệu chứng khách cảm nhận.

## Vì sao cảnh báo burn rate dùng thêm cửa sổ ngắn?
- [x] Để tự tắt nhanh khi đã sửa xong
- [ ] Để tốn ít bộ nhớ
- [ ] Để kêu nhiều hơn
- [ ] Vì Prometheus bắt buộc
> Cả hai cửa sổ cùng vượt mới kêu.

## Việc đầu tiên khi có sự cố sau một lần triển khai?
- [x] Quay lại bản trước để giảm thiệt hại
- [ ] Tìm nguyên nhân gốc trước
- [ ] Tìm người gây lỗi
- [ ] Viết báo cáo
> Giảm thiểu trước, điều tra sau.

## Chỉ huy sự cố nên làm gì?
- [x] Điều phối và quyết định, không tự gõ lệnh
- [ ] Tự sửa mọi thứ
- [ ] Chỉ ghi chép
- [ ] Chờ sếp quyết định
> Có người giữ cái nhìn chung.

## Phân tích sau sự cố không đổ lỗi tập trung vào gì?
- [x] Vì sao hệ thống để lỗi đó xảy ra và lọt qua
- [ ] Ai gõ sai lệnh
- [ ] Mức phạt
- [ ] Số dòng log
> Đổi hệ thống mới tránh được lần sau.

## Khi nào một bản sao lưu được coi là đáng tin?
- [x] Khi đã khôi phục thử thành công
- [ ] Khi file đủ lớn
- [ ] Khi chạy mỗi đêm
- [ ] Khi có tên theo ngày
> Sao lưu chưa thử khôi phục thì coi như chưa có.
