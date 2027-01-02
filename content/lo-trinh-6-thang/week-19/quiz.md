---
title: Test tuần 19: System design case 1: dịch vụ ảnh
---

## Ảnh nên lưu ở đâu?
- [x] Object storage, DB giữ metadata
- [ ] Cột `bytea` trong bảng chính của database
- [ ] Ổ đĩa cục bộ của máy chạy API
- [ ] Redis, database giữ đường dẫn
> Rẻ và mở rộng tốt. `bytea` làm database phình, đĩa máy API không chia sẻ được, Redis tốn RAM.

## Tạo thumbnail nên chạy thế nào?
- [x] Bất đồng bộ bằng worker
- [ ] Đồng bộ ngay trong request tải lên
- [ ] Trong trình duyệt của người xem
- [ ] Lúc người dùng đầu tiên mở trang
> Upload trả nhanh. Làm đồng bộ hay đợi người xem đầu tiên làm họ phải chờ; trình duyệt người xem không nên là nơi xử lý.

## CDN giúp gì?
- [x] Phục vụ file từ điểm gần người dùng
- [ ] Nén và đổi cỡ ảnh khi tải lên
- [ ] Kiểm quyền từng người trước khi phát
- [ ] Sao lưu file sang region khác
> Giảm độ trễ và tải origin. Nén, kiểm quyền chi tiết và sao lưu không phải việc chính của CDN.

## Trạng thái ảnh đang xử lý nên lưu thế nào?
- [x] Cột status: pending, ready, failed
- [ ] Suy ra từ việc file đã tồn tại chưa
- [ ] Một cột `is_uploaded` kiểu đúng sai
- [ ] Chỉ giữ trong bộ nhớ của worker
> Client biết khi nào hiển thị. File tồn tại chưa nói là đã xử lý, cờ đúng sai thiếu trạng thái lỗi, bộ nhớ worker thì mất.

## Kiểm tra file upload nên dựa vào?
- [x] Nội dung thật, kích thước, loại cho phép
- [ ] Đuôi file do người dùng đặt
- [ ] Header `Content-Type` do phía client gửi lên
- [ ] Tên file và ngày tạo trên máy
> Phần mở rộng dễ giả. Đuôi, header và tên file đều do người gửi chọn.

## Key object nên đặt thế nào?
- [x] Server sinh, không trùng
- [ ] Dùng tên file người dùng đặt
- [ ] Client tự chọn theo ý họ
- [ ] Theo email kèm ngày tải
> Tránh ghi đè và đoán đường dẫn. Tên từ client hay email dễ đụng, đoán được và lộ thông tin.

## Worker lỗi giữa chừng thì?
- [x] Message được giao lại và xử lý idempotent
- [ ] Message mất vì đã được lấy ra
- [ ] Worker tự sửa trong bộ nhớ rồi đi tiếp
- [ ] Toàn bộ hàng đợi dừng tới khi sửa
> Kèm DLQ cho lỗi lặp. Tin chưa ack không mất; bộ nhớ worker mất theo tiến trình và hàng đợi không dừng.

## Cho xem ảnh riêng tư bằng cách nào?
- [x] URL ký có thời hạn sau khi kiểm tra quyền
- [ ] URL công khai nhưng khó đoán
- [ ] Kiểm quyền bằng JavaScript phía trình duyệt
- [ ] Đặt ảnh sau một đường dẫn bí mật cố định
> Tên khó đoán không phải phân quyền. Tên khó đoán, đường dẫn bí mật hay kiểm ở trình duyệt đều không ngăn được người có link.

## Bước mở đầu của bài thiết kế dịch vụ ảnh là gì?
- [x] Làm rõ yêu cầu và phạm vi
- [ ] Vẽ sơ đồ các service sẽ triển khai
- [ ] Chọn database và hàng đợi sẽ dùng
- [ ] Ước lượng số máy chủ cần thuê
> Phạm vi rõ thì thiết kế mới đúng. Sơ đồ, công nghệ và số máy phụ thuộc vào yêu cầu.

## Vì sao nên ghi "ngoài phạm vi" như video hay chỉnh sửa ảnh?
- [x] Giữ đợt đầu gọn và thống nhất kỳ vọng
- [ ] Để khỏi phải viết vào tài liệu
- [ ] Vì những thứ đó không làm được trên S3
- [ ] Để tránh bị hỏi khi trình bày
> Tránh ôm đồm. Không phải vì không làm được hay để né câu hỏi; vẫn nên ghi vào tài liệu.

## Upload session nên có trạng thái ban đầu là gì?
- [x] pending
- [ ] ready
- [ ] processing
- [ ] uploaded
> Tạo bản ghi pending khi xin URL. `uploaded`, `processing`, `ready` đều khẳng định file đã lên trong khi chưa.

## Index nào phục vụ truy vấn "ảnh của một mèo, mới nhất trước"?
- [x] (cat_id, created_at)
- [ ] (created_at, cat_id)
- [ ] (id, created_at)
- [ ] (created_at)
> Lọc theo cat_id rồi đã sẵn thứ tự thời gian. Cột lọc bằng phải đứng trước; ba index kia không đưa thẳng tới ảnh của một mèo.

## Vì sao lưu ảnh ở S3 thay vì trong database?
- [x] Bền, rẻ, mở rộng tốt cho file lớn
- [ ] Vì database không lưu được dữ liệu nhị phân
- [ ] Vì S3 cho transaction cùng metadata
- [ ] Vì truy vấn theo nội dung ảnh nhanh hơn
> DB chỉ giữ metadata. Database lưu được nhị phân, S3 không có transaction chung và không tìm theo nội dung ảnh.

## CDN giúp gì cho dịch vụ ảnh?
- [x] Phục vụ gần người dùng, giảm tải origin
- [ ] Kiểm quyền chi tiết thay cho API
- [ ] Tạo thumbnail ngay khi có yêu cầu đầu
- [ ] Sao lưu ảnh gốc phòng khi S3 lỗi
> Ảnh đọc nhiều rất hợp cache ở biên. CDN không thay API phân quyền, không tự tạo thumbnail nếu không cấu hình thêm và không phải sao lưu.

## Ảnh riêng tư qua CDN nên bảo vệ bằng gì?
- [x] Signed URL hoặc signed cookie có hạn
- [ ] Object key dài và ngẫu nhiên
- [ ] Kiểm header `Referer` của request
- [ ] Chặn ở phía giao diện người dùng
> Link hết hạn thì không chia sẻ mãi được. Key dài không hết hạn, `Referer` giả được, chặn ở giao diện bị đi vòng.

## Vì sao không đặt email người dùng trong object key?
- [x] Key dễ lộ qua URL và log
- [ ] Email chứa ký tự S3 không chấp nhận
- [ ] Key dài làm truy vấn chậm hẳn
- [ ] S3 cần key bắt đầu bằng số
> Không đưa thông tin nhạy cảm vào key. S3 nhận được các ký tự trong email và không đòi bắt đầu bằng số.

## Worker thumbnail nhận việc theo luồng nào là hợp lý?
- [x] S3 event tới SQS rồi worker
- [ ] Worker quét cả bucket mỗi giây
- [ ] API xử lý luôn khi nhận `complete`
- [ ] Client gọi thẳng vào worker
> Queue cho retry và chịu đỉnh tải. Quét bucket tốn kém, xử lý trong request làm chậm, client gọi worker thì không có retry.

## Làm sao để xử lý trùng sự kiện upload vô hại?
- [x] Ghi đè cùng key, cập nhật trạng thái có điều kiện
- [ ] Tạo key mới cho mỗi lần xử lý
- [ ] Xóa bản ghi cũ rồi chèn lại từ đầu mỗi khi nhận sự kiện
- [ ] Chỉ tin queue giao đúng một lần
> Đó là idempotent. Key mới mỗi lần sinh rác, xóa rồi chèn làm mất dữ liệu, queue không bảo đảm giao một lần.

## Ảnh hỏng làm worker lỗi lặp lại (poison message) thì xử lý sao?
- [x] Đưa vào DLQ sau số lần thử giới hạn
- [ ] Thử lại mãi cho tới khi thành công
- [ ] Xóa luôn message ngay lần lỗi đầu
- [ ] Tăng visibility timeout lên thật lớn
> Và đặt trạng thái failed. Thử mãi kẹt worker, xóa ngay mất cơ hội xem lại, tăng timeout không sửa được ảnh.

## Vì sao giới hạn kích thước ảnh và thời gian xử lý trong worker?
- [x] Để ảnh độc không làm cạn RAM hay treo worker
- [ ] Để thumbnail có chất lượng đều nhau
- [ ] Để giảm phí request của S3
- [ ] Vì S3 không lưu được những ảnh có kích thước quá lớn
> Ảnh nén nhỏ có thể giải ra cực lớn. Mục đích là bảo vệ tài nguyên, không phải chất lượng hay phí request.

## Băng thông tải ảnh ước lượng thế nào?
- [x] QPS đọc nhân kích thước ảnh trả về
- [ ] QPS ghi nhân số ảnh đang lưu
- [ ] Tổng dung lượng chia cho số ngày
- [ ] Số người dùng nhân cỡ ảnh gốc
> Thường là thumbnail nên nhỏ hơn nhiều. QPS ghi, tổng dung lượng hay số người dùng không cho lượng dữ liệu đi ra mỗi giây.

## Re-encode ảnh sau khi decode có tác dụng gì?
- [x] Loại phần dữ liệu lạ giấu trong file
- [ ] Giảm thời gian xử lý của worker
- [ ] Giữ nguyên chất lượng ảnh gốc
- [ ] Mã hóa file để người khác không đọc
> Chỉ giữ lại điểm ảnh thật. Nó tốn thêm thời gian, thường đổi chất lượng đôi chút và không phải mã hóa.

## Upload file lớn bị gián đoạn, kỹ thuật S3 nào giúp?
- [x] Multipart upload
- [ ] Transfer Acceleration
- [ ] Cross-Region Replication
- [ ] Lifecycle transition
> Chỉ cần gửi lại phần bị lỗi. Acceleration tăng tốc đường truyền, replication và lifecycle không giúp tải tiếp.

## Khi người dùng xóa ảnh, cần dọn những đâu?
- [x] DB, S3 (mọi cỡ) và cache CDN
- [ ] Chỉ dòng trong database là đủ
- [ ] Database và ảnh gốc trên S3
- [ ] S3, còn CDN tự hết hạn ngay
> Sót một nơi là ảnh vẫn truy cập được. Bỏ sót file hoặc cache thì ảnh vẫn xem được qua link cũ.

## Bản ghi pending mà client không bao giờ xác nhận thì sao?
- [x] Cần job dọn sau một thời hạn
- [ ] S3 tự xóa bản ghi đó sau 7 ngày
- [ ] Để nguyên vì không tốn gì đáng kể
- [ ] Tự chuyển thành `ready` khi đọc tới
> Kèm lifecycle cho object dở. S3 không biết bản ghi trong database, và để nguyên làm rác tích lại.

## Trình bày thiết kế nên bắt đầu từ đâu?
- [x] Bài toán, yêu cầu và giả định
- [ ] Danh sách công nghệ sẽ dùng
- [ ] Sơ đồ chi tiết của từng lớp
- [ ] Lược đồ database đầy đủ
> Người nghe cần hiểu vấn đề trước giải pháp. Công nghệ, sơ đồ lớp hay lược đồ là lời giải, chưa phải vấn đề.

## Khi trình bày, vì sao nên tự nêu điểm yếu của thiết kế?
- [x] Cho thấy hiểu trade-off và rủi ro
- [ ] Để người nghe bỏ qua các câu hỏi khó
- [ ] Để khỏi phải sửa thiết kế sau này
- [ ] Để chứng minh không còn cách nào khác
> Chủ động thì đáng tin hơn. Nêu điểm yếu không làm câu hỏi biến mất hay miễn việc sửa.

## Khi nào nên thêm Redis cache cho metadata ảnh?
- [x] Khi số đo cho thấy đọc DB là nút cổ chai
- [ ] Ngay từ đầu vì đọc luôn cần cache
- [ ] Khi số người dùng vượt 1.000
- [ ] Khi muốn thiết kế trông đầy đủ hơn
> Chỉ cache khi cần. Đọc chưa chắc là nút thắt, mốc số người dùng hay vẻ đầy đủ không phải bằng chứng.

## API nhận file rồi chuyển tiếp lên storage. Ở 50 lượt tải 10 MB cùng lúc, hại gì?
- [x] Băng thông và bộ nhớ API bị chiếm lâu
- [ ] Storage tính thêm phí theo mỗi byte đi qua
- [ ] Ảnh bị nén lại làm giảm chất lượng
- [ ] Không kiểm được quyền của người tải
> Tải thẳng bằng URL ký tránh được. Vấn đề nằm ở chính API, không phải phí storage, nén hay quyền.

## Trạng thái `processing` kẹt nhiều giờ. Cơ chế phục hồi?
- [x] Job tìm bản ghi quá hạn và đưa lại hàng
- [ ] Đợi worker tự tỉnh lại và xử lý tiếp
- [ ] Đổi ngay sang `ready` cho người dùng xem
- [ ] Người dùng tự xóa rồi tải lại là đủ
> Trạng thái trung gian cần đường thoát. Worker đã chết không tự tỉnh, đánh `ready` là sai, bắt người dùng làm lại không sửa hệ thống.

## Ảnh riêng tư dùng URL ký hạn 1 ngày. Người dùng bị thu hồi quyền thì?
- [x] Link đã cấp vẫn dùng được tới khi hết hạn
- [ ] Link mất hiệu lực ngay khi đổi quyền
- [ ] Link chỉ dùng được thêm đúng một lần
- [ ] CDN tự hỏi lại quyền ở mỗi lượt xem
> Hạn ngắn thu hẹp cửa sổ này. URL ký không bị kiểm lại với quyền hiện tại của người nhận ở mỗi lượt.

## Muốn thêm một cỡ thumbnail mới cho ảnh cũ. Thiết kế nào giúp?
- [x] Giữ ảnh gốc và chạy lại xử lý theo lô
- [ ] Chỉ giữ thumbnail lớn nhất làm nguồn
- [ ] Nhờ người dùng tải lại ảnh cũ
- [ ] Lưu thumbnail thẳng trong database
> Ảnh gốc là nguồn để sinh lại. Thumbnail đã giảm chất lượng, nhờ người dùng là không thực tế, database không giải quyết việc thiếu nguồn.

## Đối soát thấy 2.000 bản ghi `ready` không có file. Trước khi xóa làm gì?
- [x] Kiểm xem có lỗi ở bucket hay quyền đọc
- [ ] Xóa trước rồi khôi phục nếu có khiếu nại
- [ ] Chuyển hết về `pending` cho tải lại
- [ ] Tắt job đối soát cho khỏi báo nữa
> Job xóa dựa trên tín hiệu sai rất nguy hiểm. Nếu kiểm tra sai thì xóa hay đổi trạng thái hàng loạt làm hỏng dữ liệu tốt.

## Một người dùng tải 100.000 ảnh trong giờ. Lớp chắn?
- [x] Giới hạn tốc độ và hạn mức theo người
- [ ] Tăng thêm worker để xử lý kịp
- [ ] Đổi sang lớp lưu trữ rẻ hơn
- [ ] Chặn CDN phục vụ mọi ảnh của người đó
> Bảo vệ chi phí và người dùng khác. Thêm worker hay đổi lớp lưu trữ vẫn để chi phí tăng; chặn CDN không dừng việc tải lên.

## Ước lượng cho thấy 2 ảnh mỗi giây. Có nên đề xuất Kubernetes và 6 service?
- [x] Không, độ phức tạp vượt nhu cầu
- [ ] Có, để sẵn sàng khi tải tăng mạnh
- [ ] Có, vì ảnh luôn cần scale từng phần
- [ ] Chỉ tách 3 service cho đỡ phức tạp
> Chọn theo số liệu. 2 ảnh mỗi giây một ứng dụng và một worker đã dư sức.

## Vì sao nêu cả chi phí hằng tháng khi trình bày thiết kế?
- [x] Để người quyết định cân được đánh đổi
- [ ] Để chọn luôn phương án rẻ nhất
- [ ] Vì chi phí quyết định độ trễ
- [ ] Để khỏi phải nói tới rủi ro
> Chi phí là một yêu cầu thật. Rẻ nhất chưa chắc đáp ứng yêu cầu, và chi phí không quyết định độ trễ hay thay việc nêu rủi ro.

## Khách tải ảnh thẳng lên storage. Server biết tải xong bằng cách nào đáng tin?
- [ ] Chờ đúng thời hạn của presigned URL rồi coi xong
- [x] Tự kiểm object khi được báo hoặc qua sự kiện
- [ ] Tin vào trường `done` mà client gửi trong body
- [ ] Đếm số byte client nói rằng đã gửi đi
> Lời client chỉ là tín hiệu để đi kiểm.

## Hệ ảnh nhỏ, 1 ảnh mỗi phút. Thiết kế hợp lý?
- [ ] Tách mười microservice từ đầu
- [ ] Kafka cùng nhiều vùng địa lý
- [x] Một API, một worker, một database
- [ ] Shard database theo người dùng
> Thiết kế theo con số đã ước lượng.

## Thumbnail mới mất 30 giây mới hiện. Giao diện nên?
- [ ] Bắt tải lại ảnh lần nữa
- [ ] Báo lỗi tải lên thất bại
- [ ] Khóa trang tới khi xong
- [x] Hiện trạng thái đang xử lý
> Bất đồng bộ cần được phản ánh cho người dùng.

## Chỉ số nào báo pipeline ảnh đang tụt lại?
- [ ] Tỉ lệ cache hit của trang chủ
- [x] Tuổi của việc cũ nhất trong queue
- [ ] Số ảnh đã xử lý từ trước tới nay
- [ ] Dung lượng đã dùng của bucket
> Nó đo trực tiếp thời gian người dùng phải chờ.

## Presigned URL tải lên nên cho phép ghi vào đâu?
- [x] Đúng một key do server chọn
- [ ] Bất kỳ key nào trong bucket
- [ ] Thư mục công khai của CDN
- [ ] Mọi key dưới tên người dùng
> Quyền càng hẹp càng ít hại khi lộ.

## Ảnh gốc ít khi đọc sau một tháng. Giảm chi phí?
- [ ] Xóa gốc rồi chỉ giữ thumbnail nhỏ
- [ ] Lưu gốc vào database quan hệ
- [x] Lifecycle sang lớp lưu trữ rẻ hơn
- [ ] Tăng TTL của CDN cho ảnh gốc
> Vẫn giữ dữ liệu, cân với phí truy xuất.

## Hai request `complete` cùng ảnh, vì sao chỉ một việc được tạo?
- [x] Cập nhật trạng thái có điều kiện
- [ ] Queue tự bỏ mọi tin trùng nhau
- [ ] Trình duyệt chặn request thứ hai
- [ ] CDN gộp hai request làm một
> Chỉ một câu `UPDATE` đổi được dòng.

## Điểm hỏng đơn khi trình bày nên được?
- [ ] Giấu đi nếu không ai hỏi tới
- [x] Nêu ra kèm cách giảm rủi ro
- [ ] Bỏ khỏi sơ đồ cho gọn gàng
- [ ] Giải quyết bằng thêm cache
> Thể hiện hiểu giới hạn của thiết kế.
