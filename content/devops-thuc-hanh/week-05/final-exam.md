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

### Phần bổ sung

10. Dịch vụ có p50 = 40 ms, p99 = 4 s, CPU thấp. Nêu các giả thuyết và dữ liệu cần xem để loại từng cái.
11. Thiết kế SLI, SLO và hai mức cảnh báo cho luồng đặt hàng.
12. Một PR thêm cột `NOT NULL` và code đọc cột đó trong cùng lần phát hành. Giải thích rủi ro và viết lại kế hoạch.
13. Image production nặng 1,2 GB, chạy root, build mất 15 phút. Nêu thay đổi và cách đo kết quả.
14. Đội bị gọi 30 lần mỗi tuần, phần lớn tự hết. Kế hoạch trong một tháng.
15. Máy chủ duy nhất hỏng ổ đĩa. Viết điều bạn cần đã chuẩn bị để chạy lại trong 2 giờ.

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

### Phần bổ sung: đáp án và cách chấm

Mỗi câu 2 điểm, tổng phần này 12, đạt từ 8.

10. Chờ khóa hoặc truy vấn chậm, cạn pool kết nối, dịch vụ ngoài chậm, GC hoặc bị bóp CPU (1). Trace của request chậm, số kết nối đang chờ, số liệu throttle, log database (1).
11. SLI đo ở cổng vào: tỉ lệ đặt hàng thành công và tỉ lệ nhanh hơn ngưỡng; SLO có cửa sổ, ví dụ 99,9% trong 30 ngày (1). Gọi người khi tốc độ tiêu 14,4 (1 giờ và 5 phút), ticket khi 6 (6 giờ và 30 phút), kèm runbook (1).
12. Bản cũ không ghi cột nên insert lỗi, không quay lại được, có thể khóa bảng (1). Thêm cột cho phép NULL, ghi cả hai, chép theo lô, thêm ràng buộc bằng `NOT VALID` rồi `VALIDATE`, sau đó mới đọc và siết (1).
13. Nhiều giai đoạn, image nền nhỏ, `.dockerignore`, chép file thư viện trước, cache cho CI, `USER` không phải root (1). Đo kích thước, thời gian build, số lỗ hổng trước và sau (1).
14. Phân loại 30 cuộc gọi theo hành động đã làm; xóa hoặc chuyển thành ticket cái không cần người (1). Chuyển sang cảnh báo theo triệu chứng và burn rate, có runbook, xem lại hằng tuần (1).
15. Sao lưu ở nơi khác đã khôi phục thử, có RPO (1). Hạ tầng và cấu hình trong code, image trong registry, bí mật lấy lại được, runbook và cách đổi DNS đã diễn tập (1).
