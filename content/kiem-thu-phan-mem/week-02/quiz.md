---
title: Test tuần 2
---

## Yêu cầu "đặt tối đa 10 vé". Bộ biên hợp lý cho số lượng?
- [ ] 1, 5 và 10
- [ ] 5, 10 và 100
- [x] 0, 1, 10 và 11
- [ ] 10, 20 và 30
> Cả hai mép, ngay trong và ngay ngoài.

## Ma trận trạng thái hữu ích nhất vì?
- [x] Buộc nghĩ tới các thao tác bị cấm
- [ ] Sinh tự động mã cho máy trạng thái
- [ ] Đo được độ phủ đường đi của hàm
- [ ] Giảm số test cần viết còn một nửa
> Ô trống là câu hỏi chưa trả lời.

## Tính chất nào đúng cho mọi hàm tính giá của bài?
- [ ] Mua thêm thì tổng không bao giờ giảm
- [ ] Có mã giảm thì tổng luôn nhỏ hơn
- [x] Khách trả ít nhất 70% tiền hàng
- [ ] Hạng cao luôn trả ít hơn hẳn hạng thấp
> Trần 30% giữ tính chất đầu; ba cái kia bị phá bởi ngưỡng hoặc trần.

## Phản ví dụ chỉ xuất hiện trong cửa sổ hẹp. Cải thiện khả năng tìm?
- [ ] Tắt co nhỏ để chạy nhanh hơn
- [x] Cho bộ sinh tập trung quanh ngưỡng
- [ ] Giảm miền đầu vào xuống dưới 100
- [ ] Đổi `Property` thành một `Fact`
> Phân bố quyết định thứ được thử.

## Phủ nhánh 100% đảm bảo điều gì?
- [ ] Mỗi kết quả đã được khẳng định đúng
- [ ] Mỗi tổ hợp nhánh đã được chạy qua
- [x] Mỗi nhánh đã chạy ít nhất một lần
- [ ] Mỗi giá trị biên đã được thử tới
> Không nói gì về khẳng định hay tổ hợp.

## Đột biến `&&` thành `||` trong kiểm quyền sống sót. Thiếu ca nào?
- [ ] Cả hai điều kiện đều đúng cùng lúc
- [ ] Người dùng chưa đăng nhập vào hệ
- [x] Chỉ một trong hai điều kiện đúng
- [ ] Cả hai điều kiện đều sai cùng lúc
> Chỉ khi hai vế khác nhau `&&` và `||` mới cho kết quả khác.

## Snapshot khác khẳng định tường minh ở điểm nào?
- [ ] Không bao giờ đỏ khi đầu ra thay đổi
- [x] So với bản cũ chứ không nêu vì sao đúng
- [ ] Không cần người xem lại khi tạo lần đầu
- [ ] Chỉ dùng được cho dữ liệu kiểu số nguyên
> Nó khóa hiện trạng.

## Test nào giữ được luật "domain không gọi HTTP"?
- [ ] Snapshot đầu ra của hàm tính giá
- [ ] Integration test cho endpoint thanh toán
- [x] Test kiến trúc trên phụ thuộc assembly
- [ ] Property test cho các hàm tính toán
> Luật cấu trúc cần test cấu trúc.

## Đột biến tương đương là?
- [ ] Đột biến gây lỗi biên dịch mã
- [x] Thay đổi mã mà hành vi không đổi
- [ ] Đột biến bị hai test cùng giết
- [ ] Đột biến ở dòng chưa được phủ
> Không test nào giết được.

## Kỹ thuật nào hợp cho bốn điều kiện kết hợp quyết định phí?
- [x] Bảng quyết định
- [ ] Giá trị biên
- [ ] Snapshot
- [ ] Đoán lỗi
> Liệt kê tổ hợp và kết quả.

## Đầu vào lạ `(Tier)99` nên được kiểm ở đâu?
- [ ] Chỉ trong test hiệu năng của hàm
- [x] Lớp không hợp lệ, quyết hành vi rõ ràng
- [ ] Để bộ sinh ngẫu nhiên tự phát hiện
- [ ] Bỏ qua vì enum không thể nhận số lạ
> C# cho ép kiểu bất kỳ số nào sang enum.

## Bộ test xác định quan trọng khi đo mutation vì?
- [x] Điểm số so sánh được giữa các lần
- [ ] Đột biến chỉ sinh ra từ ca cố định
- [ ] Độ phủ chỉ đo được với test cố định
- [ ] Stryker không chạy được test ngẫu nhiên
> Nhiễu làm mất khả năng so trước và sau.

## Chép phản ví dụ thành test cố định để?
- [x] Bảo đảm lỗi đó luôn được kiểm lại
- [ ] Cho phép xóa hẳn mọi tính chất đi
- [ ] Tăng số đầu vào mà bộ sinh tạo ra
- [ ] Làm công cụ co nhỏ nhanh hơn trước
> Ngẫu nhiên không hứa gặp lại.

## Khi nào pairwise KHÔNG đủ?
- [ ] Nhiều ngôn ngữ và kích thước màn
- [ ] Nhiều trình duyệt và hệ điều hành
- [ ] Nhiều cờ hiển thị độc lập nhau
- [x] Ba yếu tố cùng quyết định số tiền
> Tương tác bậc ba có thể bị bỏ sót.

## Dùng độ phủ thế nào cho đúng?
- [ ] Quyết định xóa test có độ phủ trùng
- [ ] Xếp hạng lập trình viên theo con số
- [x] Tìm phần mã chưa được test chạm tới
- [ ] Chứng minh bản phát hành không có lỗi
> Công cụ tìm chỗ trống.

## Hàm tuần tự hóa nên có tính chất nào?
- [ ] Không đầu vào nào trùng chuỗi ghi ra
- [ ] Chuỗi ghi ra ngắn hơn đầu vào ban đầu
- [x] Đọc lại bản đã ghi ra đúng giá trị cũ
- [ ] Thời gian ghi nhỏ hơn thời gian đọc
> Khứ hồi.
