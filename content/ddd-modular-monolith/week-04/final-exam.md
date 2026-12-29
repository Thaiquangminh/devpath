---
title: Bài test cuối khóa: DDD và modular monolith
---

<!-- exercise -->
Thời gian 90 phút.
1. Phòng khám thú y cần đặt lịch, bệnh án, hóa đơn, nhắc tiêm. Phân loại subdomain, vẽ context map, ghi kiểu quan hệ.
2. Thiết kế aggregate cho "lịch hẹn": bác sĩ không trùng giờ, hủy trước 24 giờ thì miễn phí, trễ 3 lần thì phải đặt cọc. Nói rõ quy tắc nào nằm ở đâu.
3. Viết mã C# cho aggregate đó, gồm một domain event.
4. Đồng nghiệp viết `JOIN billing.invoices` trong module Lịch hẹn. Giải thích vấn đề và đưa hai cách thay.
5. Hai lễ tân cùng đặt một bác sĩ lúc 9:00. Trình bày hai lớp bảo vệ.
6. Khi nào bạn khuyên **không** dùng DDD? Nêu ba dấu hiệu.

**Phần mở rộng**

7. Module Hóa đơn hỏng 2 giờ. Thiết kế sao cho lễ tân vẫn đặt lịch được và không mất hóa đơn nào.
8. Sau khi bản mới phát sự kiện thêm trường, một người nghe cũ bắt đầu lỗi. Nêu nguyên nhân có thể và quy tắc đổi hợp đồng.

<!-- answer -->
Mỗi câu 3 điểm. Phần chính 18 điểm, đạt từ 13; làm cả phần mở rộng thì tính 24 điểm, đạt từ 17.
1. Cốt lõi: đặt lịch hoặc bệnh án (có lập luận). Chung: hóa đơn, nhắc tin. Có sự kiện `AppointmentCompleted` từ Lịch hẹn sang Hóa đơn.
2. Phí hủy: phương thức của aggregate (so giờ được truyền vào). Không trùng giờ: trải trên nhiều lịch nên dùng ràng buộc database. Trễ 3 lần: domain service hoặc dữ liệu tóm tắt về khách, nạp trước rồi truyền vào.
3. Không setter công khai, `now` là tham số, phát `AppointmentCancelled` kèm mức phí, gọi hủy hai lần không phát hai sự kiện.
4. Mất ranh giới: đổi bảng hóa đơn là hỏng Lịch hẹn, không tách được. Thay bằng gọi `IBillingApi` theo lô, hoặc giữ bản sao `has_unpaid_invoice` cập nhật qua sự kiện.
5. Exclusion constraint trên `(doctor_id, khoảng thời gian)` trong PostgreSQL là lớp chắc chắn; kiểm tra trước để báo lỗi đẹp cho người dùng là lớp còn lại. Chỉ kiểm tra trước thì không đủ.
6. CRUD thuần, sản phẩm đang thử nghiệm chưa rõ nghiệp vụ, logic chủ yếu nằm ở báo cáo hoặc xử lý dữ liệu; hoặc không có ai hiểu nghiệp vụ để trao đổi.

**Phần mở rộng**

7. Lịch hẹn ghi outbox trong transaction, Hóa đơn nhận sau và chống trùng bằng inbox; không gọi đồng bộ trên đường đặt lịch; cảnh báo khi hàng tồn quá ngưỡng. (3 điểm)
8. Người nghe từ chối trường lạ, hoặc trường cũ bị đổi nghĩa. Chỉ thêm trường tùy chọn, người nghe bỏ qua trường không biết; thay đổi phá vỡ thì phát hành phiên bản mới chạy song song. (3 điểm)
