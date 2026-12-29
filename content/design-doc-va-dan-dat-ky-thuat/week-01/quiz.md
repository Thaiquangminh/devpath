---
title: Test tuần 1: Từ yêu cầu mơ hồ tới kế hoạch rõ
---

## Khách yêu cầu thêm nút xuất Excel, câu hỏi nào hữu ích nhất?
- [x] Anh sẽ làm gì với file đó?
- [ ] Anh cần những cột nào trong file?
- [ ] Anh cần xuất theo ngày hay tháng?
- [ ] File tối đa khoảng bao nhiêu dòng?
> Yêu cầu thường là một giải pháp trá hình. Hỏi cột hay số dòng là đã chấp nhận file Excel là lời giải.

## Mục nào của bản tóm tắt giúp tránh phạm vi phình to nhất?
- [x] Những gì cố ý không làm
- [ ] Mục tiêu và chỉ số thành công
- [ ] Lịch giao hàng theo từng mốc
- [ ] Các bên liên quan và vai trò
> Không viết ra thì mỗi người tự tưởng tượng một phạm vi. Mục tiêu rõ vẫn để ngỏ những việc “tiện thể làm luôn”.

## Phần các phương án khác trong design doc nên thế nào?
- [x] Trình bày phương án thật ở thế mạnh nhất và lý do không chọn
- [ ] Liệt kê càng nhiều phương án càng tốt, mỗi cái một dòng
- [ ] Trình bày điểm yếu của từng phương án để thấy đề xuất tốt
- [ ] Để trống tới khi người review hỏi tới phương án cụ thể
> Nó cho thấy bạn đã cân nhắc thật. Chỉ nêu điểm yếu thì người đọc không biết bạn có hiểu phương án đó không.

## Bất đồng về dữ kiện nên giải quyết bằng cách nào?
- [x] Đo hoặc tìm dữ liệu
- [ ] Tìm phương án dung hòa
- [ ] Người chịu trách nhiệm quyết
- [ ] Biểu quyết trong đội
> Bất đồng về ưu tiên mới cần người chịu trách nhiệm quyết. Người chịu trách nhiệm quyết là cách dành cho bất đồng về ưu tiên.

## Cắt dọc công việc nghĩa là gì?
- [x] Mỗi phần chạy được từ đầu tới cuối cho người dùng
- [ ] Mỗi phần là một tầng hoàn chỉnh, xong tầng này mới tới tầng kia
- [ ] Mỗi phần do một người làm trọn để không phải chờ nhau
- [ ] Mỗi phần có độ lớn bằng nhau để dễ xếp vào từng sprint
> Nhờ vậy sớm biết mình có đi đúng hướng không. Xong từng tầng là cắt ngang: tới tầng cuối người dùng mới có thứ để thử.

## Bị ép giảm ước lượng thì nên làm gì?
- [x] Thương lượng phạm vi
- [ ] Thêm người vào đội
- [ ] Đề nghị làm thêm giờ
- [ ] Giữ nguyên và từ chối
> Con số không đổi, nội dung giao thì có thể đổi. Từ chối thẳng thì đúng con số nhưng không cho người kia lựa chọn nào.

## Góp ý nào có ích nhất khi review?
- [x] Nêu vấn đề, lý do, gợi ý và mức độ bắt buộc
- [ ] Nêu đoạn mã sửa sẵn để người viết chép vào cho nhanh
- [ ] Nêu mọi điểm chưa hoàn hảo để mã đạt chất lượng cao
- [ ] Nêu nhận xét chung về PR và để người viết tự tìm chỗ
> Định dạng để công cụ lo. Nêu mọi điểm làm chìm góp ý quan trọng.

## Biết chắc sẽ trễ hạn thì nên báo khi nào?
- [x] Ngay hôm đó, kèm phương án
- [ ] Khi đã thử hết cách mà vẫn không kịp
- [ ] Ở buổi họp tiến độ định kỳ tiếp theo
- [ ] Khi đã biết chính xác trễ bao nhiêu ngày
> Nói sớm thì người khác còn kịp xoay xở. Chờ biết chính xác thì đã mất phần thời gian quý nhất để đổi kế hoạch.

## Yêu cầu: “làm chatbot hỗ trợ”. Hỏi ra 70% câu hỏi là quên mật khẩu. Đề xuất nào nên xét trước?
- [x] Làm luồng đặt lại mật khẩu dễ thấy hơn
- [ ] Làm chatbot riêng cho câu hỏi về mật khẩu
- [ ] Viết trang hỏi đáp có mục quên mật khẩu
- [ ] Cho chatbot tự đặt lại mật khẩu giúp khách
> Giải vấn đề thật bằng cách rẻ nhất. Chatbot chuyên mật khẩu vẫn để khách kẹt rồi mới giúp.

## Design doc ghi “hệ thống cần nhanh và ổn định”. Góp ý đúng nhất?
- [x] Thay bằng ngưỡng đo được và cách đo
- [ ] Liệt kê công nghệ giúp hệ thống nhanh và ổn định
- [ ] Nói rõ nhanh và ổn định hơn hệ thống hiện tại
- [ ] Tách thành hai yêu cầu riêng, mỗi yêu cầu một dòng
> Không có số thì không biết đã đạt chưa. “Hơn hiện tại” vẫn chưa nói hơn bao nhiêu và đo bằng gì.

## Kế hoạch chuyển dữ liệu không có đường quay lui. Vì sao phải bổ sung?
- [x] Lỗi giữa chừng sẽ không có lối thoát
- [ ] Kế hoạch sẽ mất nhiều thời gian hơn dự kiến
- [ ] Không thể chạy thử trên môi trường kiểm thử
- [ ] Không biết ai chịu trách nhiệm từng bước
> Triển khai và quay lui là một phần của thiết kế. Vẫn chạy thử được mà không có đường lui; nguy hiểm nằm ở lúc chạy thật.

## Một quyết định nhỏ nhưng người sau dễ hỏi “vì sao”. Ghi lại bằng gì?
- [x] Một ADR ngắn trong kho mã
- [ ] Design doc đầy đủ để cả đội cùng review
- [ ] Chú thích dài ở đầu file mã liên quan
- [ ] Biên bản họp lưu trong thư mục chung
> ADR sống cùng mã và nói lý do. Chú thích gắn với một file, dễ mất khi mã bị chuyển hoặc viết lại.

## Kế hoạch 8 tuần mà tuần 7 mới ghép được hai đầu. Sửa thế nào?
- [x] Ghép một luồng tối giản ngay tuần đầu
- [ ] Chốt kỹ hợp đồng API từ đầu rồi ghép ở tuần 7
- [ ] Đẩy việc ghép lên tuần 6 để có thêm tuần sửa
- [ ] Giao một người chuyên lo việc ghép ở tuần 7
> Tích hợp sớm làm rủi ro lộ sớm. Hợp đồng API giảm lệch nhưng chỉ chạy thật mới lộ chỗ hiểu khác nhau.

## Ước lượng “5 ngày” bị hiểu là cam kết. Lẽ ra nên nói thế nào?
- [x] Khoảng 4 đến 8 ngày, kèm điều kiện
- [ ] Khoảng 5 ngày, có thể thay đổi
- [ ] Nhiều nhất 10 ngày, chắc chắn xong
- [ ] 5 ngày làm việc, chưa tính review
> Phân biệt ước lượng với cam kết. “Có thể thay đổi” không cho biết thay đổi bao nhiêu và vì điều gì.

## Việc nào hợp làm spike?
- [x] Xem thư viện có đọc được file 2 GB không
- [ ] Viết bản đầu của màn hình nhập file để dùng thật
- [ ] Tối ưu truy vấn đã biết là thiếu chỉ mục nào
- [ ] Dựng khung dự án mới theo mẫu có sẵn của đội
> Spike trả lời một câu hỏi chưa biết. Bản đầu để dùng thật là sản phẩm, không phải phép thử rồi bỏ.

## PR có kiểm thử nhưng xóa dòng sửa lỗi đi kiểm thử vẫn xanh. Góp ý?
- [x] **Chặn**: kiểm thử chưa bắt được lỗi
- [ ] **Nên sửa**: thêm nhiều ca kiểm thử nữa
- [ ] **Vặt**: kiểm thử nên đặt tên rõ hơn
- [ ] Duyệt, vì mã sửa đúng và kiểm thử xanh
> Kiểm thử phải đỏ khi mã sai. Thêm ca mà vẫn không kiểm đúng hành vi thì lỗi quay lại vẫn không ai biết.

## Người review muốn đổi hết theo phong cách cá nhân. Nên gắn nhãn nào cho các góp ý đó?
- [x] **Vặt**
- [ ] **Nên sửa**
- [ ] **Hỏi**
- [ ] **Chặn**
> Sở thích không được chặn merge. “Nên sửa” dành cho vấn đề có lý do kỹ thuật; “Hỏi” dành cho chỗ chưa hiểu.

## Bạn được hỏi review mã trong lĩnh vực mình không rành. Làm gì?
- [x] Nói rõ phần đã xem và mời thêm người
- [ ] Duyệt và ghi rằng mã đọc thấy ổn
- [ ] Từ chối để người khác review thay hẳn
- [ ] Học kỹ lĩnh vực đó rồi mới trả lời
> Trung thực về phạm vi review. Ghi “thấy ổn” khiến người khác tưởng phần chuyên môn đã được soát.

## Thiết kế cần sự đồng ý của đội hạ tầng mà họ chưa đọc. Nên làm gì?
- [x] Gửi sớm, nói rõ cần góp ý gì và hạn
- [ ] Nhờ quản lý của họ nhắc họ đọc tài liệu
- [ ] Ghi “không phản hồi là đồng ý” rồi làm tiếp
- [ ] Mời họ họp để trình bày lại từ đầu
> Yêu cầu cụ thể dễ được phản hồi. Im lặng không thay được sự đồng ý khi họ là bên phải vận hành.

## Sau hai tuần, dữ liệu cho thấy giả định chính sai. Làm gì với tài liệu và kế hoạch?
- [x] Báo ngay, cập nhật và chọn lại hướng
- [ ] Làm nốt mốc hiện tại rồi mới xem lại
- [ ] Sửa kế hoạch, giữ tài liệu làm bản gốc
- [ ] Tìm thêm dữ liệu ủng hộ giả định cũ
> Tài liệu phục vụ quyết định đúng, không phải ngược lại. Để tài liệu cũ nguyên thì người đọc sau vẫn tin vào giả định sai.

## "Khách doanh nghiệp cần phân quyền chi tiết." Bạn hỏi lần gần nhất gặp chuyện gì, họ kể một nhân viên lỡ xóa đơn. Nên xét gì trước?
- [x] Cho khôi phục đơn đã xóa hoặc hỏi lại trước khi xóa
- [ ] Xây hệ thống phân quyền theo từng nút trên màn hình
- [ ] Đào tạo lại nhân viên của khách về cách dùng hệ thống
- [ ] Bỏ hẳn chức năng xóa đơn ra khỏi hệ thống của khách
> Phân quyền là giải pháp họ nghĩ ra cho nỗi đau "mất đơn". Khôi phục được thì nỗi đau hết với chi phí nhỏ hơn nhiều.

## Design doc nêu rủi ro "có thể chậm". Bản viết nào giúp người duyệt quyết được?
- [x] Truy vấn danh sách ước 400 ms ở 5 triệu dòng, đo trước ngày 12
- [ ] Hiệu năng là ưu tiên hàng đầu và sẽ luôn được theo dõi kỹ
- [ ] Có thể chậm nhưng đội có nhiều kinh nghiệm tối ưu truy vấn
- [ ] Sẽ dùng cache ở mọi nơi nên không cần lo về hiệu năng nữa
> Con số, điều kiện và ngày đo cho phép người duyệt đồng ý có điều kiện. Ba câu còn lại không ai phản biện được.

## Cộng cột "khả năng nhất" của 4 việc được 11 ngày, trung bình ba điểm lại là 13. Vì sao lệch?
- [x] Đuôi bi quan dài hơn đuôi lạc quan
- [ ] Công thức ba điểm luôn cộng thêm 2 ngày
- [ ] Các việc phụ thuộc nhau nên phải cộng thêm
- [ ] Cột khả năng nhất đã trừ đi thời gian họp
> Việc có thể trễ rất nhiều nhưng chỉ sớm được chút ít. Hứa theo "khả năng nhất" là hứa thấp hơn kỳ vọng.

## Nhận góp ý "race condition" cho đoạn `if (user == null) Add(...)`. Bổ sung nào giúp người mới nhất?
- [x] Tả hai request cùng thấy null, gợi ý unique index
- [ ] Gửi đường dẫn tới một bài viết dài về đồng thời
- [ ] Viết luôn đoạn mã đã sửa rồi yêu cầu chép lại
- [ ] Thêm nhãn "Chặn" để họ biết là phải sửa ngay
> Nói rõ chuỗi sự việc và hướng sửa thì lần sau họ tự thấy. Mã chép sẵn chỉ chữa được lần này.

## ADR số 5 chọn RabbitMQ, nay đội đổi sang Kafka. Xử lý tài liệu thế nào?
- [x] Viết ADR mới, ghi ở ADR 5 là đã bị thay thế
- [ ] Sửa nội dung ADR 5 thành Kafka cho khỏi nhầm lẫn
- [ ] Xóa ADR 5 vì quyết định trong đó không còn đúng
- [ ] Giữ nguyên ADR 5 và thông báo miệng cho cả đội
> Lý do cũ vẫn có giá trị: nó cho biết điều kiện nào đã thay đổi. Sửa đè là mất lịch sử suy nghĩ.

## Trong bốn tuần làm lát dọc, dự án bị cắt sau tuần 2. Dấu hiệu nào cho thấy đã chia lát đúng?
- [x] Phần đã xong vẫn có người dùng và có ích
- [ ] Cơ sở dữ liệu đã thiết kế đủ cho cả 4 tuần
- [ ] API đã viết xong, chỉ còn thiếu giao diện
- [ ] Tài liệu thiết kế đã được mọi người duyệt
> Đó là phép thử của lát dọc: dừng ở đâu cũng còn giá trị. Ba lựa chọn kia là tầng ngang đang dở.

## Đối tác hứa có môi trường thử "đầu tháng". Đưa vào ước lượng thế nào?
- [x] 3 đến 5 tuần, nếu có môi trường thử trước ngày 10
- [ ] 3 tuần, vì đối tác đã hứa nên có thể tin chắc được
- [ ] 5 tuần, không nói lý do để tránh làm mất lòng đối tác
- [ ] Không đưa ước lượng cho tới khi có môi trường thử thật
> Khoảng kèm điều kiện cho người nghe biết phải theo dõi điều gì, và khi điều kiện vỡ thì việc cập nhật là hiển nhiên.

## PR do AI sinh có gọi thư viện `FastJsonX` mà bạn chưa nghe tên. Bước đầu tiên?
- [x] Kiểm tra thư viện có thật, ai phát hành, còn bảo trì không
- [ ] Cài thử rồi chạy, build được thì xem như thư viện ổn
- [ ] Duyệt luôn, vì công cụ AI chỉ gợi ý thư viện phổ biến
- [ ] Yêu cầu AI giải thích vì sao đã chọn thư viện này
> AI có thể bịa tên gói, và kẻ xấu có thể đăng ký đúng tên đó. Cài thử là đã cho mã lạ chạy trên máy mình.
