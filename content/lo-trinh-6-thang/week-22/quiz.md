---
title: Test tuần 22: Refactor, technical debt và quyết định kiến trúc
---

## Technical debt là gì?
- [x] Cái giá trả sau của lựa chọn nhanh trước mắt
- [ ] Mọi dòng code cũ
- [ ] Tiền AWS
- [ ] Số bug bằng 0
> Ghi rõ tác động để ưu tiên.

## ADR ghi gì?
- [x] Bối cảnh, quyết định, hệ quả
- [ ] Mật khẩu
- [ ] Danh sách commit
- [ ] Lịch nghỉ
> Người sau hiểu vì sao.

## Trước khi refactor nên có?
- [x] Test mô tả hành vi hiện tại
- [ ] Nhánh xóa test
- [ ] Deploy thẳng
- [ ] Đổi luôn tính năng
> Giữ hành vi không đổi.

## Strangler fig là?
- [x] Thay dần hệ cũ từng phần
- [ ] Viết lại toàn bộ một lần
- [ ] Xóa hệ cũ trước
- [ ] Một loại index
> Giảm rủi ro.

## Coupling cao gây gì?
- [x] Đổi một chỗ vỡ nhiều chỗ
- [ ] Tăng hiệu năng chắc chắn
- [ ] Ít bug hơn
- [ ] Dễ test hơn
> Mục tiêu là coupling thấp, cohesion cao.

## Thay đổi nào phá vỡ API?
- [x] Xóa hoặc đổi nghĩa một trường
- [ ] Thêm trường tùy chọn
- [ ] Thêm endpoint
- [ ] Tăng tốc
> Client cũ có thể hỏng.

## Khi nào chấp nhận code khó đọc hơn để nhanh hơn?
- [x] Khi số đo chứng minh đó là nút thắt
- [ ] Luôn luôn
- [ ] Khi thích
- [ ] Không bao giờ đo
> Ghi chú lý do bên cạnh.

## Quyết định khó đảo ngược nên?
- [x] Cân nhắc kỹ và ghi ADR
- [ ] Quyết trong 1 phút
- [ ] Không ghi
- [ ] Để mỗi người làm một kiểu
> Chi phí sửa sai cao.

## Debt nào nên ưu tiên trả trước?
- [x] Ở vùng hay đổi hoặc rủi ro cao
- [ ] Ở file cũ không ai động tới
- [ ] Ở đoạn mã trông xấu nhất
- [ ] Ở module sắp bị xóa bỏ
> Nơi đó trả lãi nhiều nhất.

## Debt "có chủ ý" là gì?
- [x] Chọn làm nhanh và biết sẽ phải sửa
- [ ] Lỗi do chưa hiểu công nghệ
- [ ] Bug do đối thủ cố tình gài
- [ ] Test được viết quá nhiều
> Đánh đổi có ý thức.

## ADR ghi lại điều gì quan trọng nhất?
- [x] Bối cảnh và lý do của quyết định
- [ ] Từng dòng mã đã được thay đổi
- [ ] Lịch họp hằng tuần của cả đội
- [ ] Kết quả mọi lần chạy unit test
> Người sau hiểu vì sao.

## Quyết định trong ADR đã chấp nhận bị đổi thì làm gì?
- [x] Viết ADR mới thay thế cái cũ
- [ ] Sửa đè nội dung ADR cũ
- [ ] Xóa ADR cũ khỏi repo
- [ ] Chỉ báo miệng cho đội
> Giữ được lịch sử suy nghĩ.

## Quyết định nào đáng viết ADR nhất?
- [x] Khó đảo ngược hoặc tranh luận nhiều
- [ ] Đổi tên một biến cục bộ cho dễ đọc hơn
- [ ] Sửa lỗi chính tả trong log
- [ ] Nâng bản vá một thư viện
> Chi phí đổi ý càng cao càng cần ghi.

## ADR nên lưu ở đâu?
- [x] Trong repo, cạnh mã nguồn
- [ ] Trong đầu trưởng nhóm
- [ ] Trong tin nhắn riêng tư
- [ ] Trong log của production
> Đi cùng phiên bản mã.

## Strangler pattern là gì?
- [x] Thay dần hệ cũ bằng phần mới
- [ ] Viết lại tất cả rồi đổi một lần
- [ ] Giữ nguyên hệ cũ mãi mãi
- [ ] Xóa mã cũ trước khi có mã mới
> Chuyển từng chức năng, rủi ro thấp.

## Đang refactor thì phát hiện bug, nên làm gì?
- [x] Ghi lại và sửa ở commit riêng
- [ ] Sửa luôn chung trong commit refactor
- [ ] Xóa test liên quan tới bug
- [ ] Bỏ toàn bộ phần đã refactor
> Refactor không đổi hành vi.

## Vì sao refactor nên đi từng bước nhỏ?
- [x] Lỗi dễ khoanh vùng và quay lại
- [ ] Trình biên dịch chỉ nhận file nhỏ
- [ ] Git giới hạn số dòng mỗi commit
- [ ] Test chỉ chạy được một lần
> Mỗi bước build và test xanh.

## Dependency vòng giữa A và B phá bằng cách nào?
- [x] Đưa vào interface hoặc tách phần chung
- [ ] Cho B tham chiếu A thêm lần nữa
- [ ] Gộp mọi module thành biến static
- [ ] Tắt cảnh báo của trình biên dịch
> Hoặc dùng sự kiện.

## Module tốt có tính chất nào?
- [x] Gắn kết cao bên trong, coupling thấp bên ngoài
- [ ] Gắn kết thấp bên trong, coupling cao bên ngoài
- [ ] Mọi lớp đều public cho module khác dùng
- [ ] Chia sẻ chung trạng thái thay đổi được
> High cohesion, low coupling.

## Shared mutable state gây vấn đề gì?
- [x] Khó suy luận và dễ lỗi đồng thời
- [ ] Làm mã không thể biên dịch được
- [ ] Khiến mọi truy vấn mất index
- [ ] Buộc phải dùng microservices
> Nhiều nơi cùng ghi một thứ.

## a.B.C.D.DoX() vi phạm nguyên tắc nào?
- [x] Law of Demeter
- [ ] CAP theorem
- [ ] Least privilege
- [ ] Expand/contract
> Biết quá nhiều chi tiết bên trong đối tượng khác.

## Đã đạt ngưỡng p95 đặt ra thì tiếp tục tối ưu vi mô có đáng không?
- [x] Thường không, chỉ thêm phức tạp
- [ ] Có, phải tối ưu tới 0 ms
- [ ] Có, mã càng khó đọc càng nhanh
- [ ] Có, nên viết lại bằng ngôn ngữ khác
> Đạt mục tiêu thì dừng.

## Nếu buộc phải viết mã khó hiểu vì hiệu năng thì kèm gì?
- [x] Comment lý do và benchmark bảo vệ
- [ ] Không cần gì, mã tự giải thích
- [ ] Xóa test để khỏi vướng
- [ ] Đổi tên biến thành một ký tự
> Người sau không vô tình làm chậm lại.

## Thay đổi API nào thường an toàn?
- [x] Thêm trường tùy chọn vào response
- [ ] Đổi kiểu trường từ số sang chuỗi
- [ ] Thêm tham số bắt buộc vào request
- [ ] Xóa trường client đang đọc
> Additive change.

## Header Sunset dùng để báo gì?
- [x] Thời điểm API sẽ ngừng hoạt động
- [ ] Thời hạn của access token
- [ ] Giờ server đi bảo trì hằng đêm
- [ ] Thời gian cache của response
> Đi cùng quy trình deprecation.

## Tolerant reader là client làm gì?
- [x] Bỏ qua trường lạ trong response
- [ ] Báo lỗi khi có bất kỳ trường mới
- [ ] Đoán giá trị khi thiếu xác thực
- [ ] Tự sửa dữ liệu sai của server
> Server thêm trường không làm vỡ client.

## Phản hồi code review tốt nên có gì?
- [x] Lý do, đề xuất và mức bắt buộc
- [ ] Chỉ chữ "sai" bên cạnh dòng mã
- [ ] Nhận xét về tính cách người viết
- [ ] Yêu cầu viết lại mà không giải thích
> Phân biệt "phải sửa" và "gợi ý".
