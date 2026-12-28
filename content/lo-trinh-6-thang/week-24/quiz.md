---
title: Test tuần 24: Capstone: hoàn thiện kiến trúc CatHub
---

## Capstone nên chốt phạm vi để làm gì?
- [x] Hoàn thành được và đo được
- [ ] Thêm vô hạn tính năng
- [ ] Tránh viết tài liệu
- [ ] Bỏ test
> Phạm vi rõ kèm tiêu chí xong.

## Vertical slice là?
- [x] Một tính năng xuyên từ API tới DB
- [ ] Làm hết DB trước rồi mới API
- [ ] Chia theo người
- [ ] Chỉ làm UI
> Có thể chạy thử sớm.

## Migration nên được quản lý thế nào?
- [x] Theo phiên bản trong git
- [ ] Sửa tay trên server
- [ ] Không lưu
- [ ] Gộp vào README
> Dựng lại được môi trường.

## Sơ đồ kiến trúc tốt cần?
- [x] Thành phần, luồng dữ liệu, ranh giới
- [ ] Mọi biến trong code
- [ ] Chỉ logo dịch vụ
- [ ] Ảnh chụp IDE
> Người mới đọc hiểu được.

## Pipeline deploy cần có gì khi lỗi?
- [x] Đường rollback
- [ ] Deploy lại liên tục
- [ ] Xóa DB
- [ ] Tắt log
> Rollback phải được thử trước.

## Thêm cache trong capstone cần kèm?
- [x] Cách invalidation và số đo trước sau
- [ ] Không cần đo
- [ ] TTL vô hạn
- [ ] Cache mọi thứ
> Cache không có lý do là nợ.

## Job nền cần theo dõi gì?
- [x] Độ sâu queue, lỗi, thời gian xử lý
- [ ] Màu nút
- [ ] Số file CSS
- [ ] Không cần
> Job lỗi âm thầm rất khó thấy.

## Review capstone nên so với?
- [x] Yêu cầu và tiêu chí đã đặt
- [ ] Số dòng code
- [ ] Độ dài commit
- [ ] Số package
> Đối chiếu kết quả đo.

## Capstone thành công cần điều gì?
- [x] Phạm vi vừa đủ và hoàn chỉnh
- [ ] Càng nhiều tính năng dở dang càng tốt
- [ ] Dùng mọi công nghệ đã từng đọc qua
- [ ] Giao diện đẹp mà không cần test
> Một lát cắt trọn vẹn đáng giá hơn.

## "Định nghĩa xong" tốt là gì?
- [x] Tiêu chí kiểm chứng được
- [ ] Khi người viết thấy ổn
- [ ] Khi hết thời gian làm
- [ ] Khi mã biên dịch được
> Để không tranh cãi về "xong".

## Ý tưởng hay nhưng ngoài phạm vi nên xử lý sao?
- [x] Ghi vào backlog để sau
- [ ] Làm ngay kẻo quên mất
- [ ] Thay cho tính năng chính
- [ ] Bỏ hẳn không ghi lại
> Giữ phạm vi mà không mất ý.

## Component diagram cần ghi gì trên mũi tên?
- [x] Giao thức, hướng, đồng bộ hay không
- [ ] Số dòng mã của mỗi thành phần
- [ ] Tên người phụ trách từng file
- [ ] Ngày tạo repository đầu tiên
> Người đọc hiểu cách chúng nói chuyện.

## Ranh giới tin cậy (trust boundary) là gì?
- [x] Chỗ dữ liệu đi từ vùng ít tin sang tin hơn
- [ ] Giới hạn số người trong một đội dự án
- [ ] Đường kẻ trang trí giữa hai hộp sơ đồ
- [ ] Thời hạn hiệu lực của chứng chỉ TLS
> Nơi cần kiểm tra và xác thực.

## Migration nên chạy được trong hai tình huống nào?
- [x] Từ DB trống và trên dữ liệu có sẵn
- [ ] Chỉ trên máy người viết và khi demo
- [ ] Chỉ khi xóa sạch dữ liệu trước đó
- [ ] Chỉ khi ứng dụng đang tắt hẳn
> Cả hai đều xảy ra thật.

## Seed dữ liệu test nên làm thế nào?
- [x] Script tái lập được
- [ ] Nhập tay mỗi lần demo
- [ ] Chép từ production nguyên bản
- [ ] Để mỗi người tự nghĩ ra
> Kết quả đo và test mới so sánh được.

## Vì sao làm trọn một luồng thay vì nhiều luồng dở?
- [x] Lộ ra vấn đề tích hợp và dùng được
- [ ] Vì một luồng không cần viết test
- [ ] Vì API chỉ nên có một endpoint
- [ ] Vì database chỉ cần một bảng
> Vertical slice chạy được từ đầu tới cuối.

## Hai admin cùng duyệt một đơn nhận nuôi, cần đảm bảo gì?
- [x] Chỉ một lần duyệt thành công
- [ ] Cả hai đều được ghi nhận
- [ ] Đơn bị xóa để làm lại
- [ ] Người sau ghi đè người trước
> Dùng transaction, điều kiện trạng thái.

## Trước khi thêm cache nên hỏi câu nào đầu tiên?
- [x] Có số đo cho thấy đang cần không
- [ ] Redis phiên bản nào mới nhất
- [ ] Đặt tên key bằng tiếng gì
- [ ] Vẽ biểu tượng gì trên sơ đồ
> Giải pháp đơn giản hơn có đủ không.

## Vì sao mỗi thành phần thêm vào đều có giá?
- [x] Thêm một thứ có thể hỏng và phải vận hành
- [ ] Vì cloud cấm chạy quá ba thành phần
- [ ] Vì mỗi thành phần xóa một index
- [ ] Vì sơ đồ chỉ vẽ được năm hộp
> Độ phức tạp là chi phí.

## Smoke test sau deploy kiểm gì?
- [x] Health ready và một luồng chính
- [ ] Toàn bộ load test nhiều giờ
- [ ] Mọi unit test của thư viện
- [ ] Giá của từng tài nguyên
> Phát hiện nhanh bản deploy hỏng.

## Để rollback nhanh cần chuẩn bị gì?
- [x] Giữ image trước và quy trình rõ
- [ ] Xóa image cũ sau mỗi deploy
- [ ] Sửa trực tiếp mã trên server
- [ ] Luôn DROP cột cũ cùng lúc
> Kèm migration tương thích.

## Migration trong pipeline nên chạy thế nào?
- [x] Một bước có kiểm soát
- [ ] Mỗi instance tự chạy song song
- [ ] Chạy tay không ghi lại
- [ ] Chạy sau khi người dùng báo lỗi
> Tránh nhiều tiến trình cùng đổi schema.

## Chạy dự án từ môi trường sạch chứng minh điều gì?
- [x] README và cấu hình đã đủ
- [ ] Mã không còn bug nào
- [ ] Hệ thống chịu được mọi tải
- [ ] Không cần test nữa
> Không phụ thuộc thứ có sẵn trên máy.

## Trước khi kết thúc capstone nên kiểm tra gì trên cloud?
- [x] Tài nguyên còn đang tính tiền
- [ ] Số sao của repository
- [ ] Màu giao diện console
- [ ] Tên region đẹp nhất
> Dọn để khỏi phát sinh chi phí.
