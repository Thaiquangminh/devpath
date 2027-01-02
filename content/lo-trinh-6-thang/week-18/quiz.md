---
title: Test tuần 18: Production readiness và vận hành
---

## SLI là gì?
- [x] Chỉ số đo được về chất lượng dịch vụ
- [ ] Mục tiêu nội bộ cho chất lượng dịch vụ
- [ ] Cam kết có bồi thường với khách
- [ ] Ngưỡng tài nguyên để bật cảnh báo
> SLO là mục tiêu đặt trên SLI. Mục tiêu là SLO, cam kết có bồi thường là SLA.

## Error budget của SLO 99,9% là?
- [x] 0,1% được phép lỗi
- [ ] 99,9% request được phép lỗi
- [ ] 0,9% được phép lỗi
- [ ] 1% được phép lỗi
> Hết ngân sách thì ưu tiên ổn định. Ngân sách bằng 100% trừ SLO.

## Cảnh báo tốt nên dựa vào?
- [x] Triệu chứng người dùng thấy
- [ ] Mức CPU và bộ nhớ từng máy
- [ ] Số dòng log `Error` mỗi phút
- [ ] Mọi exception xuất hiện trong code
> Giảm mệt mỏi vì cảnh báo. CPU, số log hay mọi exception kêu cả khi người dùng không bị gì.

## Việc đầu tiên trong sự cố là?
- [x] Giảm ảnh hưởng cho người dùng
- [ ] Tìm ra nguyên nhân gốc rồi mới sửa
- [ ] Viết postmortem khi còn nhớ
- [ ] Khởi động lại toàn bộ dịch vụ
> Rollback thường nhanh nhất. Chờ tìm nguyên nhân hay khởi động lại tất cả kéo dài hoặc làm nặng ảnh hưởng.

## Postmortem nên có tính chất gì?
- [x] Không đổ lỗi cá nhân, có hành động cụ thể
- [ ] Nêu rõ người gây lỗi để rút kinh nghiệm
- [ ] Chỉ kể lại diễn biến, không giao việc
- [ ] Giữ kín trong đội trực để tránh đổ lỗi
> Mục tiêu là sửa hệ thống. Nêu người gây lỗi làm người ta giấu; không có việc làm hay giữ kín thì không ai học được.

## RPO là gì?
- [x] Lượng dữ liệu tối đa chấp nhận mất, tính theo thời gian
- [ ] Thời gian tối đa chấp nhận để dịch vụ chạy lại sau sự cố
- [ ] Khoảng cách giữa hai lần diễn tập
- [ ] Thời gian giữ bản sao lưu cũ
> RTO là thời gian khôi phục. Thời gian chạy lại là RTO.

## Backup chỉ đáng tin khi?
- [x] Đã thử restore thành công
- [ ] Job sao lưu báo thành công mỗi đêm
- [ ] File có kích thước gần bằng hôm trước
- [ ] Được chép sang replica đồng bộ
> Restore thử mới chứng minh được. Báo thành công, kích thước file và replica không chứng minh khôi phục được.

## Cách giảm chi phí đúng?
- [x] Đo, tìm khoản lớn rồi chỉnh đúng cỡ
- [ ] Cắt đều mọi khoản một tỉ lệ
- [ ] Mua cam kết dài hạn ngay từ đầu
- [ ] Thu nhỏ mọi máy theo CPU trung bình
> Không đánh đổi an toàn một cách mù quáng. Cắt đều hay cam kết sớm bỏ qua khoản nào thật sự lớn và cần thiết.

## SLI, SLO, SLA khác nhau thế nào?
- [x] Số đo, mục tiêu, cam kết với khách
- [ ] Cam kết, mục tiêu, số đo
- [ ] Mục tiêu, số đo, cam kết với khách
- [ ] Số đo, cam kết với khách, mục tiêu
> SLA thường kèm hậu quả tài chính. SLI là số đo, SLO là mục tiêu, SLA là cam kết; ba phương án kia đổi lẫn.

## SLO 99,9% trong 30 ngày cho error budget khoảng bao nhiêu thời gian?
- [x] Khoảng 43 phút
- [ ] Khoảng 4 phút
- [ ] Khoảng 7 giờ
- [ ] Khoảng 9 giờ
> 0,1% của 30 ngày. 4 phút là 99,99%, 7 giờ khoảng 99%.

## Khi error budget đã cạn thì nên làm gì?
- [x] Ưu tiên độ tin cậy hơn tính năng mới
- [ ] Nới SLO để còn ngân sách phát hành
- [ ] Phát hành như thường và trực kỹ hơn
- [ ] Đóng băng cả việc sửa lỗi độ tin cậy
> Error budget dùng để ra quyết định. Nới SLO hay phát hành như cũ làm ngân sách vô nghĩa; sửa độ tin cậy thì không nên đóng băng.

## SLI tốt nên phản ánh điều gì?
- [x] Trải nghiệm người dùng cảm nhận
- [ ] Mức dùng tài nguyên của máy chủ
- [ ] Số dòng log lỗi của ứng dụng
- [ ] Độ phủ của bộ test tự động
> Ví dụ tỷ lệ request thành công. Tài nguyên, log hay độ phủ test không nói người dùng đang gặp gì.

## Cảnh báo nên dựa chủ yếu vào gì?
- [x] Triệu chứng người dùng gặp phải
- [ ] Nguyên nhân có thể xảy ra ở tài nguyên
- [ ] Mọi thay đổi trạng thái của hạ tầng
- [ ] Số exception bắt được trong code
> Cảnh báo theo nguyên nhân dễ gây nhiễu. Nguyên nhân và mọi thay đổi hạ tầng sinh nhiều cảnh báo không ảnh hưởng ai.

## Alert fatigue là gì?
- [x] Quá nhiều cảnh báo nhiễu nên bị ngó lơ
- [ ] Cảnh báo tới chậm vì hàng đợi đầy
- [ ] Người trực không nhận được vì sai kênh
- [ ] Ngưỡng quá cao nên bỏ sót sự cố
> Nguy cơ bỏ sót sự cố thật. Ba ý kia là lỗi của hệ cảnh báo, không phải sự mệt mỏi của người.

## Mỗi alert mức page nên có gì đi kèm?
- [x] Hành động cụ thể trong runbook
- [ ] Biểu đồ CPU của toàn bộ cụm
- [ ] Danh sách người viết ra dịch vụ
- [ ] Toàn bộ log trong một giờ gần nhất
> Không hành động được thì không nên page. Biểu đồ, danh sách tác giả hay log thô không nói phải làm gì.

## Khi sự cố xảy ra, việc ưu tiên đầu tiên là gì?
- [x] Giảm tác động lên người dùng
- [ ] Xác định đúng nguyên nhân gốc
- [ ] Thu đủ log cho postmortem
- [ ] Báo cáo lên quản lý cấp trên
> Mitigate trước, điều tra sau. Nguyên nhân, log và báo cáo làm sau hoặc song song, không được trì hoãn việc giảm tác động.

## Lỗi xuất hiện ngay sau deploy, hành động thường hợp lý nhất là gì?
- [x] Rollback về bản trước
- [ ] Sửa tiến tới bằng một bản vá mới
- [ ] Khôi phục database về trước lúc deploy
- [ ] Tăng số instance để chia lỗi
> Cách nhanh nhất đưa hệ thống về trạng thái tốt. Vá mới chưa được kiểm, khôi phục database mất dữ liệu, thêm máy không sửa code lỗi.

## Postmortem không đổ lỗi nhằm mục đích gì?
- [x] Học và sửa hệ thống thay vì phạt người
- [ ] Để không ai phải chịu việc theo dõi
- [ ] Để biên bản viết nhanh và ngắn hơn
- [ ] Để khỏi phải đưa ra hành động sửa
> Người ta dám nói thật. Không đổ lỗi không có nghĩa là bỏ trách nhiệm theo dõi hay hành động sửa.

## RTO là gì?
- [x] Thời gian tối đa để khôi phục dịch vụ
- [ ] Lượng dữ liệu tối đa được phép mất
- [ ] Thời gian trung bình giữa hai sự cố
- [ ] Thời gian tới khi phát hiện sự cố
> Recovery Time Objective. Dữ liệu được mất là RPO, khoảng giữa hai sự cố là MTBF.

## Quy tắc backup 3-2-1 là gì?
- [x] 3 bản, 2 loại lưu trữ, 1 bản nơi khác
- [ ] 3 lần mỗi ngày, 2 nơi, giữ 1 tuần
- [ ] 3 replica, 2 region, 1 dump
- [ ] 3 người giữ, 2 khóa, 1 bản in
> Tránh mất cùng lúc. Ba con số nói về bản sao, loại lưu trữ và nơi khác, không phải tần suất, replica hay người giữ.

## Vì sao phải diễn tập restore?
- [x] Backup chưa khôi phục thử thì chưa chắc dùng được
- [ ] Để job sao lưu chạy nhanh hơn
- [ ] Để replica được đồng bộ lại đầy đủ với máy chính
- [ ] Để giảm dung lượng bản sao lưu
> Và để biết thời gian khôi phục thật. Diễn tập không làm sao lưu nhanh, nhỏ hay đồng bộ replica.

## Saturation đo điều gì?
- [x] Tài nguyên đang gần đầy tới đâu
- [ ] Tỉ lệ request trả lỗi
- [ ] Thời gian xử lý một request
- [ ] Số request mỗi giây
> Ví dụ pool kết nối đang dùng trên tối đa. Ba lựa chọn kia là lỗi, độ trễ và lưu lượng.

## Vì sao đặt ngưỡng cảnh báo dung lượng ở 70-80%?
- [x] Còn thời gian xử lý trước khi đầy
- [ ] Trên 80% phần cứng bắt đầu hỏng
- [ ] Vì nhà cung cấp khóa ghi từ 80%
- [ ] Để cảnh báo ít kêu nhất có thể
> Cảnh báo ở 100% là quá muộn. Không phải do phần cứng hay nhà cung cấp; là để có thời gian.

## Right-sizing nghĩa là gì?
- [x] Chọn cỡ tài nguyên khớp nhu cầu thật
- [ ] Chọn cỡ lớn nhất cho an toàn
- [ ] Giảm một nửa cỡ máy đang dùng
- [ ] Chuyển mọi tải sang serverless
> Dựa trên số đo sử dụng. Lớn nhất thì lãng phí, cắt nửa hay đổi serverless là quyết định không dựa số đo.

## Tag tài nguyên cloud giúp gì?
- [x] Biết dự án nào tốn bao nhiêu
- [ ] Tự giảm giá các tài nguyên đó
- [ ] Chặn việc tạo vượt ngân sách
- [ ] Tự xóa tài nguyên không dùng
> Phân bổ chi phí. Tag chỉ là nhãn, không tự giảm giá, chặn hay xóa.

## TTD trong diễn tập sự cố là gì?
- [x] Thời gian để phát hiện sự cố
- [ ] Thời gian để khôi phục xong dịch vụ
- [ ] Thời gian từ lúc kêu tới lúc có người nhận
- [ ] Tổng thời gian người dùng bị ảnh hưởng
> Time to detect. Khôi phục là TTR, nhận cảnh báo là TTA.

## Game day nhằm kiểm tra điều gì?
- [x] Runbook và con người, không chỉ hệ thống
- [ ] Sức chịu tải tối đa của toàn bộ hệ thống
- [ ] Chất lượng code qua độ phủ test
- [ ] Tốc độ triển khai một bản mới
> Chỗ không rõ trong runbook thì sửa. Tải, độ phủ test hay tốc độ triển khai có cách đo riêng.

## SLO còn nhiều ngân sách lỗi. Quyết định hợp lý?
- [x] Mạnh dạn phát hành thay đổi
- [ ] Siết SLO cao hơn để giữ thành tích
- [ ] Đóng băng phát hành để giữ ngân sách
- [ ] Bỏ canary cho phát hành nhanh
> Ngân sách là để tiêu có kiểm soát. Siết SLO hay đóng băng bỏ phí ngân sách; bỏ canary tăng rủi ro vô ích.

## Cảnh báo theo "dịch vụ xử lý ít hơn bình thường" bắt được loại lỗi nào mà tỉ lệ lỗi bỏ sót?
- [x] Request không tới được hệ thống
- [ ] Một phần request trả mã 500
- [ ] Một số request chậm hơn ngưỡng
- [ ] Request 4xx tăng do client gửi sai
> Không có request thì tỉ lệ lỗi vẫn 0. Lỗi, chậm hay 4xx đều cần request tới nơi nên tỉ lệ đã thấy được.

## Giữa sự cố, sếp hỏi nguyên nhân khi chưa rõ. Trả lời sao?
- [x] Nói điều đã biết, chưa biết và khi nào cập nhật
- [ ] Nêu giả thuyết khả dĩ nhất như kết luận
- [ ] Hẹn chỉ báo lại khi đã tìm ra đúng nguyên nhân gốc
- [ ] Gửi toàn bộ log để sếp tự xem
> Cập nhật trung thực và có nhịp. Đoán thành kết luận gây hiểu sai, im lặng làm người khác tự suy diễn, log thô không trả lời.

## RPO gần 0 và RTO vài phút. Riêng dump hằng đêm có đủ?
- [x] Không, cần lưu WAL liên tục và bản chờ
- [ ] Đủ nếu có thêm read replica
- [ ] Đủ nếu dump được diễn tập hằng tháng
- [ ] Không, cần dump mỗi giờ một lần là đủ
> Dump đêm cho RPO tới một ngày. Replica không giữ lịch sử, diễn tập hay dump mỗi giờ vẫn mất nhiều hơn gần 0.

## Dự báo đĩa theo đường thẳng nhưng người dùng tăng theo cấp số. Sai lệch?
- [x] Đĩa đầy sớm hơn dự báo
- [ ] Đĩa đầy muộn hơn dự báo
- [ ] Sai số đều về cả hai phía
- [ ] Chỉ sai ở đỉnh giờ cao điểm
> Tốc độ tăng cũng đang tăng. Đường thẳng đánh giá thấp mức dùng tương lai nên đĩa đầy trước hạn.

## Cắt chi phí bằng cách bỏ Multi-AZ của database production. Đổi lấy gì?
- [x] Mất khả năng tự chuyển khi một AZ hỏng
- [ ] Mất khả năng khôi phục theo thời điểm
- [ ] Mất sao lưu tự động hằng ngày
- [ ] Mất khả năng đọc từ replica
> Phải nói rõ rủi ro khi đề xuất. PITR, sao lưu tự động và read replica là các tính năng riêng, không mất theo Multi-AZ.

## Postmortem kết luận "lỗi do con người". Vì sao chưa đủ?
- [x] Chưa hỏi vì sao hệ thống cho phép lỗi đó
- [ ] Vì chưa nêu tên người thao tác
- [ ] Vì chưa đưa ra hình thức phạt để răn đe
- [ ] Vì lỗi con người không được ghi
> Sửa hệ thống mới ngăn tái diễn. Nêu tên hay phạt không thay đổi điều kiện đã cho lỗi xảy ra.

## Thời gian phát hiện 1 giờ, sửa 5 phút. Đầu tư nào đáng nhất?
- [x] Cảnh báo theo triệu chứng
- [ ] Tự động hóa bước sửa
- [ ] Thêm instance dự phòng
- [ ] Viết thêm unit test
> Phần lớn thời gian mất ở phát hiện. Sửa đã chỉ mất 5 phút, còn máy dự phòng hay test không rút ngắn 1 giờ phát hiện.

## Số nào cho phép mục tiêu 99,95% trong 30 ngày ngừng khoảng bao lâu?
- [ ] Khoảng 3 giờ
- [ ] Khoảng 4 phút
- [ ] Khoảng 43 phút
- [x] Khoảng 22 phút
> 43.200 phút × 0,05%.

## Cảnh báo nhiều giả khiến đội?
- [x] Bỏ qua cả cảnh báo thật
- [ ] Giảm được tỉ lệ lỗi
- [ ] Phản ứng nhanh hơn trước
- [ ] Viết ít runbook đi
> Alert fatigue.

## Ai ghi chép và cập nhật trong sự cố lớn giúp gì?
- [ ] Thay thế được cho postmortem
- [ ] Giảm số người cần được thông báo
- [x] Người sửa được tập trung vào việc sửa
- [ ] Tự động tìm ra được nguyên nhân gốc của sự cố
> Phân vai tránh chồng chéo.

## Dữ liệu bị xóa nhầm lúc 10:00, PITR về đâu?
- [ ] Đầu ngày hôm đó
- [x] Ngay trước 10:00
- [ ] Đúng 10:00
- [ ] Bản mới nhất
> Về trước thời điểm thao tác sai, rồi lấy lại phần thiếu.

## Tăng tải tới khi vỡ trên staging để làm gì?
- [ ] Chứng minh hệ thống không còn lỗi
- [x] Biết giới hạn và cách nó hỏng
- [ ] Giảm chi phí hằng tháng
- [ ] Thay cho giám sát production
> Số đó làm cơ sở cho kế hoạch dung lượng.

## Right-sizing dựa trên gì?
- [ ] Cấu hình mặc định của nhà cung cấp
- [x] Số đo sử dụng trong thời gian đủ dài
- [ ] Cảm giác của người quản trị về từng máy
- [ ] Giá rẻ nhất trong bảng giá
> Phải thấy cả giờ cao điểm.

## Hành động sau postmortem cần gì để không bị quên?
- [x] Người phụ trách và thời hạn
- [ ] Thêm một dashboard mới
- [ ] Một cuộc họp nhắc lại việc đó mỗi ngày
- [ ] Tên người đã gây ra lỗi
> Không có chủ thì không ai làm.

## Health check và cảnh báo người dùng khác nhau vì?
- [ ] Cảnh báo không đo được mã 5xx
- [x] Task khỏe vẫn có thể trả kết quả sai
- [ ] Health check chỉ chạy lúc deploy
- [ ] Health check luôn chậm hơn người dùng
> Cần đo cả kết quả người dùng nhận.
