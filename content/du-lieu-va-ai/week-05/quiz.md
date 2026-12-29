---
title: Test tuần 5: Đưa AI vào sản phẩm
---

## Bắt đầu bộ đánh giá bằng gì tốt nhất?
- [x] 30–50 ca lấy từ câu hỏi và lỗi thật
- [ ] Một benchmark công khai lớn
- [ ] 1.000 ca do mô hình tự sinh
- [ ] Năm câu demo đẹp nhất
> Ca thật phản ánh đúng việc người dùng cần.

## Mô hình chấm đồng thuận với người 90% nhưng kappa bằng 0. Kết luận?
- [x] Nó không tốt hơn trùng hợp ngẫu nhiên
- [ ] Nó đáng tin vì đúng tới 90%
- [ ] Nó luôn chấm ngược với người
- [ ] Cần thêm ca cho kappa tự tăng
> Khi 90% ca đều đạt, luôn cho đạt cũng trùng 90%.

## Prompt mới hơn 2 điểm trên 50 ca. Nên hiểu thế nào?
- [x] Có thể chỉ là nhiễu, cần so theo cặp và khoảng tin cậy
- [ ] Chắc chắn tốt hơn đúng 2 điểm trên mọi loại câu hỏi người dùng gửi
- [ ] Tệ hơn vì mức tăng quá nhỏ
- [ ] Đủ để thay bản cũ ngay
> 2 điểm trên 50 ca chỉ là một ca.

## Vì sao không mở file pickle từ nguồn lạ?
- [x] Mở file có thể chạy code của người tạo
- [ ] Định dạng pickle không đọc được giữa các máy
- [ ] File pickle quá lớn để tải
- [ ] Nó có thể làm lộ prompt hệ thống
> Dùng định dạng như ONNX khi trao đổi.

## Lệch giữa huấn luyện và phục vụ là gì?
- [x] Đặc trưng được tính khác nhau ở hai nơi
- [ ] Mô hình train nhanh hơn lúc phục vụ
- [ ] Điểm test cao hơn điểm train
- [ ] Phân bố người dùng đổi theo thời gian
> Mô hình sai mà không báo lỗi.

## Chấm điểm khách để gửi email mỗi sáng, nên phục vụ kiểu nào?
- [x] Tính sẵn theo lô ban đêm
- [ ] Dịch vụ thời gian thực
- [ ] Gọi LLM cho từng khách lúc gửi
- [ ] Nhúng ONNX vào trang web
> Không cần tức thì thì chọn cách ít thứ hỏng nhất.

## Chạy bóng (shadow) nghĩa là gì?
- [x] Mô hình mới nhận request thật nhưng kết quả chỉ được ghi lại
- [ ] Một phần nhỏ người dùng nhận kết quả của mô hình mới, còn lại dùng bản cũ
- [ ] Mô hình mới chạy trên dữ liệu giả
- [ ] Hai bản cũ mới thay phiên trả lời
> So sánh được mà không ảnh hưởng người dùng.

## PSI của một cột nhảy vọt sau một đêm. Kiểm tra gì đầu tiên?
- [x] Lỗi kỹ thuật như đổi đơn vị hoặc cột
- [ ] Người dùng có đổi thói quen không
- [ ] Mô hình có cần huấn luyện lại không
- [ ] Ngưỡng PSI có đặt quá thấp không
> Đây là nguyên nhân hay gặp nhất và dễ sửa nhất.

## Hệ thống chặn mọi đơn nghi gian lận. Vì sao khó đánh giá lại mô hình?
- [x] Không biết đơn bị chặn có gian lận thật không
- [ ] Đơn bị chặn làm tập dữ liệu quá lớn
- [ ] Gian lận thay đổi quá nhanh để đo
- [ ] Mô hình không xuất được xác suất
> Cho một tỉ lệ nhỏ đi qua để có nhãn công bằng.

## Bỏ cột giới tính khỏi dữ liệu thì mô hình đã công bằng chưa?
- [x] Chưa, cột khác có thể thay thế; phải đo theo nhóm
- [ ] Rồi, mô hình không còn biết giới tính
- [ ] Rồi, nếu độ chính xác tổng không giảm
- [ ] Chưa, phải bỏ thêm mọi cột nhân khẩu học
> Nghề nghiệp hay khu vực có thể mang cùng thông tin.

## Lỗi vừa xảy ra ở production với trợ lý. Ngoài việc sửa, nên làm gì?
- [x] Thêm nó thành một ca đánh giá
- [ ] Huấn luyện lại mô hình ngay
- [ ] Tăng nhiệt độ để đổi câu trả lời
- [ ] Xóa log của ca đó

> Để lỗi không quay lại âm thầm.

## Cần chấm xem câu trả lời có trích đúng mã tài liệu. Chấm bằng?
- [x] Code so mã trích với mã mong đợi
- [ ] Mô hình chấm
- [ ] Người đọc
- [ ] Độ tương đồng embedding

> Có đáp án rõ thì dùng code.

## Chỉnh prompt 40 vòng trên 30 ca, đạt 30/30. Rủi ro?
- [x] Prompt chỉ hợp đúng 30 ca đó
- [ ] Mô hình bị khớp thiếu
- [ ] Chi phí eval tăng
- [ ] Nhiệt độ bị lệch

> Cần một phần ca giữ riêng.

## Ứng dụng .NET cần gọi mô hình nhỏ với độ trễ rất thấp. Cách?
- [x] Nhúng bằng ONNX Runtime
- [ ] Gọi API LLM bên ngoài
- [ ] Chạy script Python mỗi request
- [ ] Tính sẵn theo lô mỗi đêm

> Không qua mạng, không cần dịch vụ thêm.

## Mô hình hỏng khác phần mềm hỏng ở điểm nào đáng lo?
- [x] Vẫn trả lời nhưng trả lời sai
- [ ] Luôn sập ngay khi có lỗi
- [ ] Không thể quay lại bản trước
- [ ] Chỉ chậm dần theo thời gian

> Phải theo dõi chất lượng chứ không chỉ lỗi.

## Sau đợt quảng cáo, khách mới trẻ hơn hẳn. Đó là trôi kiểu gì?
- [x] Đầu vào đổi
- [ ] Khái niệm đổi
- [ ] Lỗi đường ống
- [ ] Rò rỉ dữ liệu

> Phân bố đặc trưng thay đổi.

## Mô hình chặn đơn nghi ngờ nên nhãn chỉ có ở đơn được qua. Hiện tượng?
- [x] Vòng phản hồi
- [ ] Lệch huấn luyện và phục vụ
- [ ] Nghịch lý Simpson
- [ ] Hồi quy về trung bình

> Quyết định của mô hình định hình dữ liệu huấn luyện sau đó.

## Người dùng bị từ chối tự động và không có cách hỏi lại. Thiếu gì?
- [x] Đường khiếu nại có người xem lại
- [ ] Mô hình chính xác hơn
- [ ] Thời gian trả lời nhanh hơn
- [ ] Thư xin lỗi gửi tự động

> Quyết định ảnh hưởng lớn cần giải thích và khiếu nại.

## Muốn gửi lịch sử chat của khách cho dịch vụ AI bên ngoài. Kiểm gì trước?
- [x] Quyền được gửi, thời gian lưu, việc huấn luyện
- [ ] Giá mỗi token và hạn mức của dịch vụ đó
- [ ] Độ dài trung bình mỗi cuộc chat
- [ ] Mô hình của họ lớn cỡ nào

> Bỏ tên chưa phải ẩn danh.

## Mỗi 1.000 câu tốn gấp ba sau khi đổi prompt, chất lượng hơn 1 điểm. Quyết định dựa vào?
- [x] Cả chất lượng, chi phí và độ trễ
- [ ] Chỉ điểm chất lượng
- [ ] Chỉ chi phí phải trả mỗi tháng
- [ ] Độ dài của prompt mới

> 1 điểm trên bộ nhỏ còn có thể là nhiễu.

## Hai người chấm cùng 100 ca bất đồng nhiều. Trước khi dùng mô hình chấm nên?
- [x] Làm rõ tiêu chí chấm
- [ ] Lấy điểm trung bình hai người
- [ ] Chọn người khắt khe hơn làm chuẩn
- [ ] Để mô hình chấm phân xử

> Người còn không đồng ý thì mô hình chấm không có chuẩn để so.

## Muốn biết thay đổi mô hình gợi ý có làm tăng doanh thu. Cách đáng tin?
- [x] A/B test
- [ ] So doanh thu tuần trước và tuần sau
- [ ] Đo độ chính xác trên tập test
- [ ] Hỏi đội kinh doanh

> Chỉ thử nghiệm ngẫu nhiên tách được nhân quả.

## Bộ kiểm 20 câu, bản mới đúng thêm 1 câu. Kết luận?
- [ ] Bản mới tốt hơn năm điểm phần trăm chắc chắn
- [x] Chưa đủ để nói bản mới tốt hơn
- [ ] Hai bản giống hệt nhau ở mọi câu hỏi
- [ ] Bản mới kém hơn vì chỉ tăng được một câu
> Một câu trên 20 nằm trong dao động.

## Tăng dần điểm trên bộ kiểm cố định qua 50 lần chỉnh lời nhắc. Kiểm điều đó thế nào?
- [x] Chấm trên một tập giữ riêng chưa từng chỉnh
- [ ] Xóa các câu vẫn còn sai ra khỏi bộ kiểm cũ
- [ ] Đổi giám khảo sang mô hình chấm dễ hơn
- [ ] Chạy lại bộ cũ thêm 50 lần rồi lấy trung bình
> Chỉnh mãi theo một bộ là khớp vào bộ đó.

## Dịch vụ dự đoán lỗi thì trả 0 điểm rủi ro. Vấn đề?
- [ ] Điểm 0 làm cơ sở dữ liệu từ chối ghi
- [ ] Mô hình học sai ngay trong lúc đang lỗi
- [x] Mọi ca đều lọt mà không ai hay
- [ ] Người dùng phải đợi lâu hơn bình thường
> Lỗi phải lộ ra và có đường dự phòng theo rủi ro nghiệp vụ.

## Đổi phiên bản LLM do nhà cung cấp nâng cấp. Trước khi chuyển cần gì?
- [x] Chạy bộ đánh giá trên phiên bản mới
- [ ] Tăng nhiệt độ để giữ phong cách cũ
- [ ] Huấn luyện lại embedding cho toàn kho
- [ ] Tin rằng bản mới luôn tốt hơn bản cũ
> Bản mới tốt hơn trung bình vẫn có thể kém ở việc của bạn.

## Canary 5% thấy độ trễ gấp đôi. Làm gì?
- [x] Quay về bản cũ rồi mới điều tra
- [ ] Chờ một tuần xem độ trễ tự giảm
- [ ] Bỏ chỉ số độ trễ khỏi trang theo dõi
- [ ] Mở lên 100% để có thêm số liệu đo
> Đường lui phải nhanh; điều tra khi người dùng không chịu ảnh hưởng.

## Tỉ lệ người dùng bấm "không hữu ích" tăng, điểm đánh giá nội bộ không đổi. Nghĩa là?
- [ ] Người dùng chấm sai nên bỏ qua được
- [ ] Điểm nội bộ đúng nên hệ vẫn như cũ
- [ ] Mô hình đã tự thay đổi trọng số của nó
- [x] Bộ kiểm không còn giống câu hỏi thật
> Lấy các câu bị chê đưa vào bộ kiểm.

## Mô hình từ chối vay dùng mã bưu chính. Điều cần kiểm?
- [ ] Cột đó có nhiều giá trị hơn cột tuổi không
- [ ] Mã đó có đúng đủ năm chữ số hay không
- [ ] Cột đó có làm tăng thời gian chấm điểm
- [x] Nó có thay cho thuộc tính bị cấm không
> Bỏ cột nhạy cảm không đủ nếu còn biến thay thế.

## Bài trình bày dự án: phần nào thuyết phục nhà tuyển dụng nhất?
- [ ] Danh sách dài các thư viện đã cài đặt
- [x] Cách đo, lỗi đã gặp và đánh đổi đã chọn
- [ ] Ảnh giao diện với nhiều màu sắc đẹp
- [ ] Số dòng mã và số commit của kho mã
> Thể hiện khả năng phán đoán chứ không chỉ lắp ghép.
