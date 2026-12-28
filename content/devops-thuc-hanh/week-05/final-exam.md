---
title: Bài test cuối khóa: DevOps thực hành
---

<!-- exercise -->
Làm trong 90 phút, không tra cứu.
1. Giải thích bốn chỉ số DORA và vì sao tăng tần suất triển khai có thể **giảm** rủi ro.
2. Pod ở trạng thái `CrashLoopBackOff`. Viết lần lượt các lệnh bạn chạy và ý nghĩa kết quả của từng lệnh.
3. Cập nhật không rơi request cần những mảnh nào? Thiếu từng mảnh thì hỏng ra sao?
4. `terraform plan` báo `1 to add, 0 to change, 1 to destroy` trên database production. Bạn làm gì trong 10 phút tới?
5. SLO 99,9% trong 30 ngày. Sự cố sáng nay làm 30% request lỗi trong 40 phút. Đã tiêu bao nhiêu ngân sách? Đội nên làm gì?
6. Một action bên thứ ba bạn dùng bị chiếm quyền đêm qua. Liệt kê việc cần làm theo thứ tự.
7. Viết khung phân tích sau sự cố cho câu 5, có hai việc cần làm cụ thể.

**Phần mở rộng**

8. Terraform state bị ai đó xóa mất, hạ tầng vẫn chạy. Làm gì và phòng thế nào?
9. Một bí mật production bị in ra log CI công khai. Việc làm theo thứ tự.

<!-- answer -->
Tự chấm 14 điểm, mỗi câu 2 điểm, đạt từ 10.
1. Tần suất, thời gian từ commit tới production, tỉ lệ thay đổi lỗi, thời gian khôi phục. Triển khai thường xuyên thì mỗi lần nhỏ: dễ review, dễ tìm lỗi, dễ quay lại, và quy trình được luyện nhiều.
2. `describe pod` (Events, mã thoát, lý do) → `logs --previous` (lỗi của lần chết trước) → mã 137 thì xem OOMKilled và limit, mã 1 thì xem cấu hình → so với bản trước, `rollout undo` nếu vừa triển khai.
3. Readiness đúng (thiếu: Pod mới nhận request khi chưa sẵn sàng); `maxUnavailable: 0` (thiếu: hụt năng lực); khoảng chờ trước khi tắt (thiếu: request vẫn tới Pod đang tắt); tắt êm (thiếu: request dở bị cắt). Cộng điểm: schema tương thích hai bản.
4. **Không apply.** Tìm dòng `forces replacement` và commit gây ra. Nếu do đổi tên hoặc chuyển chỗ thì dùng `moved`; do thuộc tính không sửa được thì lên kế hoạch di chuyển có sao lưu. Bật `prevent_destroy` và chống xóa.
5. Ngân sách tương đương 43,2 phút hỏng hoàn toàn. 40 × 30% = 12 phút, tức khoảng 28% (giả sử lượng truy cập đều). Còn ngân sách nên chưa cần dừng phát hành, nhưng làm ngay việc khắc phục chính.
6. Dừng các workflow dùng action đó → liệt kê lần chạy trong khoảng thời gian bị chiếm → **đổi mọi bí mật** mà các lần chạy đó đọc được → kiểm tra image, gói, commit được tạo trong thời gian đó → ghim SHA sạch → xem nhật ký truy cập cloud → viết phân tích.
7. Có tóm tắt, ảnh hưởng bằng số, mốc thời gian, yếu tố góp phần, điều làm tốt, hai việc có người nhận và hạn. Mất điểm nếu nguyên nhân là tên một người.

**Phần mở rộng**

8. Không `apply`. Khôi phục phiên bản cũ của state từ backend có versioning; không có thì `import` từng tài nguyên rồi kiểm bằng `plan` cho tới khi không còn thay đổi. Phòng: backend từ xa có khóa, versioning và quyền xóa hạn chế.
9. Đổi bí mật ngay, kiểm nhật ký truy cập xem đã bị dùng chưa, xóa log, sửa workflow để không in ra, ghi sự cố.
