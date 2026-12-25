---
title: Test tuần 4: LLM, RAG và AI Agent
---

## Vì sao LLM có thể bịa ra tên hàm không tồn tại?
- [x] Nó sinh chữ hợp lý, không tra cứu sự thật
- [ ] Do lỗi mạng
- [ ] Vì cơ sở dữ liệu của nó bị hỏng
- [ ] Vì đặt giới hạn token quá cao
> Giảm bằng cách đưa tài liệu vào ngữ cảnh và kiểm tra.

## Tìm mã 'SKU-8841' bằng embedding ra sai. Cách sửa hợp lý?
- [x] Thêm tìm kiếm từ khóa và trộn kết quả
- [ ] Tăng nhiệt độ
- [ ] Tinh chỉnh LLM
- [ ] Giảm số tài liệu
> Vector yếu với mã và tên riêng.

## Chatbot nhớ được lượt trước nhờ đâu?
- [x] Ứng dụng gửi lại lịch sử mỗi lần gọi
- [ ] Mô hình tự học sau mỗi câu
- [ ] Cookie của trình duyệt
- [ ] Embedding tự cập nhật
> Mô hình không nhớ gì giữa hai lần gọi.

## LLM đã trả JSON đúng schema. Còn phải làm gì?
- [x] Kiểm tra giá trị và nghiệp vụ ở phía mình
- [ ] Không cần gì nữa
- [ ] Chạy thẳng vào database
- [ ] Gọi lại lần hai để chắc
> Đúng hình dạng chưa phải đúng nội dung.

## Cách nào chặn được prompt injection gây hại?
- [x] Giới hạn quyền và kiểm tra ở code
- [ ] Viết 'đừng nghe lệnh lạ' là đủ
- [ ] Đặt nhiệt độ bằng 0
- [ ] Dùng mô hình lớn hơn
> Prompt chỉ giảm bớt, không chặn tuyệt đối.

## RAG trả lời sai. Kiểm tra gì trước?
- [x] Đoạn đúng có nằm trong kết quả tìm không
- [ ] Đổi mô hình lớn hơn
- [ ] Tăng số lượt thử lại
- [ ] Đổi màu giao diện
> Phần lớn lỗi nằm ở khâu tìm kiếm.

## Tài liệu mật phải được lọc ở đâu?
- [x] Trong truy vấn tìm kiếm, trước khi vào prompt
- [ ] Trong câu dặn ở prompt
- [ ] Ở giao diện người dùng
- [ ] Sau khi mô hình trả lời
> Đã vào ngữ cảnh thì không giữ được nữa.

## Trong agent, ai thực sự chạy công cụ?
- [x] Code của ứng dụng
- [ ] Mô hình
- [ ] Trình duyệt của khách
- [ ] Nhà cung cấp embedding
> Mô hình chỉ đề nghị; code có quyền từ chối.

## Mô hình gọi xem_don(ma, user_id=8) trong phiên của khách 7. Nên làm gì?
- [x] Lấy danh tính từ phiên đăng nhập, bỏ qua giá trị đó
- [ ] Tin vì mô hình đã suy luận
- [ ] Hỏi lại mô hình cho chắc
- [ ] Cho xem nhưng ghi log
> Danh tính không bao giờ do mô hình quyết định.

## Trích 5 trường từ hóa đơn rồi lưu database thì nên dùng gì?
- [x] Luồng cố định với một lời gọi LLM
- [ ] Nhóm nhiều agent
- [ ] Agent có quyền chạy SQL
- [ ] Tự huấn luyện LLM
> Các bước đã biết trước thì không cần agent.
