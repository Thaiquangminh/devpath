---
title: Test tuần 22: Refactor, technical debt và quyết định kiến trúc
---

## Technical debt là gì?
- [x] Cái giá trả sau của lựa chọn nhanh trước mắt
- [ ] Phần code cũ được viết bởi người đã rời đội
- [ ] Mọi lỗi đang nằm trong danh sách bug
- [ ] Chi phí hạ tầng tăng theo số người dùng
> Ghi rõ tác động để ưu tiên.

## ADR ghi gì?
- [x] Bối cảnh, quyết định, hệ quả
- [ ] Tên người duyệt, ngày ký, mã vé
- [ ] Toàn bộ code mẫu và cách triển khai
- [ ] Yêu cầu, sơ đồ lớp, lịch làm
> Người sau hiểu vì sao.

## Trước khi refactor nên có?
- [x] Test mô tả hành vi hiện tại
- [ ] Tài liệu thiết kế của hệ mới
- [ ] Số đo hiệu năng của bản cũ
- [ ] Sự đồng ý của mọi người dùng
> Giữ hành vi không đổi.

## Strangler fig là?
- [x] Thay dần hệ cũ từng phần
- [ ] Viết lại toàn bộ rồi đổi một lần
- [ ] Chạy hai hệ song song mãi mãi
- [ ] Bọc hệ cũ bằng một database mới
> Giảm rủi ro.

## Coupling cao gây gì?
- [x] Đổi một chỗ vỡ nhiều chỗ
- [ ] Build chạy chậm hơn hẳn
- [ ] Tốn nhiều bộ nhớ lúc chạy
- [ ] Test tự nhiên chạy được ít hơn
> Mục tiêu là coupling thấp, cohesion cao.

## Thay đổi nào phá vỡ API?
- [x] Xóa hoặc đổi nghĩa một trường
- [ ] Thêm một endpoint hoàn toàn mới
- [ ] Thêm trường tùy chọn vào response
- [ ] Sửa lỗi chính tả trong tài liệu
> Client cũ có thể hỏng.

## Khi nào chấp nhận code khó đọc hơn để nhanh hơn?
- [x] Khi số đo chứng minh đó là nút thắt
- [ ] Khi người viết thấy bản đó hay hơn
- [ ] Ngay từ đầu cho mọi đoạn code
- [ ] Khi framework mới khuyến nghị thế
> Ghi chú lý do bên cạnh.

## Quyết định khó đảo ngược nên?
- [x] Cân nhắc kỹ và ghi ADR
- [ ] Quyết luôn cho nhanh rồi sửa sau
- [ ] Để người mới vào đội tự chọn
- [ ] Hoãn vô thời hạn tới khi hết tranh cãi
> Chi phí sửa sai cao.

## Debt nào nên ưu tiên trả trước?
- [x] Ở vùng hay đổi hoặc rủi ro cao
- [ ] Ở vùng cũ nhất, lâu không ai đụng
- [ ] Món dễ sửa nhất để có thành tích
- [ ] Món do người khác tạo ra trước đó
> Nơi đó trả lãi nhiều nhất.

## Debt "có chủ ý" là gì?
- [x] Chọn làm nhanh và biết sẽ phải sửa
- [ ] Lỗi phát hiện muộn do thiếu test
- [ ] Code xấu vì không biết cách viết hay
- [ ] Phần việc bị khách hàng hủy giữa chừng
> Đánh đổi có ý thức.

## ADR ghi lại điều gì quan trọng nhất?
- [x] Bối cảnh và lý do của quyết định
- [ ] Tên người đã quyết định
- [ ] Đoạn code triển khai chi tiết
- [ ] Lịch phát hành của tính năng
> Người sau hiểu vì sao.

## Quyết định trong ADR đã chấp nhận bị đổi thì làm gì?
- [x] Viết ADR mới thay thế cái cũ
- [ ] Sửa đè lên nội dung ADR cũ
- [ ] Xóa file ADR cũ khỏi repo
- [ ] Giữ nguyên, chỉ báo miệng cho đội
> Giữ được lịch sử suy nghĩ.

## Quyết định nào đáng viết ADR nhất?
- [x] Khó đảo ngược hoặc tranh luận nhiều
- [ ] Đặt tên cho một phương thức riêng
- [ ] Nâng phiên bản vá của thư viện
- [ ] Sửa màu một nút trên giao diện
> Chi phí đổi ý càng cao càng cần ghi.

## ADR nên lưu ở đâu?
- [x] Trong repo, cạnh mã nguồn
- [ ] Trong email gửi cho cả đội
- [ ] Trên ổ đĩa của trưởng nhóm
- [ ] Trong công cụ chat của công ty
> Đi cùng phiên bản mã.

## Strangler pattern là gì?
- [x] Thay dần hệ cũ bằng phần mới
- [ ] Đổi toàn bộ hệ trong một đêm
- [ ] Giữ hệ cũ và ngừng phát triển
- [ ] Sao chép hệ cũ rồi sửa dần bản sao
> Chuyển từng chức năng, rủi ro thấp.

## Đang refactor thì phát hiện bug, nên làm gì?
- [x] Ghi lại và sửa ở commit riêng
- [ ] Sửa luôn trong cùng commit refactor
- [ ] Bỏ refactor và chỉ lo sửa bug
- [ ] Xóa test đang đỏ để làm tiếp
> Refactor không đổi hành vi.

## Vì sao refactor nên đi từng bước nhỏ?
- [x] Lỗi dễ khoanh vùng và quay lại
- [ ] Vì mỗi bước nhỏ chạy nhanh hơn
- [ ] Để khỏi phải viết test trước
- [ ] Vì Git không lưu được commit lớn
> Mỗi bước build và test xanh.

## Dependency vòng giữa A và B phá bằng cách nào?
- [x] Đưa vào interface hoặc tách phần chung
- [ ] Gộp A và B thành một file lớn
- [ ] Dùng biến static để giữ tham chiếu
- [ ] Nạp một bên bằng reflection lúc chạy
> Hoặc dùng sự kiện.

## Module tốt có tính chất nào?
- [x] Gắn kết cao bên trong, coupling thấp bên ngoài
- [ ] Gắn kết thấp, biết nhiều về module khác
- [ ] Nhiều phương thức công khai nhất có thể
- [ ] Dùng chung bảng với các module khác
> High cohesion, low coupling.

## Shared mutable state gây vấn đề gì?
- [x] Khó suy luận và dễ lỗi đồng thời
- [ ] Tốn thêm bộ nhớ so với bản sao
- [ ] Biên dịch chậm hơn đáng kể
- [ ] Không thể serialize ra JSON
> Nhiều nơi cùng ghi một thứ.

## a.B.C.D.DoX() vi phạm nguyên tắc nào?
- [x] Law of Demeter
- [ ] Liskov Substitution Principle
- [ ] Open/Closed Principle
- [ ] Don't Repeat Yourself
> Biết quá nhiều chi tiết bên trong đối tượng khác.

## Đã đạt ngưỡng p95 đặt ra thì tiếp tục tối ưu vi mô có đáng không?
- [x] Thường không, chỉ thêm phức tạp
- [ ] Có, tối ưu càng nhiều càng tốt
- [ ] Có, miễn là test vẫn còn xanh
- [ ] Không bao giờ được sửa đoạn đó nữa
> Đạt mục tiêu thì dừng.

## Nếu buộc phải viết mã khó hiểu vì hiệu năng thì kèm gì?
- [x] Comment lý do và benchmark bảo vệ
- [ ] Tên người viết và ngày viết đoạn đó
- [ ] Bản code cũ được comment lại bên dưới
- [ ] Cảnh báo "không được sửa đoạn này"
> Người sau không vô tình làm chậm lại.

## Thay đổi API nào thường an toàn?
- [x] Thêm trường tùy chọn vào response
- [ ] Đổi tên một trường trong response
- [ ] Bắt buộc thêm trường mới vào request
- [ ] Đổi kiểu `id` từ số sang chuỗi
> Additive change.

## Header Sunset dùng để báo gì?
- [x] Thời điểm API sẽ ngừng hoạt động
- [ ] Ngày phiên bản API mới được phát hành
- [ ] Thời hạn hết hiệu lực của token
- [ ] Khi nào cache của response hết hạn
> Đi cùng quy trình deprecation.

## Tolerant reader là client làm gì?
- [x] Bỏ qua trường lạ trong response
- [ ] Chấp nhận mọi lỗi server trả về
- [ ] Tự sửa dữ liệu sai rồi gửi lại
- [ ] Từ chối response có trường lạ
> Server thêm trường không làm vỡ client.

## Phản hồi code review tốt nên có gì?
- [x] Lý do, đề xuất và mức bắt buộc
- [ ] Lời khen chung và một điểm số
- [ ] Chỉ nêu dòng sai, để người viết đoán
- [ ] Viết lại đoạn code theo ý reviewer
> Phân biệt "phải sửa" và "gợi ý".

## Viết lại hệ cũ cả năm, chưa phát hành gì. Cách ít rủi ro hơn?
- [x] Thay dần từng phần sau một lớp chuyển
- [ ] Thêm người để viết lại nhanh hơn
- [ ] Đóng băng hệ cũ tới khi xong
- [ ] Phát hành tất cả trong một lần cuối
> Strangler fig giao giá trị sớm.

## Đội không nhớ vì sao có đoạn retry lạ, sợ xóa. Lẽ ra cần?
- [x] Ghi lý do bằng comment, test hoặc ADR
- [ ] Cấm mọi người sửa file đó
- [ ] Thêm try-catch bao quanh đoạn ấy
- [ ] Chụp màn hình code lúc viết
> Lý do là phần code không tự nói.

## Feature flag đã bật 100% từ sáu tháng. Nên làm gì?
- [x] Xóa cờ và nhánh code không dùng
- [ ] Giữ lại để phòng khi cần tắt
- [ ] Đổi tên cờ cho dễ hiểu hơn
- [ ] Thêm cờ thứ hai để điều khiển cờ này
> Cờ chết là nợ.

## Đổi tên hàm dùng ở 200 chỗ an toàn nhất bằng?
- [x] Công cụ refactor của IDE rồi build
- [ ] Tìm và thay chuỗi trên cả repo
- [ ] Sửa tay từng file rồi nhìn lại
- [ ] Giữ tên cũ và thêm comment
> Công cụ hiểu ký hiệu, không chỉ chữ.

## Hai service phải luôn phát hành cùng nhau vì chung lược đồ. Vấn đề?
- [x] Coupling qua database
- [ ] Thiếu unit test ở cả hai phía
- [ ] Hai đội dùng chung một repo
- [ ] Giao tiếp qua HTTP quá chậm
> Lược đồ chung trói hai bên.

## Nhận xét review "đoạn này dở" nên đổi thành?
- [x] Vấn đề gì, ví dụ, và gợi ý cách sửa
- [ ] "Tôi sẽ không làm kiểu này"
- [ ] "Đọc lại sách clean code đi"
- [ ] "Sửa lại cho sạch hơn nhé"
> Góp ý về code, có lý do.

## Tối ưu làm code khó đọc nhưng không có số đo trước sau. Reviewer nên?
- [x] Đề nghị đưa số đo chứng minh
- [ ] Duyệt vì tối ưu luôn đáng làm
- [ ] Từ chối mọi code khó đọc
- [ ] Tự viết benchmark rồi âm thầm duyệt
> Không đo thì không biết có đáng.

## Siết độ dài tên từ 100 xuống 50 trên API đang chạy. Kiểm gì trước?
- [x] Dữ liệu và client hiện có vượt 50 không
- [ ] Tốc độ của bước validate mới
- [ ] Màu thông báo lỗi trên giao diện
- [ ] Độ dài cột trong database dev
> Siết ràng buộc là thay đổi phá vỡ.
