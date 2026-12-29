---
title: Test tuần 1: Thống kê cho người làm phần mềm
---

## Khách hỏi cách đổi mật khẩu, câu trả lời nằm trong 300 bài hướng dẫn. Bài toán này hợp với gì?
- [x] LLM kèm tra cứu tài liệu
- [ ] Cây quyết định huấn luyện trên lịch sử chat
- [ ] Một bảng luật `if` theo từ khóa cho cả 300 bài
- [ ] Gom nhóm câu hỏi của khách
> Đầu vào và đầu ra đều là ngôn ngữ tự nhiên.

## p95 độ trễ là 800 ms nghĩa là gì?
- [x] 95% request mất không quá 800 ms
- [ ] Trung bình mỗi request mất 800 ms
- [ ] 5% request mất đúng 800 ms
- [ ] Không request nào quá 800 ms
> Còn 5% chậm hơn mức đó.

## Có p95 của hai server. Tính p95 chung thế nào?
- [x] Gộp dữ liệu gốc hoặc histogram rồi tính lại
- [ ] Lấy trung bình cộng hai p95
- [ ] Lấy p95 lớn hơn trong hai
- [ ] Lấy trung bình có trọng số hai p95 theo số request
> Phân vị không cộng hay chia trung bình được.

## Bản mới tốt hơn trên cả điện thoại lẫn máy tính nhưng tổng lại kém hơn. Đó là gì?
- [x] Nghịch lý Simpson
- [ ] Thiên lệch sống sót
- [ ] Hồi quy về trung bình
- [ ] Sai số ngẫu nhiên
> Do tỉ lệ các nhóm khác nhau giữa hai bản.

## Sự kiện rất hiếm, hệ thống báo nhầm 1%. Điều gì thường đúng?
- [x] Đa số cảnh báo là báo nhầm
- [ ] 99% cảnh báo là đúng
- [ ] Gần như không sự kiện nào bị bỏ sót
- [ ] Số cảnh báo bằng số sự kiện thật
> Đây là lỗi bỏ quên tỉ lệ nền.

## Muốn khoảng tin cậy hẹp đi một nửa thì cần mẫu lớn gấp mấy?
- [x] 4 lần
- [ ] 2 lần
- [ ] 8 lần
- [ ] 16 lần
> Sai số giảm theo căn bậc hai của cỡ mẫu.

## Khảo sát 100.000 người trong app để biết vì sao người khác bỏ app. Vấn đề là gì?
- [x] Mẫu thiên lệch, tăng cỡ mẫu không sửa được
- [ ] Mẫu quá lớn nên khác biệt nào cũng có ý nghĩa
- [ ] Cần thêm nhóm đối chứng chia ngẫu nhiên trong app
- [ ] Phải lấy trung vị thay trung bình
> Người đã bỏ app không có mặt để trả lời.

## Bootstrap làm gì?
- [x] Rút lại có hoàn từ mẫu nhiều lần để ước lượng dao động
- [ ] Chia dữ liệu thành tập học và tập thử
- [ ] Sinh nhiều dữ liệu giả từ một phân bố chuẩn khớp với mẫu
- [ ] Bỏ lần lượt từng ngoại lai rồi tính
> Nó đo độ dao động, không tạo ra thông tin mới.

## p-value = 0,03 nghĩa là gì?
- [x] Nếu hai bản thật ra như nhau thì hiếm khi thấy khác biệt lớn cỡ này
- [ ] Có 3% khả năng hai bản như nhau
- [ ] Có 97% khả năng bản mới tốt hơn bản cũ, nếu chạy lại thử nghiệm y hệt
- [ ] Bản mới tốt hơn bản cũ 3%
> p-value tính với giả định không có khác biệt.

## Xem kết quả A/B mỗi ngày và dừng ngay khi p < 0,05 thì sao?
- [x] Tỉ lệ kết luận sai tăng cao hơn 5% nhiều
- [ ] Không sao vì p vẫn dưới 0,05
- [ ] Chỉ tốn thêm thời gian phân tích
- [ ] Lực kiểm định tăng lên gấp đôi
> Mỗi lần nhìn là thêm một cơ hội gặp may.

## Câu hỏi "doanh thu tuần này so tuần trước" nên giải bằng gì?
- [x] Một truy vấn SQL
- [ ] Một mô hình dự báo chuỗi thời gian
- [ ] Hỏi LLM về xu hướng
- [ ] Một thử nghiệm A/B hai tuần

> Đây là câu hỏi mô tả trên dữ liệu có cấu trúc.

## Đoán sai sẽ khóa tài khoản khách. Điều gì phải cân nhắc đầu tiên?
- [x] Hậu quả đoán sai và đường khiếu nại
- [ ] Chọn mô hình có độ chính xác cao nhất
- [ ] Giảm chi phí mỗi lần suy luận
- [ ] Thu thập thêm thật nhiều đặc trưng

> Một trong năm câu hỏi trước khi bắt đầu.

## Doanh thu = số đơn × giá trị đơn. Cần số nào của giá trị đơn để công thức đúng?
- [x] Trung bình
- [ ] Trung vị
- [ ] p95
- [ ] Giá trị hay gặp nhất

> Chỉ trung bình nhân số lượng mới ra tổng.

## Dữ liệu giá nhà lệch phải mạnh. Vì sao quy tắc "trung bình ± 2 độ lệch chuẩn" không hợp?
- [x] Nó giả định phân bố hình chuông
- [ ] Vì độ lệch chuẩn không tính được với số tiền
- [ ] Vì mẫu giá nhà thường quá lớn
- [ ] Vì trung bình luôn bằng trung vị

> Với đuôi dài, hãy xem phân vị và IQR.

## Tỉ lệ đỗ từng khoa của nữ đều cao hơn, gộp lại thấp hơn. Cần làm gì trước khi kết luận?
- [x] Xem tỉ lệ nộp vào từng khoa của mỗi giới
- [ ] Cộng thêm khoa vào tổng cho đủ mẫu
- [ ] Tin số gộp vì mẫu lớn hơn
- [ ] Chạy bootstrap trên tỉ lệ gộp

> Nghịch lý Simpson đến từ cơ cấu nhóm khác nhau.

## Chỉ khảo sát khách đã gắn bó hai năm và kết luận sản phẩm được yêu thích. Lỗi gì?
- [x] Thiên lệch sống sót
- [ ] Nghịch lý Simpson
- [ ] Hiệu ứng mới lạ
- [ ] Đa kiểm định

> Người không hài lòng đã đi nên không được hỏi.

## Test 1.000 lần không lỗi. Theo quy tắc số 3, tỉ lệ lỗi thật có thể tới đâu?
- [x] Khoảng 0,3%
- [ ] 0%
- [ ] Khoảng 0,1%
- [ ] Khoảng 3%

> 3/n = 3/1.000.

## Khoảng tin cậy của hiệu (B − A) là từ −0,2 tới +1,1 điểm. Kết luận?
- [x] Chưa đủ để nói B khác A
- [ ] B chắc chắn hơn A ít nhất 0,45 điểm
- [ ] A chắc chắn tốt hơn B
- [ ] Hai bản bằng nhau, đã chứng minh

> Khoảng chứa 0.

## Băm `tên thử nghiệm + mã người dùng` để chia nhóm đem lại gì?
- [x] Ổn định và độc lập giữa các thử nghiệm
- [ ] Hai nhóm có số người bằng nhau tuyệt đối
- [ ] Người dùng đổi nhóm mỗi lần vào
- [ ] Không cần kiểm tỉ lệ chia nữa

> Không cần lưu bảng mà một người vẫn luôn vào cùng nhóm.

## Một tính năng mới tăng lượt bấm mạnh trong 3 ngày đầu. Vì sao nên chờ?
- [x] Có thể chỉ là hiệu ứng mới lạ
- [ ] Vì dữ liệu ba ngày đầu thường bị mất
- [ ] Vì người dùng cũ chưa được cập nhật app
- [ ] Vì p-value chỉ tính được sau một tuần

> Tò mò qua đi thì mức tăng có thể biến mất.

## Đuối nước và lượng kem bán cùng tăng. Yếu tố thứ ba gây ra cả hai gọi là gì về mặt suy luận?
- [x] Biến gây nhiễu
- [ ] Biến mục tiêu
- [ ] Biến bị rò rỉ
- [ ] Sai số ngẫu nhiên

> Mùa hè tác động lên cả hai.

## Bộ lọc thư rác đúng 99% nhưng thư thường chiếm đa số. Nên báo thêm gì?
- [x] Trong thư bị chặn, bao nhiêu là rác thật
- [ ] Tổng số thư đã nhận trong ngày
- [ ] Thời gian lọc mỗi thư
- [ ] Độ chính xác trên tập huấn luyện

> P(rác | bị chặn) khác P(bị chặn | rác).
