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

<!-- answer -->
Tự chấm 24 điểm, mỗi câu 4 điểm, đạt từ 17.
1. Hỏi giám đốc (thành công là gì, vì sao quý sau), hỏi **người học đã bỏ** (kể lại tuần đầu). Số liệu: tỉ lệ còn học theo ngày 1, 3, 7; bước nào rời đi nhiều nhất; khác nhau giữa các nguồn đăng ký.
2. Có số hiện tại, mục tiêu đo được (ví dụ tỉ lệ còn học ngày 7 từ 22% lên 30%), giả định nguy hiểm nhất, ít nhất 4 dòng không làm.
3. Có phương án không cần viết mã (sửa bài đầu tiên cho dễ hơn, gọi điện cho 20 người), đánh đổi rõ, cờ tính năng, cách quay lui.
4. Tuần 1 đã có thứ người dùng thật chạm vào. Rủi ro lớn nhất thường là **đoán sai nguyên nhân bỏ cuộc**, thử bằng một nhóm nhỏ.
5. Cập nhật: chuyện gì, bao nhiêu người, đã dừng chưa, đang làm gì, giờ báo tiếp. Việc cần làm sửa **hệ thống**: giới hạn số lượng gửi mỗi lần, khung giờ cấm gửi, bắt buộc gửi thử cho nhóm nội bộ trước. Có người nhận và hạn.
6. Hỏi thăm trước, nói rõ hệ thống đã cho phép lỗi này xảy ra, mời bạn ấy cùng viết postmortem và tự làm một trong các chốt chặn. Không trách, cũng không giấu mức ảnh hưởng.
