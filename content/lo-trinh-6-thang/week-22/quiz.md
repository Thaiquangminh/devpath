---
title: Test tuần 22: Refactor, technical debt và quyết định kiến trúc
---

## Technical debt là gì?
- [x] Cái giá trả sau của lựa chọn nhanh trước mắt
- [ ] Phần code cũ được viết bởi người đã rời đội
- [ ] Mọi lỗi đang nằm trong danh sách bug
- [ ] Chi phí hạ tầng tăng theo số người dùng
> Ghi rõ tác động để ưu tiên. Code của người đã đi, mọi bug hay phí hạ tầng không tự là nợ kỹ thuật.

## ADR ghi gì?
- [x] Bối cảnh, quyết định, hệ quả
- [ ] Tên người duyệt, ngày ký, mã vé
- [ ] Toàn bộ code mẫu và cách triển khai
- [ ] Yêu cầu, sơ đồ lớp, lịch làm
> Người sau hiểu vì sao. Người ký, code mẫu hay lịch làm không giải thích quyết định.

## Trước khi refactor nên có?
- [x] Test mô tả hành vi hiện tại
- [ ] Tài liệu thiết kế của hệ mới
- [ ] Số đo hiệu năng của bản cũ
- [ ] Sự đồng ý của mọi người dùng
> Giữ hành vi không đổi. Tài liệu hệ mới, số đo hiệu năng hay sự đồng ý không phát hiện được hành vi bị đổi.

## Strangler fig là?
- [x] Thay dần hệ cũ từng phần
- [ ] Viết lại toàn bộ rồi đổi một lần
- [ ] Chạy hai hệ song song mãi mãi
- [ ] Bọc hệ cũ bằng một database mới
> Giảm rủi ro. Viết lại một lần, chạy song song mãi hay đổi database không phải thay dần.

## Coupling cao gây gì?
- [x] Đổi một chỗ vỡ nhiều chỗ
- [ ] Build chạy chậm hơn hẳn
- [ ] Tốn nhiều bộ nhớ lúc chạy
- [ ] Test tự nhiên chạy được ít hơn
> Mục tiêu là coupling thấp, cohesion cao. Hậu quả chính không phải build, bộ nhớ hay số test.

## Thay đổi nào phá vỡ API?
- [x] Xóa hoặc đổi nghĩa một trường
- [ ] Thêm một endpoint hoàn toàn mới
- [ ] Thêm trường tùy chọn vào response
- [ ] Sửa lỗi chính tả trong tài liệu
> Client cũ có thể hỏng. Thêm endpoint, trường tùy chọn hay sửa tài liệu không đụng tới client đang chạy.

## Khi nào chấp nhận code khó đọc hơn để nhanh hơn?
- [x] Khi số đo chứng minh đó là nút thắt
- [ ] Khi người viết thấy bản đó hay hơn
- [ ] Ngay từ đầu cho mọi đoạn code
- [ ] Khi framework mới khuyến nghị thế
> Ghi chú lý do bên cạnh. Sở thích, tối ưu từ đầu hay lời khuyên framework không phải bằng chứng.

## Quyết định khó đảo ngược nên?
- [x] Cân nhắc kỹ và ghi ADR
- [ ] Quyết luôn cho nhanh rồi sửa sau
- [ ] Để người mới vào đội tự chọn
- [ ] Hoãn vô thời hạn tới khi hết tranh cãi
> Chi phí sửa sai cao. Quyết vội hay giao cho người mới dễ sai đắt, hoãn mãi thì công việc đứng lại.

## Debt nào nên ưu tiên trả trước?
- [x] Ở vùng hay đổi hoặc rủi ro cao
- [ ] Ở vùng cũ nhất, lâu không ai đụng
- [ ] Món dễ sửa nhất để có thành tích
- [ ] Món do người khác tạo ra trước đó
> Nơi đó trả lãi nhiều nhất. Cũ, dễ sửa hay do ai tạo ra không quyết định lãi phải trả.

## Debt "có chủ ý" là gì?
- [x] Chọn làm nhanh và biết sẽ phải sửa
- [ ] Lỗi phát hiện muộn do thiếu test
- [ ] Code xấu vì không biết cách viết hay
- [ ] Phần việc bị khách hàng hủy giữa chừng
> Đánh đổi có ý thức. Lỗi phát hiện muộn, viết dở vì không biết hay việc bị hủy không phải lựa chọn có tính toán.

## ADR ghi lại điều gì quan trọng nhất?
- [x] Bối cảnh và lý do của quyết định
- [ ] Tên người đã quyết định
- [ ] Đoạn code triển khai chi tiết
- [ ] Lịch phát hành của tính năng
> Người sau hiểu vì sao. Tên người, code và lịch phát hành tra được ở nơi khác.

## Quyết định trong ADR đã chấp nhận bị đổi thì làm gì?
- [x] Viết ADR mới thay thế cái cũ
- [ ] Sửa đè lên nội dung ADR cũ
- [ ] Xóa file ADR cũ khỏi repo
- [ ] Giữ nguyên, chỉ báo miệng cho đội
> Giữ được lịch sử suy nghĩ. Sửa đè, xóa hay báo miệng làm mất dấu vì sao từng chọn như vậy.

## Quyết định nào đáng viết ADR nhất?
- [x] Khó đảo ngược hoặc tranh luận nhiều
- [ ] Đặt tên cho một phương thức riêng
- [ ] Nâng phiên bản vá của thư viện
- [ ] Sửa màu một nút trên giao diện
> Chi phí đổi ý càng cao càng cần ghi. Đặt tên, nâng bản vá hay đổi màu đều dễ đảo lại.

## ADR nên lưu ở đâu?
- [x] Trong repo, cạnh mã nguồn
- [ ] Trong email gửi cho cả đội
- [ ] Trên ổ đĩa của trưởng nhóm
- [ ] Trong công cụ chat của công ty
> Đi cùng phiên bản mã. Email, ổ đĩa riêng hay chat khó tìm lại và không theo phiên bản mã.

## Strangler pattern là gì?
- [x] Thay dần hệ cũ bằng phần mới
- [ ] Đổi toàn bộ hệ trong một đêm
- [ ] Giữ hệ cũ và ngừng phát triển
- [ ] Sao chép hệ cũ rồi sửa dần bản sao
> Chuyển từng chức năng, rủi ro thấp. Đổi trong một đêm, đóng băng hay sao chép đều không thay dần chức năng.

## Đang refactor thì phát hiện bug, nên làm gì?
- [x] Ghi lại và sửa ở commit riêng
- [ ] Sửa luôn trong cùng commit refactor
- [ ] Bỏ refactor và chỉ lo sửa bug
- [ ] Xóa test đang đỏ để làm tiếp
> Refactor không đổi hành vi. Sửa chung commit làm lẫn hai mục đích, bỏ refactor hay xóa test là đi lệch.

## Vì sao refactor nên đi từng bước nhỏ?
- [x] Lỗi dễ khoanh vùng và quay lại
- [ ] Vì mỗi bước nhỏ chạy nhanh hơn
- [ ] Để khỏi phải viết test trước
- [ ] Vì Git không lưu được commit lớn
> Mỗi bước build và test xanh. Lý do không phải tốc độ chạy, việc bỏ test hay giới hạn của Git.

## Dependency vòng giữa A và B phá bằng cách nào?
- [x] Đưa vào interface hoặc tách phần chung
- [ ] Gộp A và B thành một file lớn
- [ ] Dùng biến static để giữ tham chiếu
- [ ] Nạp một bên bằng reflection lúc chạy
> Hoặc dùng sự kiện. Gộp file, biến static hay reflection chỉ giấu vòng phụ thuộc chứ không bỏ nó.

## Module tốt có tính chất nào?
- [x] Gắn kết cao bên trong, coupling thấp bên ngoài
- [ ] Gắn kết thấp, biết nhiều về module khác
- [ ] Nhiều phương thức công khai nhất có thể
- [ ] Dùng chung bảng với các module khác
> High cohesion, low coupling. Ba mô tả còn lại đều làm module dính chặt vào nhau hơn.

## Shared mutable state gây vấn đề gì?
- [x] Khó suy luận và dễ lỗi đồng thời
- [ ] Tốn thêm bộ nhớ so với bản sao
- [ ] Biên dịch chậm hơn đáng kể
- [ ] Không thể serialize ra JSON
> Nhiều nơi cùng ghi một thứ. Vấn đề không phải bộ nhớ, biên dịch hay serialize.

## a.B.C.D.DoX() vi phạm nguyên tắc nào?
- [x] Law of Demeter
- [ ] Liskov Substitution Principle
- [ ] Open/Closed Principle
- [ ] Don't Repeat Yourself
> Biết quá nhiều chi tiết bên trong đối tượng khác. Liskov nói về kế thừa, Open/Closed về mở rộng, DRY về lặp kiến thức.

## Đã đạt ngưỡng p95 đặt ra thì tiếp tục tối ưu vi mô có đáng không?
- [x] Thường không, chỉ thêm phức tạp
- [ ] Có, tối ưu càng nhiều càng tốt
- [ ] Có, miễn là test vẫn còn xanh
- [ ] Không bao giờ được sửa đoạn đó nữa
> Đạt mục tiêu thì dừng. Tối ưu thêm tốn công và khó đọc; nhưng cũng không cấm sửa khi có nhu cầu mới.

## Nếu buộc phải viết mã khó hiểu vì hiệu năng thì kèm gì?
- [x] Comment lý do và benchmark bảo vệ
- [ ] Tên người viết và ngày viết đoạn đó
- [ ] Bản code cũ được comment lại bên dưới
- [ ] Cảnh báo "không được sửa đoạn này"
> Người sau không vô tình làm chậm lại. Tên người, code cũ bị comment hay lời cấm không cho biết vì sao và không đo được.

## Thay đổi API nào thường an toàn?
- [x] Thêm trường tùy chọn vào response
- [ ] Đổi tên một trường trong response
- [ ] Bắt buộc thêm trường mới vào request
- [ ] Đổi kiểu `id` từ số sang chuỗi
> Additive change. Đổi tên, thêm trường bắt buộc hay đổi kiểu đều làm client cũ hỏng.

## Header Sunset dùng để báo gì?
- [x] Thời điểm API sẽ ngừng hoạt động
- [ ] Ngày phiên bản API mới được phát hành
- [ ] Thời hạn hết hiệu lực của token
- [ ] Khi nào cache của response hết hạn
> Đi cùng quy trình deprecation. Nó không báo ngày ra bản mới, hạn token hay hạn cache.

## Tolerant reader là client làm gì?
- [x] Bỏ qua trường lạ trong response
- [ ] Chấp nhận mọi lỗi server trả về
- [ ] Tự sửa dữ liệu sai rồi gửi lại
- [ ] Từ chối response có trường lạ
> Server thêm trường không làm vỡ client. Nó không nuốt lỗi, không sửa dữ liệu và không từ chối trường lạ.

## Phản hồi code review tốt nên có gì?
- [x] Lý do, đề xuất và mức bắt buộc
- [ ] Lời khen chung và một điểm số
- [ ] Chỉ nêu dòng sai, để người viết đoán
- [ ] Viết lại đoạn code theo ý reviewer
> Phân biệt "phải sửa" và "gợi ý". Điểm số, chỉ dòng sai hay viết lại hộ không giúp người viết hiểu.

## Viết lại hệ cũ cả năm, chưa phát hành gì. Cách ít rủi ro hơn?
- [x] Thay dần từng phần sau một lớp chuyển
- [ ] Thêm người để viết lại nhanh hơn
- [ ] Đóng băng hệ cũ tới khi xong
- [ ] Phát hành tất cả trong một lần cuối
> Strangler fig giao giá trị sớm. Thêm người, đóng băng hay phát hành một lần vẫn dồn rủi ro về cuối.

## Đội không nhớ vì sao có đoạn retry lạ, sợ xóa. Lẽ ra cần?
- [x] Ghi lý do bằng comment, test hoặc ADR
- [ ] Cấm mọi người sửa file đó
- [ ] Thêm try-catch bao quanh đoạn ấy
- [ ] Chụp màn hình code lúc viết
> Lý do là phần code không tự nói. Cấm sửa, bọc try-catch hay chụp màn hình không lưu được lý do.

## Feature flag đã bật 100% từ sáu tháng. Nên làm gì?
- [x] Xóa cờ và nhánh code không dùng
- [ ] Giữ lại để phòng khi cần tắt
- [ ] Đổi tên cờ cho dễ hiểu hơn
- [ ] Thêm cờ thứ hai để điều khiển cờ này
> Cờ chết là nợ. Giữ, đổi tên hay chồng thêm cờ đều làm nhánh chết nằm lại.

## Đổi tên hàm dùng ở 200 chỗ an toàn nhất bằng?
- [x] Công cụ refactor của IDE rồi build
- [ ] Tìm và thay chuỗi trên cả repo
- [ ] Sửa tay từng file rồi nhìn lại
- [ ] Giữ tên cũ và thêm comment
> Công cụ hiểu ký hiệu, không chỉ chữ. Thay chuỗi dễ đụng nhầm, sửa tay dễ sót, thêm comment không đổi tên.

## Hai service phải luôn phát hành cùng nhau vì chung lược đồ. Vấn đề?
- [x] Coupling qua database
- [ ] Thiếu unit test ở cả hai phía
- [ ] Hai đội dùng chung một repo
- [ ] Giao tiếp qua HTTP quá chậm
> Lược đồ chung trói hai bên. Thiếu test, chung repo hay HTTP chậm không buộc phải phát hành cùng nhau.

## Nhận xét review "đoạn này dở" nên đổi thành?
- [x] Vấn đề gì, ví dụ, và gợi ý cách sửa
- [ ] "Tôi sẽ không làm kiểu này"
- [ ] "Đọc lại sách clean code đi"
- [ ] "Sửa lại cho sạch hơn nhé"
> Góp ý về code, có lý do. Ba câu còn lại vẫn không nói vấn đề là gì và sửa thế nào.

## Tối ưu làm code khó đọc nhưng không có số đo trước sau. Reviewer nên?
- [x] Đề nghị đưa số đo chứng minh
- [ ] Duyệt vì tối ưu luôn đáng làm
- [ ] Từ chối mọi code khó đọc
- [ ] Tự viết benchmark rồi âm thầm duyệt
> Không đo thì không biết có đáng. Duyệt hay bác mà không có số đo đều là đoán, tự đo rồi im lặng thì người viết không học được.

## Siết độ dài tên từ 100 xuống 50 trên API đang chạy. Kiểm gì trước?
- [x] Dữ liệu và client hiện có vượt 50 không
- [ ] Tốc độ của bước validate mới
- [ ] Màu thông báo lỗi trên giao diện
- [ ] Độ dài cột trong database dev
> Siết ràng buộc là thay đổi phá vỡ. Tốc độ validate, màu lỗi hay database dev không cho biết ai sẽ bị từ chối.

## Muốn thay dần một module cũ đang chạy. Cách ít rủi ro?
- [ ] Xóa module cũ trước khi viết cái mới
- [ ] Viết lại toàn bộ rồi bật trong một đêm
- [ ] Chạy hai module ghi chung không kiểm soát
- [x] Chuyển từng phần sau một lớp trung gian
> Strangler fig cho phép quay lui từng phần.

## Characterization test viết khi nào?
- [ ] Khi người dùng báo lỗi mới
- [ ] Khi dự án đã đạt đủ độ phủ mục tiêu
- [x] Trước khi đổi code chưa có test
- [ ] Sau khi refactor đã phát hành
> Nó là lưới an toàn cho thay đổi.

## Quyết định dễ đảo ngược nên xử lý thế nào?
- [ ] Họp nhiều vòng trước khi làm
- [ ] Hoãn tới khi chắc chắn
- [x] Quyết nhanh rồi điều chỉnh
- [ ] Viết tài liệu thật dài
> Công phu dành cho thứ khó quay lại.

## Lợi ích của ranh giới module rõ trong monolith?
- [x] Đổi bên trong mà không lan ra ngoài
- [ ] Mỗi module tự deploy độc lập
- [ ] Không cần database nữa
- [ ] Request chạy nhanh hơn nhiều lần
> Và dễ tách sau này nếu cần.

## Khi nào chấp nhận vay nợ kỹ thuật là hợp lý?
- [ ] Khi đoạn code sẽ không bao giờ ai đọc lại
- [ ] Khi không ai muốn viết test
- [x] Khi biết cái giá và có kế hoạch trả
- [ ] Khi người review đang vắng
> Nợ có chủ ý cần được ghi lại.

## Đổi tên trường trong API công khai an toàn bằng cách?
- [ ] Đổi và tăng số build
- [ ] Đổi vào lúc nửa đêm
- [ ] Đổi tên ngay rồi báo cho client qua email
- [x] Thêm mới, chuyển client, bỏ cũ
> Expand–contract.

## Review code để làm gì ngoài tìm lỗi?
- [ ] Chấm điểm người viết mã
- [ ] Làm chậm bớt việc phát hành
- [ ] Thay cho test tự động
- [x] Chia sẻ hiểu biết trong đội
> Nhiều người cùng hiểu một phần mã.

## Dấu hiệu abstraction thêm quá sớm?
- [ ] Lớp được viết ngắn hơn một trăm dòng
- [ ] Hàm có tên mô tả rõ ràng
- [ ] Module có test đầy đủ
- [x] Interface chỉ có một cách dùng
> Chờ nhu cầu thật rồi trừu tượng.
