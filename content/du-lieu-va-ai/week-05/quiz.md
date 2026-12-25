---
title: Test tuần 5: Đưa AI vào sản phẩm
---

## Bắt đầu bộ đánh giá bằng gì tốt nhất?
- [x] 30–50 ca lấy từ câu hỏi và lỗi thật
- [ ] 10.000 ca do AI sinh
- [ ] Cảm nhận của đội
- [ ] Bảng xếp hạng trên mạng
> Ca thật phản ánh đúng việc người dùng cần.

## Mô hình chấm đồng thuận với người 90% nhưng kappa bằng 0. Kết luận?
- [x] Nó không tốt hơn trùng hợp ngẫu nhiên
- [ ] Dùng được ngay
- [ ] Người chấm sai
- [ ] Cần thang điểm 1–10
> Khi 90% ca đều đạt, luôn cho đạt cũng trùng 90%.

## Prompt mới hơn 2 điểm trên 50 ca. Nên hiểu thế nào?
- [x] Có thể chỉ là nhiễu, cần so theo cặp và khoảng tin cậy
- [ ] Chắc chắn tốt hơn
- [ ] Chắc chắn tệ hơn
- [ ] Phát hành ngay
> 2 điểm trên 50 ca chỉ là một ca.

## Vì sao không mở file pickle từ nguồn lạ?
- [x] Mở file có thể chạy code của người tạo
- [ ] File quá lớn
- [ ] Nó không có kiểu dữ liệu
- [ ] Nó chỉ chạy trên Linux
> Dùng định dạng như ONNX khi trao đổi.

## Lệch giữa huấn luyện và phục vụ là gì?
- [x] Đặc trưng được tính khác nhau ở hai nơi
- [ ] Mô hình chạy chậm
- [ ] Hai mô hình khác phiên bản web
- [ ] Thiếu nhãn
> Mô hình sai mà không báo lỗi.

## Chấm điểm khách để gửi email mỗi sáng, nên phục vụ kiểu nào?
- [x] Tính sẵn theo lô ban đêm
- [ ] API thời gian thực
- [ ] Chạy trên điện thoại
- [ ] Agent
> Không cần tức thì thì chọn cách ít thứ hỏng nhất.

## Chạy bóng (shadow) nghĩa là gì?
- [x] Mô hình mới nhận request thật nhưng kết quả chỉ được ghi lại
- [ ] Chạy vào ban đêm
- [ ] Chỉ chạy trên máy lập trình viên
- [ ] Thay ngay mô hình cũ
> So sánh được mà không ảnh hưởng người dùng.

## PSI của một cột nhảy vọt sau một đêm. Kiểm tra gì đầu tiên?
- [x] Lỗi kỹ thuật như đổi đơn vị hoặc cột
- [ ] Huấn luyện lại ngay
- [ ] Mua thêm GPU
- [ ] Đổi thuật toán
> Đây là nguyên nhân hay gặp nhất và dễ sửa nhất.

## Hệ thống chặn mọi đơn nghi gian lận. Vì sao khó đánh giá lại mô hình?
- [x] Không biết đơn bị chặn có gian lận thật không
- [ ] Đơn quá nhiều
- [ ] Thiếu bộ nhớ
- [ ] AUC không tính được với số thực
> Cho một tỉ lệ nhỏ đi qua để có nhãn công bằng.

## Bỏ cột giới tính khỏi dữ liệu thì mô hình đã công bằng chưa?
- [x] Chưa, cột khác có thể thay thế; phải đo theo nhóm
- [ ] Rồi, chắc chắn công bằng
- [ ] Chỉ cần bỏ thêm cột tuổi
- [ ] Công bằng không đo được
> Nghề nghiệp hay khu vực có thể mang cùng thông tin.
