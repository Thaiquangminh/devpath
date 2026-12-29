---
title: Test tuần 8: IaC, CI/CD và kiến trúc
---

## Lợi ích lớn nhất của hạ tầng bằng mã là gì?
- [x] Lặp lại được, có lịch sử và review như mã
- [ ] Chạy nhanh hơn thao tác tay và không cần quyền IAM
- [ ] Không còn cần theo dõi chi phí tài nguyên
- [ ] Tài nguyên không thể bị ai sửa tay trên console
> IaC cho môi trường giống nhau, có version và quy trình review. Vẫn sửa tay được, và khi đó mã với thực tế bị lệch.

## Vì sao nên đọc change set trước khi áp dụng thay đổi CloudFormation?
- [x] Để biết tài nguyên nào bị thay thế (xóa và tạo lại)
- [ ] Để biết cập nhật sẽ tốn bao nhiêu tiền mỗi tháng
- [ ] Để biết tài nguyên nào đã bị ai đó sửa tay
- [ ] Để kiểm tra template có đúng cú pháp hay không
> Một số thuộc tính đổi gây replacement, có thể mất dữ liệu. Sửa tay thì xem bằng drift detection.

## State của Terraform nên được lưu ở đâu cho đội?
- [x] Backend từ xa (ví dụ S3 có khóa), mã hóa, không commit vào Git
- [ ] Trong kho Git riêng tư, mã hóa, mỗi người một nhánh
- [ ] Trên máy của người phụ trách, sao lưu hằng ngày lên S3
- [ ] Trong artifact của pipeline, tải về trước mỗi lần chạy
> State chứa thông tin nhạy cảm và phải dùng chung có khóa. Git và artifact đều không có khóa, hai lần chạy cùng lúc là ghi đè nhau.

## Ưu điểm chính của OIDC so với access key trong secrets của CI?
- [x] Token ngắn hạn theo từng lần chạy, giới hạn theo repo và nhánh, không có khóa dài hạn
- [ ] Token dài hạn được mã hóa sẵn trong kho, tự xoay mỗi tháng, chỉ admin đọc
- [ ] Token không cần IAM role, chỉ cần tài khoản GitHub thuộc đúng tổ chức
- [ ] Token dùng chung cho mọi repo nên chỉ phải cấu hình một lần duy nhất
> Không có bí mật tĩnh để lộ, và trust policy giới hạn được nguồn. OIDC vẫn cần role; chính trust policy của role quyết định repo nào được vào.

## Vì sao phải giới hạn iam:PassRole trong role triển khai?
- [x] Tránh pipeline gán một role mạnh hơn cho dịch vụ để leo thang đặc quyền
- [ ] Tránh pipeline tạo quá nhiều role trong tài khoản và vượt hạn mức
- [ ] Tránh pipeline đọc được bí mật của ứng dụng lúc đang triển khai
- [ ] Tránh người dùng khác assume được role triển khai từ tài khoản ngoài
> PassRole cho phép trao role cho dịch vụ; cần giới hạn đúng role. Ai assume được role là do trust policy, không phải `iam:PassRole`.

## Sẵn sàng của ba thành phần nối tiếp 99,95%, 99,95% và 99,99% xấp xỉ bao nhiêu?
- [x] Khoảng 99,89%
- [ ] Khoảng 99,95%
- [ ] Khoảng 99,96%
- [ ] Khoảng 99,99%
> Nhân các xác suất: thấp hơn từng thành phần. Lấy số nhỏ nhất hay lấy trung bình đều cho kết quả lạc quan hơn thực tế.

## Chiến lược DR nào giữ dữ liệu luôn sao chép và hệ thống tối thiểu đang chạy, còn lại bật khi có sự cố?
- [x] Pilot Light
- [ ] Backup & Restore
- [ ] Warm Standby
- [ ] Active/active
> Pilot Light giữ lõi (như CSDL) chạy, các phần còn lại dựng khi cần. Warm Standby đã có đủ các tầng chạy ở quy mô nhỏ, nhận tải được ngay.

## Trước khi mua Savings Plans nên làm gì?
- [x] Đo tải nền ổn định trong nhiều tuần rồi mới cam kết
- [ ] Mua đủ cho đỉnh tải rồi giảm dần khi hết hạn
- [ ] Chọn kỳ hạn ba năm để được giảm nhiều nhất
- [ ] Chờ hết năm đầu tiên để có đủ số liệu cả bốn mùa
> Cam kết sai quy mô gây lãng phí; dựa vào tải thật đã đo. Vài tuần là đủ thấy tải nền; chờ cả năm là trả giá gốc cả năm.

## Dựng lại hạ tầng ở Region khác trong một giờ cần gì?
- [x] Hạ tầng viết bằng mã
- [ ] Snapshot của từng máy
- [ ] Tài liệu từng bước có ảnh
- [ ] AMI chép sang Region đó
> Mã chạy lại được. AMI và snapshot lo phần máy, còn mạng, IAM, load balancer thì không.

## CloudFormation cập nhật lỗi. Mặc định xảy ra gì?
- [x] Rollback về trạng thái trước
- [ ] Dừng lại, giữ phần đã đổi
- [ ] Xóa cả stack
- [ ] Thử lại cho tới khi được
> Tự quay lại. Muốn giữ phần đã đổi để gỡ lỗi thì phải tắt rollback.

## State Terraform chứa mật khẩu. Bảo vệ?
- [x] Mã hóa state
- [ ] Commit vào kho riêng tư
- [ ] Đánh dấu biến là `sensitive`
- [ ] Xóa state sau mỗi lần chạy
> State là dữ liệu nhạy cảm. `sensitive` chỉ ẩn khi in ra màn hình, trong state vẫn là chữ rõ.

## Role của pipeline nên có quyền gì?
- [x] Chỉ đúng việc triển khai
- [ ] Quản trị, có MFA
- [ ] Giống role của ứng dụng
- [ ] Mọi quyền trừ IAM
> Giảm thiệt hại khi bị chiếm. Mọi quyền trừ IAM vẫn đủ để xóa database.

## Image đã test ở staging, lên production thế nào?
- [x] Cùng digest đó
- [ ] Build lại từ cùng commit
- [ ] Build lại với cấu hình production
- [ ] Kéo tag `staging` mới nhất
> Build một lần. Build lại từ cùng commit vẫn có thể ra thư viện hoặc image nền khác.

## Test khói sau deploy nên kiểm gì?
- [x] Phiên bản và đường chính
- [ ] Trang chủ trả 200
- [ ] Toàn bộ ca kiểm thử hồi quy
- [ ] CPU của task mới
> Bản cũ cũng trả 200. Hồi quy đầy đủ thì chạy trước khi triển khai, test khói chỉ cần nhanh.

## Sáu trụ cột Well-Architected gồm cái nào?
- [x] Độ tin cậy
- [ ] Khả năng mở rộng
- [ ] Tính tương thích
- [ ] Trải nghiệm người dùng
> Reliability là một trụ cột. Mở rộng là một chủ đề nằm trong các trụ cột, không phải tên trụ cột.

## Diễn tập mất một AZ để làm gì?
- [x] Thử thiết kế
- [ ] Đo chi phí chạy hai AZ
- [ ] Kiểm tra bản sao lưu
- [ ] Báo cho AWS về quota
> Chưa thử thì chưa biết. Mất một AZ thì không cần khôi phục từ bản sao lưu, hệ thống phải tự sống.

## Pilot light khác warm standby ở đâu?
- [x] Chỉ lõi dữ liệu chạy sẵn
- [ ] Mọi tầng chạy sẵn, thu nhỏ
- [ ] Không có gì chạy sẵn
- [ ] Hai nơi cùng phục vụ
> Tính toán bật lên khi cần. Mọi tầng chạy sẵn ở quy mô nhỏ chính là warm standby.

## Tài nguyên thử nghiệm bị quên cả tháng. Phòng ngừa?
- [x] Tag, Budget và xóa stack
- [ ] Dùng loại máy nhỏ nhất
- [ ] Mua Savings Plans
- [ ] Xem hóa đơn vào cuối năm
> Xóa cả cụm một lần. Máy nhỏ mà quên thì vẫn tính tiền, kèm cả NAT, đĩa và load balancer.

## Chi phí tăng đột ngột, muốn được báo tự động. Dùng?
- [x] Anomaly Detection
- [ ] Cost Explorer
- [ ] Budget theo năm
- [ ] Compute Optimizer
> Phát hiện bất thường chi phí. Cost Explorer phải tự mở ra xem; Budget năm thì báo quá muộn.

## Bốn API mỗi trang, 115 trang/giây lúc đỉnh. API chịu khoảng?
- [x] 460
- [ ] 115
- [ ] 29
- [ ] 920
> 115 × 4. 29 là chia cho 4 thay vì nhân.

## Hạ tầng bằng mã nhưng vẫn sửa tay khi gấp. Sau đó nên?
- [x] Đưa thay đổi về code
- [ ] Xóa code cho khớp thực tế
- [ ] Bỏ qua vì đã chạy được
- [ ] Tắt drift detection
> Nếu không, lần deploy sau ghi đè.

## Một stack khổng lồ chứa mọi thứ. Nhược điểm chính?
- [x] Một lỗi ảnh hưởng phạm vi rộng
- [ ] Không đặt được tag cho tài nguyên bên trong
- [ ] Không dùng được IAM
- [ ] Không rollback được gì
> Tách theo vòng đời.

## Rollback ứng dụng nhanh nhất khi image gắn tag theo commit?
- [x] Triển khai lại bản trước
- [ ] Build lại từ mã cũ
- [ ] Sửa trong container
- [ ] Khôi phục database
> Image cũ còn nguyên trong registry.

## RPO gần 0 thì sao lưu mỗi giờ có đủ?
- [x] Không, cần sao chép liên tục
- [ ] Có, miễn là việc khôi phục đủ nhanh
- [ ] Có, nếu mã hóa
- [ ] Không liên quan tới RPO
> Mất tối đa bằng khoảng cách giữa hai lần.

## Vì sao yêu cầu phi chức năng cần con số?
- [x] Để kiểm được thiết kế có đạt
- [ ] Để tài liệu thiết kế dài và đầy đủ hơn
- [ ] Để chọn dịch vụ mới nhất
- [ ] Để khỏi phải đo
> "Nhanh" không kiểm được.

## Môi trường dev chạy 24/7 nhưng dùng 8 giờ ngày làm việc. Cơ hội?
- [x] Lên lịch tắt ngoài giờ
- [ ] Mua cam kết 3 năm
- [ ] Chuyển sang lớp máy lớn hơn
- [ ] Thêm một AZ
> Phần lớn giờ trả tiền là giờ rảnh.

## Muốn biết đội nào tốn tiền nhất. Cần gì trước?
- [x] Tag nhất quán đã kích hoạt
- [ ] Một Region riêng mỗi người
- [ ] Tắt Cost Explorer
- [ ] Một VPC duy nhất
> Không gắn tag thì không tách được.

## Đa AZ bảo vệ khỏi gì và không khỏi gì?
- [x] Mất một AZ, không phải xóa nhầm
- [ ] Xóa nhầm, không phải mất AZ
- [ ] Mất Region, không phải mất máy
- [ ] Mọi loại sự cố
> Sẵn sàng khác với sao lưu.
