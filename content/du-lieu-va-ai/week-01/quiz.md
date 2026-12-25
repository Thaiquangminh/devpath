---
title: Test tuần 1: Thống kê cho người làm phần mềm
---

## Khách hỏi cách đổi mật khẩu, câu trả lời nằm trong 300 bài hướng dẫn. Bài toán này hợp với gì?
- [x] LLM kèm tra cứu tài liệu
- [ ] Hồi quy tuyến tính
- [ ] A/B test
- [ ] Gom nhóm k-means
> Đầu vào và đầu ra đều là ngôn ngữ tự nhiên.

## p95 độ trễ là 800 ms nghĩa là gì?
- [x] 95% request mất không quá 800 ms
- [ ] Trung bình là 800 ms
- [ ] 95% request mất hơn 800 ms
- [ ] Request chậm nhất là 800 ms
> Còn 5% chậm hơn mức đó.

## Có p95 của hai server. Tính p95 chung thế nào?
- [x] Gộp dữ liệu gốc hoặc histogram rồi tính lại
- [ ] Lấy trung bình hai số
- [ ] Lấy số lớn hơn
- [ ] Cộng hai số
> Phân vị không cộng hay chia trung bình được.

## Bản mới tốt hơn trên cả điện thoại lẫn máy tính nhưng tổng lại kém hơn. Đó là gì?
- [x] Nghịch lý Simpson
- [ ] Khớp quá
- [ ] Định luật Goodhart
- [ ] Thiên lệch sống sót
> Do tỉ lệ các nhóm khác nhau giữa hai bản.

## Sự kiện rất hiếm, hệ thống báo nhầm 1%. Điều gì thường đúng?
- [x] Đa số cảnh báo là báo nhầm
- [ ] Đa số cảnh báo là đúng
- [ ] Không có báo nhầm
- [ ] Tỉ lệ nền không ảnh hưởng
> Đây là lỗi bỏ quên tỉ lệ nền.

## Muốn khoảng tin cậy hẹp đi một nửa thì cần mẫu lớn gấp mấy?
- [x] 4 lần
- [ ] 2 lần
- [ ] 8 lần
- [ ] 1,5 lần
> Sai số giảm theo căn bậc hai của cỡ mẫu.

## Khảo sát 100.000 người trong app để biết vì sao người khác bỏ app. Vấn đề là gì?
- [x] Mẫu thiên lệch, tăng cỡ mẫu không sửa được
- [ ] Mẫu quá nhỏ
- [ ] Cần thêm chữ số thập phân
- [ ] Phải dùng trung vị
> Người đã bỏ app không có mặt để trả lời.

## Bootstrap làm gì?
- [x] Rút lại có hoàn từ mẫu nhiều lần để ước lượng dao động
- [ ] Tăng số dữ liệu thật
- [ ] Xóa giá trị lạ
- [ ] Sửa mẫu thiên lệch
> Nó đo độ dao động, không tạo ra thông tin mới.

## p-value = 0,03 nghĩa là gì?
- [x] Nếu hai bản thật ra như nhau thì hiếm khi thấy khác biệt lớn cỡ này
- [ ] 97% bản mới tốt hơn
- [ ] Bản mới tốt hơn 3%
- [ ] 3% người dùng thích bản mới
> p-value tính với giả định không có khác biệt.

## Xem kết quả A/B mỗi ngày và dừng ngay khi p < 0,05 thì sao?
- [x] Tỉ lệ kết luận sai tăng cao hơn 5% nhiều
- [ ] Tiết kiệm mẫu mà vẫn đúng
- [ ] Không ảnh hưởng
- [ ] Lực kiểm định giảm về 0
> Mỗi lần nhìn là thêm một cơ hội gặp may.
