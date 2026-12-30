---
title: Bài test cuối khóa: Dẫn dắt kỹ thuật
---

<!-- exercise -->
Bài làm dạng tình huống, 2 giờ, viết như đang làm thật.

**Tình huống.** Bạn là senior trong đội 5 người của một ứng dụng học tập, 80.000 người dùng. Giám đốc nói: "Người học bỏ cuộc sau tuần đầu nhiều quá, làm cái gì đi. Quý sau phải khác."
1. Viết 6 câu hỏi sẽ hỏi, hỏi ai, và 3 số liệu sẽ lấy trước.
2. Viết bản tóm tắt bài toán một trang, có mục "Không làm".
3. Viết phần tóm tắt, phương án khác và triển khai của design doc.
4. Chia thành các lát dọc cho 6 tuần, ước lượng ba điểm, nêu rủi ro lớn nhất và cách thử sớm.
5. Tuần thứ 3, bản phát hành gửi nhầm 40.000 thông báo lúc 3 giờ sáng. Viết cập nhật đầu tiên cho giám đốc và ba việc cần làm trong postmortem.
6. Một bạn junior trong đội vừa gây ra lỗi đó. Bạn nói gì với bạn ấy?

### Phần B. Tính toán và phán đoán (45 phút)

7. Bốn việc có ước lượng (O, M, P) ngày: (1, 2, 3), (2, 3, 10), (3, 4, 5), (1, 3, 5). Tính trung bình tổng, độ lệch tổng, mức an toàn. Mỗi tuần giao được 2,5 ngày công thì hẹn mấy tuần?
8. Sự cố: tỉ lệ lỗi 40% trong 25 phút, 300 request mỗi phút. Mục tiêu 99,9% trên 30 ngày. Sự cố dùng bao nhiêu phần ngân sách lỗi?
9. Design doc của một đồng nghiệp chỉ có một phương án và ghi "rủi ro: không có". Viết 3 góp ý có nhãn.
10. Một PR 1.200 dòng gửi chiều thứ Sáu, cần merge trong ngày. Bạn làm gì? Nêu cả điều kiện để từ chối.
11. Người bạn đang kèm xin đổi sang đội khác. Viết những gì bạn nói trong 5 phút đầu.
12. Quản lý bảo "cứ làm đi, không cần viết tài liệu" cho một thay đổi cấu trúc dữ liệu khó đảo ngược. Viết câu trả lời, tối đa 5 câu.

### Phần bổ sung
13. Đang viết design doc thì đội khác đổi API mà bạn phụ thuộc. Viết đoạn cập nhật gửi người liên quan.
14. Dự án 6 tuần, hết tuần 3 mới xong 30%. Viết tin cho quản lý gồm các lựa chọn.
15. Hai senior trong đội bất đồng về việc tách service đã một tuần. Bạn dẫn dắt thế nào để ra quyết định?
16. Cảnh báo kêu nhiều tới mức cả đội tắt thông báo, rồi lỡ một sự cố thật. Đề xuất việc cần làm.
17. Bạn được giao kèm một người đã đi làm 8 năm nhưng mới vào lĩnh vực. Lập kế hoạch tháng đầu.
18. Giám đốc muốn hứa với khách một ngày phát hành trước khi đội ước lượng. Bạn trao đổi thế nào?

<!-- answer -->
Tự chấm 24 điểm, mỗi câu 4 điểm, đạt từ 17.
1. Hỏi giám đốc (thành công là gì, vì sao quý sau), hỏi **người học đã bỏ** (kể lại tuần đầu). Số liệu: tỉ lệ còn học theo ngày 1, 3, 7; bước nào rời đi nhiều nhất; khác nhau giữa các nguồn đăng ký.
2. Có số hiện tại, mục tiêu đo được (ví dụ tỉ lệ còn học ngày 7 từ 22% lên 30%), giả định nguy hiểm nhất, ít nhất 4 dòng không làm.
3. Có phương án không cần viết mã (sửa bài đầu tiên cho dễ hơn, gọi điện cho 20 người), đánh đổi rõ, cờ tính năng, cách quay lui.
4. Tuần 1 đã có thứ người dùng thật chạm vào. Rủi ro lớn nhất thường là **đoán sai nguyên nhân bỏ cuộc**, thử bằng một nhóm nhỏ.
5. Cập nhật: chuyện gì, bao nhiêu người, đã dừng chưa, đang làm gì, giờ báo tiếp. Việc cần làm sửa **hệ thống**: giới hạn số lượng gửi mỗi lần, khung giờ cấm gửi, bắt buộc gửi thử cho nhóm nội bộ trước. Có người nhận và hạn.
6. Hỏi thăm trước, nói rõ hệ thống đã cho phép lỗi này xảy ra, mời bạn ấy cùng viết postmortem và tự làm một trong các chốt chặn. Không trách, cũng không giấu mức ảnh hưởng.

**Phần B, chấm thêm 24 điểm, mỗi câu 4 điểm, đạt từ 17. Đạt cả khóa khi đạt cả hai phần.**

7. Trung bình: 2 + 4 + 4 + 3 = **13 ngày**. Độ lệch từng việc (P − O)/6: 0,33; 1,33; 0,33; 0,67; tổng = √(0,11 + 1,78 + 0,11 + 0,44) ≈ **1,56**. An toàn 13 + 3,1 ≈ **16,1 ngày**, tức 6,4 tuần, hẹn **7 tuần**.
8. Lỗi: 300 × 25 × 0,4 = **3.000**. Ngân sách: 300 × 43.200 × 0,001 = **12.960**. Dùng khoảng **23%**.
9. Ví dụ: **Chặn**: thiếu phương án khác, kể cả "không làm gì"; **Chặn**: nêu ít nhất rủi ro dữ liệu và cách quay lui; **Hỏi**: số liệu nào cho thấy vấn đề đủ lớn.
10. Hỏi vì sao phải hôm nay; xem phần khó đảo ngược trước; đề nghị tách, chỉ merge phần cần, đặt sau cờ. Từ chối khi có đổi cấu trúc dữ liệu hoặc quyền mà không đọc kịp, không quay lui được, hoặc không ai trực cuối tuần.
11. Cảm ơn vì nói thẳng; hỏi họ đang tìm điều gì; không trách, không níu bằng lời hứa mơ hồ; hỏi có gì ở đội hiện tại nên sửa; đề nghị giúp chuyển giao.
12. Nêu cái giá cụ thể của việc làm sai, đề nghị bản rất ngắn (nửa trang, nửa ngày) gồm cấu trúc mới, cách chuyển dữ liệu, cách quay lui; nếu vẫn không, ghi lại quyết định trong một ADR ngắn rồi làm.

### Phần bổ sung
Mỗi câu 4 điểm, tổng 24, đạt từ 17.
13. Nêu điều đã đổi, phần thiết kế bị ảnh hưởng, việc đang làm để xác minh, quyết định cần ai đưa ra và trước ngày nào.
14. Nói con số thật và lý do, đưa ít nhất hai lựa chọn (cắt phạm vi cụ thể, lùi hạn cụ thể), khuyến nghị một, hẹn mốc kiểm tra lại.
15. Phân biệt bất đồng về dữ kiện, ưu tiên hay sở thích; đặt tiêu chí và hạn; đo điều đo được; chỉ định người quyết; ghi ADR và cả hai cam kết.
16. Phân loại cảnh báo theo việc phải làm ngay; bỏ hoặc hạ cấp cái không hành động được; báo động theo triệu chứng người dùng; rà hằng tuần; có người nhận và hạn.
17. Hỏi họ đã biết gì; mục tiêu theo tuần với một thay đổi nhỏ được phát hành sớm; từ điển nghiệp vụ và sơ đồ hệ thống; lịch trao đổi cố định; để họ góp ý ngược lại.
18. Hỏi ngày đó phục vụ điều gì; nêu khoảng ước lượng sơ bộ và độ chắc chắn; đề nghị vài ngày để làm rõ rồi mới hứa; phân biệt mục tiêu với cam kết.
