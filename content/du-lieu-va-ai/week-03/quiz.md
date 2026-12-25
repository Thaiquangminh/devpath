---
title: Test tuần 3: Machine Learning căn bản
---

## Mô hình đạt 99% ngay lần đầu. Nghi ngờ điều gì trước?
- [x] Rò rỉ dữ liệu
- [ ] Khớp thiếu
- [ ] Tốc độ học quá nhỏ
- [ ] Thiếu GPU
> Kiểm tra cột nào chỉ có sau khi biết kết quả.

## Dữ liệu có yếu tố thời gian thì chia thế nào?
- [x] Huấn luyện bằng quá khứ, đo bằng tương lai
- [ ] Chia ngẫu nhiên
- [ ] Chia theo bảng chữ cái
- [ ] Không cần chia
> Phải giống lúc dùng thật.

## Tập test dùng để làm gì?
- [x] Đo một lần ở cuối
- [ ] Chọn siêu tham số
- [ ] Tăng dữ liệu huấn luyện
- [ ] Tính trung bình để chuẩn hóa
> Dùng nhiều lần thì nó thành tập kiểm định.

## Tốc độ học quá lớn thì sao?
- [x] Hàm mất mát có thể tăng dần
- [ ] Luôn hội tụ nhanh hơn
- [ ] Mô hình khớp quá
- [ ] Không ảnh hưởng
> Mỗi bước nhảy qua đáy sang chỗ cao hơn.

## Precision là gì?
- [x] Trong số bị báo 'có', bao nhiêu phần đúng
- [ ] Trong số thật 'có', bắt được bao nhiêu
- [ ] Tỉ lệ đoán đúng nói chung
- [ ] Tỉ lệ bỏ sót
> Bắt được bao nhiêu là recall.

## Nhãn dương chỉ 1%. Chỉ số nào dễ gây ảo tưởng nhất?
- [x] Accuracy
- [ ] PR AUC
- [ ] Recall
- [ ] Precision
> Luôn đoán 'không' đã đạt 99%.

## Bỏ sót đắt gấp nhiều lần báo nhầm thì ngưỡng nên thế nào?
- [x] Thấp hơn 0,5
- [ ] Đúng 0,5
- [ ] Cao hơn 0,9
- [ ] Không liên quan tới chi phí
> Chấp nhận báo nhầm nhiều hơn để ít bỏ sót.

## Dữ liệu bảng cỡ vừa, nên thử mô hình nào sau mốc so sánh tuyến tính?
- [x] Gradient boosting
- [ ] Mạng nơ-ron lớn
- [ ] LLM
- [ ] PCA
> Mạnh, rẻ và ít phải chuẩn bị dữ liệu.

## Cây quyết định không giới hạn: train 1,0 và kiểm định 0,65. Đó là gì?
- [x] Khớp quá
- [ ] Khớp thiếu
- [ ] Trôi dữ liệu
- [ ] Hiệu chỉnh tốt
> Mô hình học thuộc cả nhiễu.

## Vì sao phải chuẩn hóa trước k-means?
- [x] Cột có giá trị lớn sẽ lấn át khoảng cách
- [ ] Để có nhãn
- [ ] Để chạy trên GPU
- [ ] Vì k-means không nhận số âm
> k-means dựa vào khoảng cách.
