---
title: Test tuần 18: Production readiness và vận hành
---

## SLI là gì?
- [x] Chỉ số đo được về chất lượng dịch vụ
- [ ] Hợp đồng phạt
- [ ] Mục tiêu doanh thu
- [ ] Công cụ deploy
> SLO là mục tiêu đặt trên SLI.

## Error budget của SLO 99,9% là?
- [x] 0,1% được phép lỗi
- [ ] 99,9% lỗi
- [ ] 1% lỗi
- [ ] Không có
> Hết ngân sách thì ưu tiên ổn định.

## Cảnh báo tốt nên dựa vào?
- [x] Triệu chứng người dùng thấy
- [ ] Mọi lần CPU nhấp nhô
- [ ] Số dòng code
- [ ] Giờ trong ngày
> Giảm mệt mỏi vì cảnh báo.

## Việc đầu tiên trong sự cố là?
- [x] Giảm ảnh hưởng cho người dùng
- [ ] Tìm người có lỗi
- [ ] Refactor
- [ ] Viết slide
> Rollback thường nhanh nhất.

## Postmortem nên có tính chất gì?
- [x] Không đổ lỗi cá nhân, có hành động cụ thể
- [ ] Chỉ ghi tên người sai
- [ ] Giữ kín với team
- [ ] Không cần timeline
> Mục tiêu là sửa hệ thống.

## RPO là gì?
- [x] Lượng dữ liệu tối đa chấp nhận mất, tính theo thời gian
- [ ] Thời gian khôi phục
- [ ] Số request mỗi giây
- [ ] Chi phí backup
> RTO là thời gian khôi phục.

## Backup chỉ đáng tin khi?
- [x] Đã thử restore thành công
- [ ] File tồn tại
- [ ] Chạy hằng ngày
- [ ] Dung lượng lớn
> Restore thử mới chứng minh được.

## Cách giảm chi phí đúng?
- [x] Đo, tìm khoản lớn rồi chỉnh đúng cỡ
- [ ] Tắt backup
- [ ] Tắt log mọi nơi
- [ ] Xóa giám sát
> Không đánh đổi an toàn một cách mù quáng.

## SLI, SLO, SLA khác nhau thế nào?
- [x] Số đo, mục tiêu, cam kết với khách
- [ ] Mục tiêu, số đo, công cụ giám sát
- [ ] Cam kết, số đo, ngân sách lỗi
- [ ] Log, metric, trace của dịch vụ
> SLA thường kèm hậu quả tài chính.

## SLO 99,9% trong 30 ngày cho error budget khoảng bao nhiêu thời gian?
- [x] Khoảng 43 phút
- [ ] Khoảng 4 phút
- [ ] Khoảng 7 giờ
- [ ] Khoảng 3 ngày
> 0,1% của 30 ngày.

## Khi error budget đã cạn thì nên làm gì?
- [x] Ưu tiên độ tin cậy hơn tính năng mới
- [ ] Nâng SLO lên cao hơn ngay lập tức
- [ ] Tắt toàn bộ cảnh báo đang bật
- [ ] Deploy nhiều hơn để bù thời gian
> Error budget dùng để ra quyết định.

## SLI tốt nên phản ánh điều gì?
- [x] Trải nghiệm người dùng cảm nhận
- [ ] Mức CPU trung bình của máy chủ
- [ ] Số dòng log được ghi mỗi phút
- [ ] Số commit của đội trong tuần
> Ví dụ tỷ lệ request thành công.

## Cảnh báo nên dựa chủ yếu vào gì?
- [x] Triệu chứng người dùng gặp phải
- [ ] Mọi dao động nhỏ của CPU
- [ ] Mỗi dòng log mức Information
- [ ] Số lượng file trên đĩa
> Cảnh báo theo nguyên nhân dễ gây nhiễu.

## Alert fatigue là gì?
- [x] Quá nhiều cảnh báo nhiễu nên bị ngó lơ
- [ ] Hệ thống cảnh báo bị quá tải CPU
- [ ] Cảnh báo tới chậm do mạng yếu
- [ ] Không có cảnh báo nào được cấu hình
> Nguy cơ bỏ sót sự cố thật.

## Mỗi alert mức page nên có gì đi kèm?
- [x] Hành động cụ thể trong runbook
- [ ] Bản sao toàn bộ database
- [ ] Danh sách mọi commit từng có
- [ ] Hóa đơn cloud tháng trước
> Không hành động được thì không nên page.

## Khi sự cố xảy ra, việc ưu tiên đầu tiên là gì?
- [x] Giảm tác động lên người dùng
- [ ] Tìm cho ra nguyên nhân gốc
- [ ] Viết postmortem thật đầy đủ
- [ ] Xác định người gây ra lỗi
> Mitigate trước, điều tra sau.

## Lỗi xuất hiện ngay sau deploy, hành động thường hợp lý nhất là gì?
- [x] Rollback về bản trước
- [ ] Viết tính năng mới để che
- [ ] Chờ xem có tự hết không
- [ ] Xóa log để giảm tải
> Cách nhanh nhất đưa hệ thống về trạng thái tốt.

## Postmortem không đổ lỗi nhằm mục đích gì?
- [x] Học và sửa hệ thống thay vì phạt người
- [ ] Giấu sự cố khỏi các bên liên quan
- [ ] Bỏ qua việc ghi lại timeline
- [ ] Không giao việc cải thiện cho ai
> Người ta dám nói thật.

## RTO là gì?
- [x] Thời gian tối đa để khôi phục dịch vụ
- [ ] Lượng dữ liệu tối đa được mất
- [ ] Thời gian lưu giữ file log
- [ ] Độ trễ tối đa của một request
> Recovery Time Objective.

## Quy tắc backup 3-2-1 là gì?
- [x] 3 bản, 2 loại lưu trữ, 1 bản nơi khác
- [ ] 3 server, 2 database, 1 load balancer
- [ ] 3 ngày, 2 tuần, 1 tháng lưu giữ
- [ ] 3 người, 2 lần review, 1 lần deploy
> Tránh mất cùng lúc.

## Vì sao phải diễn tập restore?
- [x] Backup chưa khôi phục thử thì chưa chắc dùng được
- [ ] Để file backup tự được nén nhỏ lại sau mỗi lần khôi phục thử
- [ ] Để database chạy truy vấn nhanh hơn
- [ ] Để không cần mã hóa bản backup nữa
> Và để biết thời gian khôi phục thật.

## Saturation đo điều gì?
- [x] Tài nguyên đang gần đầy tới đâu
- [ ] Tỷ lệ request trả về lỗi 4xx
- [ ] Thời gian phản hồi trung vị
- [ ] Số người dùng đăng ký mới
> Ví dụ pool kết nối đang dùng trên tối đa.

## Vì sao đặt ngưỡng cảnh báo dung lượng ở 70-80%?
- [x] Còn thời gian xử lý trước khi đầy
- [ ] Đĩa luôn hỏng khi đạt 81%
- [ ] Cloud chỉ cho dùng tới mức đó
- [ ] Để giảm chi phí lưu trữ log
> Cảnh báo ở 100% là quá muộn.

## Right-sizing nghĩa là gì?
- [x] Chọn cỡ tài nguyên khớp nhu cầu thật
- [ ] Luôn chọn instance lớn nhất có sẵn
- [ ] Đặt mọi log ở mức Debug vĩnh viễn
- [ ] Gộp mọi môi trường vào production
> Dựa trên số đo sử dụng.

## Tag tài nguyên cloud giúp gì?
- [x] Biết dự án nào tốn bao nhiêu
- [ ] Tăng tốc độ mạng giữa các máy
- [ ] Mã hóa dữ liệu trên đĩa
- [ ] Tự sửa lỗi cấu hình IAM
> Phân bổ chi phí.

## TTD trong diễn tập sự cố là gì?
- [x] Thời gian để phát hiện sự cố
- [ ] Thời gian để viết postmortem
- [ ] Số lần deploy trong một ngày
- [ ] Dung lượng dữ liệu đã mất
> Time to detect.

## Game day nhằm kiểm tra điều gì?
- [x] Runbook và con người, không chỉ hệ thống
- [ ] Kích thước Docker image và thời gian build của pipeline
- [ ] Số dòng test trong repository
- [ ] Giá của từng loại instance
> Chỗ không rõ trong runbook thì sửa.
