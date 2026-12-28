---
title: Bài test lớn: từ câu hỏi kinh doanh tới tính năng AI
---

<!-- exercise -->
Thời gian 2 giờ, được tra tài liệu. Bối cảnh: CatHub có 200.000 khách, đội muốn giảm số khách bỏ đi và giảm tải cho bộ phận hỗ trợ.

1. **Chỉ số.** Định nghĩa "khách bỏ đi" cho cửa hàng không có hợp đồng tháng. Viết SQL tính tỉ lệ bỏ đi theo tháng, và nêu một cách định nghĩa này có thể gây hiểu nhầm.
2. **Mô hình.** Lập kế hoạch dự đoán khách sắp bỏ đi: thời điểm dự đoán, nhãn, 6 đặc trưng, cách chia dữ liệu, mốc so sánh, chỉ số. Chỉ ra 2 chỗ dễ rò rỉ.
3. **Thử nghiệm.** Đội tặng mã giảm giá cho khách bị dự đoán bỏ đi. Thiết kế A/B test để biết việc tặng mã **có gây ra** khác biệt. Vì sao so khách được tặng với khách không được tặng là sai?
4. **RAG.** Thiết kế trợ lý trả lời từ 300 bài hướng dẫn và chính sách: chia đoạn, tìm kiếm, prompt, quyền, cập nhật tài liệu, cách đo.
5. **Agent.** Trợ lý được phép đổi địa chỉ giao hàng. Liệt kê công cụ, tham số, kiểm tra ở code, việc cần người duyệt và giới hạn.

**Phần mở rộng**

6. **Vận hành.** Mô hình đã chạy 3 tháng. Nêu ba thứ cần theo dõi, ngưỡng cảnh báo và khi nào huấn luyện lại.
7. **Dữ liệu cá nhân.** Liệt kê dữ liệu nào không nên đưa vào prompt gửi tới dịch vụ AI bên ngoài và cách che.

<!-- answer -->
Tự chấm 20 điểm, mỗi câu 4 điểm, đạt từ 14.

1. Ví dụ: đã mua ít nhất 1 lần và không mua trong 90 ngày. Chọn 90 theo dữ liệu: phần lớn khách quay lại đều quay lại trước mốc đó. SQL có ngày chốt cho từng tháng, mẫu số là khách hoạt động đầu kỳ. Hiểu nhầm: hàng mua theo mùa; 90 ngày cuối chưa đủ thời gian để kết luận.
2. Chốt ngày T: đặc trưng chỉ dùng dữ liệu trước T, nhãn là 90 ngày sau T. Đặc trưng: số ngày từ đơn cuối, số đơn 90 ngày, xu hướng, tỉ lệ hủy, số khiếu nại, kênh. Chia theo thời gian. Mốc: "chưa mua quá 45 ngày". Chỉ số: precision trong nhóm đầu bằng đúng số khách đội xử lý nổi. Rò rỉ: cột tổng tính tới hôm nay; trạng thái tài khoản đổi sau khi khách bỏ.
3. Trong **nhóm bị dự đoán bỏ đi**, chia ngẫu nhiên: nửa tặng, nửa không. So tỉ lệ bỏ đi sau 90 ngày, tính cả tiền mã. So với khách không được tặng là sai vì hai nhóm vốn khác nhau: ta tặng đúng người rủi ro cao. Cỡ mẫu và ngày dừng định trước.
4. Chia theo tiêu đề và gắn đường dẫn mục; tìm kết hợp từ khóa và vector, trộn RRF; bắt trích nguồn và cho phép "không tìm thấy"; lọc quyền trong truy vấn; thay đoạn theo mã tài liệu khi cập nhật. Đo recall@5 trên 50 câu hỏi thật và chấm câu trả lời riêng.
5. `xem_don(ma)`, `doi_dia_chi(ma, dia_chi)`. Code kiểm tra: đơn thuộc người đang đăng nhập, chưa giao, địa chỉ hợp lệ, số lần đổi. Người dùng xác nhận lại địa chỉ trước khi ghi; đơn giá trị cao cần nhân viên. Giới hạn số bước, ghi nhật ký, báo qua email cũ để chống chiếm tài khoản.

**Phần mở rộng**

6. Phân bố đặc trưng đầu vào so với lúc huấn luyện, tỉ lệ dự đoán dương, chỉ số thật khi nhãn về (precision, recall). Ngưỡng ghi trước; huấn luyện lại khi chỉ số dưới mốc so sánh hoặc dữ liệu đổi nguồn.
7. Họ tên, số điện thoại, email, địa chỉ, thông tin thanh toán, mã đăng nhập. Thay bằng mã tạm trước khi gửi và ghép lại ở server; chỉ gửi trường cần cho câu trả lời.
