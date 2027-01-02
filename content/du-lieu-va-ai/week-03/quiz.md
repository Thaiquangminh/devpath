---
title: Test tuần 3: Machine Learning căn bản
---

## Mô hình đạt 99% ngay lần đầu. Nghi ngờ điều gì trước?
- [x] Rò rỉ dữ liệu
- [ ] Mô hình quá đơn giản
- [ ] Tốc độ học quá nhỏ
- [ ] Tập test quá lớn
> Kiểm tra cột nào chỉ có sau khi biết kết quả.

## Dữ liệu có yếu tố thời gian thì chia thế nào?
- [x] Huấn luyện bằng quá khứ, đo bằng tương lai
- [ ] Xáo trộn đều rồi chia 80/20
- [ ] Huấn luyện bằng tương lai, đo bằng quá khứ
- [ ] Kiểm định chéo ngẫu nhiên nhiều fold
> Phải giống lúc dùng thật.

## Tập test dùng để làm gì?
- [x] Đo một lần ở cuối
- [ ] Chọn siêu tham số tốt nhất
- [ ] Chọn ngưỡng phân loại
- [ ] Dừng sớm khi huấn luyện
> Dùng nhiều lần thì nó thành tập kiểm định.

## Tốc độ học quá lớn thì sao?
- [x] Hàm mất mát có thể tăng dần
- [ ] Huấn luyện chậm nhưng chắc hơn
- [ ] Mô hình bị khớp thiếu vì đi quá ít
- [ ] Gradient luôn bằng không
> Mỗi bước nhảy qua đáy sang chỗ cao hơn.

## Precision là gì?
- [x] Trong số bị báo 'có', bao nhiêu phần đúng
- [ ] Trong số 'có' thật, bắt được bao nhiêu
- [ ] Trong tất cả, đoán đúng bao nhiêu
- [ ] Trong số 'không', bao nhiêu bị báo nhầm
> Bắt được bao nhiêu là recall.

## Nhãn dương chỉ 1%. Chỉ số nào dễ gây ảo tưởng nhất?
- [x] Accuracy
- [ ] Recall
- [ ] Precision
- [ ] PR AUC
> Luôn đoán 'không' đã đạt 99%.

## Bỏ sót đắt gấp nhiều lần báo nhầm thì ngưỡng nên thế nào?
- [x] Thấp hơn 0,5
- [ ] Cao hơn 0,5
- [ ] Giữ đúng 0,5
- [ ] Bằng tỉ lệ lớp dương
> Chấp nhận báo nhầm nhiều hơn để ít bỏ sót.

## Dữ liệu bảng cỡ vừa, nên thử mô hình nào sau mốc so sánh tuyến tính?
- [x] Gradient boosting
- [ ] k-means
- [ ] Mạng nơ-ron nhiều tầng
- [ ] k láng giềng gần nhất
> Mạnh, rẻ và ít phải chuẩn bị dữ liệu.

## Cây quyết định không giới hạn: train 1,0 và kiểm định 0,65. Đó là gì?
- [x] Khớp quá
- [ ] Khớp thiếu
- [ ] Rò rỉ dữ liệu
- [ ] Mốc so sánh quá cao
> Mô hình học thuộc cả nhiễu.

## Vì sao phải chuẩn hóa trước k-means?
- [x] Cột có giá trị lớn sẽ lấn át khoảng cách
- [ ] Vì k-means chỉ nhận giá trị từ 0 tới 1
- [ ] Để tự tìm ra số cụm phù hợp
- [ ] Để tâm cụm không di chuyển
> k-means dựa vào khoảng cách.

## Dự đoán trễ giao hàng có cột "giờ giao thực tế". Đưa vào đặc trưng?
- [x] Không, lúc dự đoán chưa biết giờ đó
- [ ] Có, nó tương quan mạnh với trễ
- [ ] Có, nếu chuẩn hóa cùng các cột khác
- [ ] Có, nhưng chỉ trong tập huấn luyện

> Rò rỉ điển hình.

## Mỗi bệnh nhân có nhiều ảnh, chia ngẫu nhiên theo ảnh. Hệ quả?
- [x] Điểm cao giả vì nhận ra bệnh nhân cũ
- [ ] Điểm thấp giả vì ảnh bị tách rời
- [ ] Không sao vì mỗi ảnh là một mẫu độc lập
- [ ] Train và test lệch tỉ lệ nhãn nặng

> Mọi ảnh của một người phải ở cùng một tập.

## Mô hình có R² = 0 trên tập test. Nghĩa là?
- [x] Không hơn gì việc đoán giá trị trung bình
- [ ] Đoán đúng hoàn toàn mọi ca trong tập test
- [ ] Tệ hơn đoán trung bình
- [ ] Sai số tuyệt đối bằng không

> R² đo phần biến động giải thích được.

## Muốn mô hình tự bỏ bớt đặc trưng ít giá trị. Điều chuẩn nào?
- [x] L1
- [ ] L2
- [ ] Dừng sớm
- [ ] Chuẩn hóa đặc trưng

> L1 đưa một số hệ số về đúng 0.

## Lớp dương chiếm 2%. Mốc so sánh của PR AUC là bao nhiêu?
- [x] Khoảng 0,02
- [ ] 0,5
- [ ] 0,98
- [ ] 0

> Đoán bừa đạt precision bằng tỉ lệ nhãn dương.

## Gọi nhầm tốn 30 nghìn, bỏ sót tốn 270 nghìn, xác suất đã hiệu chỉnh. Ngưỡng?
- [x] 0,1
- [ ] 0,9
- [ ] 0,5
- [ ] 0,03

> 30 / (30 + 270). 30/(30+270).

## Mô hình nói 80% cho 100 ca, thực tế 40 ca xảy ra. Vấn đề gì?
- [x] Hiệu chỉnh kém, quá tự tin
- [ ] Recall thấp, bỏ sót quá nhiều
- [ ] Hiệu chỉnh kém, quá rụt rè
- [ ] Ngưỡng phân loại đặt quá cao

> Xác suất nói ra không khớp tần suất thật.

## Cần trả lời khách vì sao hồ sơ bị từ chối. Công cụ?
- [x] SHAP cho dự đoán đó
- [ ] Độ quan trọng hoán vị toàn cục
- [ ] Ma trận nhầm lẫn
- [ ] Đường cong PR của mô hình

> SHAP chia đóng góp của đặc trưng cho một dự đoán.

## Dữ liệu 300 dòng, một lần chia validation cho điểm nhảy lung tung. Dùng gì?
- [x] Kiểm định chéo
- [ ] Tăng tỉ lệ tập test lên một nửa
- [ ] Chọn hạt giống cho điểm cao nhất
- [ ] Đo thẳng trên tập huấn luyện

> Lấy trung bình nhiều phần cho ổn định. Nhân đôi còn gây rò rỉ.

## Mô hình mới hơn mốc "đoán theo quy tắc" 0,3 điểm phần trăm, vận hành tốn kém. Nên?
- [x] Giữ quy tắc đang dùng
- [ ] Thay ngay vì điểm đã cao hơn
- [ ] Thay rồi bỏ quy tắc để đỡ tốn
- [ ] Tăng độ phức tạp cho tới khi hơn hẳn

> Phải thắng đủ nhiều để bù công vận hành.

## Hạ ngưỡng từ 0,5 xuống 0,1 cho mô hình sàng lọc bệnh. Điều gì thường xảy ra?
- [x] Bắt được nhiều ca hơn, báo nhầm cũng tăng
- [ ] Bắt được ít ca hơn, báo nhầm cũng giảm
- [ ] Cả hai loại sai cùng giảm đi
- [ ] ROC AUC giảm rõ rệt

> Recall tăng, precision thường giảm. AUC không phụ thuộc ngưỡng.

## Hai đặc trưng gần giống hệt, độ quan trọng hoán vị của cả hai đều thấp. Kết luận "bỏ cả hai"?
- [x] Không, xáo một cột thì cột kia vẫn bù
- [ ] Có, cả hai đều không đóng góp
- [ ] Có, vì mô hình cây tự bù được
- [ ] Không, vì hoán vị chỉ đúng cho mô hình tuyến tính

> Thử bỏ một cột, hoặc xáo cả hai cùng lúc.

## Mô hình đoán nhãn giao dịch đạt AUC 0,999; một cột là "trạng thái khiếu nại". Làm gì trước?
- [ ] Thêm nhiều cây hơn để đạt đúng AUC bằng 1
- [ ] Phát hành ngay vì điểm trên tập test rất cao
- [ ] Bỏ tập kiểm định để có thêm dữ liệu huấn luyện
- [x] Hỏi cột đó được ghi vào thời điểm nào
> Điểm quá đẹp thường là rò rỉ. Khiếu nại thường xảy ra sau giao dịch.

## Chia ngẫu nhiên từng dòng khi một khách có 30 dòng. Điểm đo được thế nào?
- [x] Lạc quan, vì mô hình đã thấy khách đó rồi
- [ ] Bi quan, vì mỗi khách bị chia nhỏ ra nhiều nơi
- [ ] Không đo được, vì nhãn của khách bị trùng
- [ ] Đúng, vì mỗi dòng là một giao dịch độc lập
> Khi dùng thật có khách mới. Chia theo nhóm khách.

## Đường cong học: train 0,99, validation 0,80 và còn đang tăng theo số dòng. Kết luận?
- [ ] Thêm dữ liệu vô ích vì train đã rất cao
- [x] Thêm dữ liệu nhiều khả năng sẽ giúp
- [ ] Tập validation bị rò rỉ từ tập huấn luyện
- [ ] Mô hình đang khớp thiếu, cần phức tạp hơn
> Khoảng cách lớn và đang thu hẹp: khớp quá, dữ liệu thêm sẽ giúp.

## Đặc trưng lớn gấp nghìn lần cột khác làm gradient descent phân kỳ. Cách sửa gốc?
- [ ] Tăng tốc độ học để theo kịp cột lớn
- [ ] Bỏ cột lớn ra khỏi mô hình hồi quy
- [ ] Tăng số vòng lặp lên một triệu lần
- [x] Chuẩn hóa các đặc trưng trước khi học
> Giảm tốc độ học cho khỏi nổ thì các hệ số còn lại lại học quá chậm.

## Xác suất hiệu chỉnh tốt, gọi tốn 50 nghìn, cứu được 2 triệu. Gọi khi nào?
- [ ] Khi xác suất trên khoảng 97%
- [ ] Khi xác suất trên khoảng 50%
- [x] Khi xác suất trên khoảng 2,5%
- [ ] Khi xác suất trên khoảng 25%
> Ngưỡng ≈ 50/2.000 = 0,025.

## Hai mô hình cùng ROC AUC. Đội chỉ xử lý được 50 ca mỗi ngày. So bằng gì?
- [ ] Log loss trung bình trên toàn bộ tập test
- [ ] F1 ở ngưỡng làm F1 của mỗi bên cao nhất
- [x] Precision trong 50 ca điểm cao nhất
- [ ] Accuracy ở ngưỡng mặc định 0,5 của hai bên
> Đo đúng cách sẽ dùng: chỉ phần đầu bảng xếp hạng được xử lý.

## Muốn xác suất đúng nghĩa từ một mô hình cây xếp hạng tốt. Làm gì?
- [ ] Chia mọi điểm cho điểm lớn nhất của mô hình đó
- [x] Hiệu chỉnh trên dữ liệu không dùng để huấn luyện
- [ ] Đổi ngưỡng phân loại từ 0,5 sang tỉ lệ nền
- [ ] Huấn luyện thêm cây cho tới khi train đạt 1,0
> Hiệu chỉnh học cách đổi điểm thành xác suất. Đổi ngưỡng không sửa xác suất.

## Dự đoán doanh thu bằng cây, công ty tăng trưởng đều. Đầu ra năm sau sẽ?
- [ ] Giảm dần về 0 vì thiếu dữ liệu mới
- [x] Mắc kẹt trong khoảng giá trị đã thấy
- [ ] Dao động ngẫu nhiên quanh giá trị lớn nhất
- [ ] Tiếp tục tăng theo đúng xu hướng cũ
> Lá cây trả trung bình của dữ liệu đã thấy. Dự đoán tỉ lệ tăng hoặc dùng mô hình có xu hướng.
