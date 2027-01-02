---
title: Test tuần 6: DevOps, hành vi và phỏng vấn thử
---

## Kiểm tra readiness của pod thất bại thì Kubernetes làm gì?
- [x] Ngừng gửi request tới pod đó
- [ ] Khởi động lại container
- [ ] Xóa pod và tạo pod mới
- [ ] Dừng rollout và quay lui
> Liveness thất bại mới khởi động lại container. Readiness hỏng có thể làm rollout đứng chờ, nhưng không tự quay lui.

## Vì sao không nên để liveness probe kiểm tra database?
- [x] Database chậm sẽ khiến mọi pod bị khởi động lại hàng loạt
- [ ] Probe chiếm hết connection pool nên request thật bị chờ
- [ ] Database chậm sẽ khiến pod bị rút khỏi Service quá sớm
- [ ] Probe chạy trước khi ứng dụng kịp mở kết nối database
> Khởi động lại ứng dụng không chữa được database. Rút khỏi Service là readiness; chưa kịp khởi động thì dùng startup probe.

## Vừa phát hành thì tỉ lệ lỗi tăng vọt. Việc nên làm trước là gì?
- [x] Quay lui để giảm thiệt hại rồi mới điều tra
- [ ] Sửa nhanh rồi phát hành bản vá đè lên
- [ ] Tăng số bản sao trong lúc tìm lỗi
- [ ] Thu thập log đầy đủ trước khi đụng vào
> Người dùng cần hệ thống ổn trước, nguyên nhân tìm sau. Log vẫn còn sau khi quay lui.

## Hạn chế lớn nhất khi kiểm thử bằng EF Core InMemory là gì?
- [x] Không chạy SQL thật và không kiểm tra ràng buộc quan hệ
- [ ] Không hỗ trợ `Include` và các truy vấn nối bảng
- [ ] Dữ liệu không tách được giữa các test chạy song song
- [ ] Chạy chậm hơn database thật khi có nhiều dữ liệu
> Dùng Testcontainers với đúng loại database thì đáng tin hơn. InMemory vẫn `Include` được, và tách test bằng tên database.

## Gạch đầu dòng CV nào mạnh nhất?
- [x] Giảm thời gian tải trang từ 6 giây xuống 300 ms bằng cách bỏ N+1 và thêm index
- [ ] Tối ưu hiệu năng trang chủ bằng cách bỏ N+1, thêm index và dùng Redis
- [ ] Dẫn dắt nhóm 5 người tối ưu hệ thống phục vụ hàng triệu người dùng
- [ ] Giảm mạnh thời gian tải trang, được khách hàng đánh giá rất cao
> Có hành động cụ thể và kết quả đo được, với điều kiện số liệu là thật. Câu nêu cách làm mà không có kết quả vẫn yếu hơn.

## Trong STAR, phần nào nên chiếm nhiều thời gian nhất?
- [x] Hành động của chính bạn
- [ ] Bối cảnh để người nghe hiểu
- [ ] Nhiệm vụ và ràng buộc
- [ ] Kết quả và con số đo được
> Người nghe cần biết bạn đã làm gì và vì sao. Kết quả quan trọng nhưng chỉ cần một hai câu.

## Cách trả lời tốt khi gặp câu hỏi kỹ thuật bạn không biết?
- [x] Nói thật, nêu phần liên quan mình biết rồi suy luận thành tiếng
- [ ] Nói thật là chưa biết, xin chuyển sang câu tiếp theo cho đỡ mất giờ
- [ ] Trả lời phần mình biết rõ và không nhắc tới phần chưa biết
- [ ] Hỏi ngược lại người phỏng vấn để họ gợi ý dần đáp án
> Trung thực và cách suy nghĩ được đánh giá cao. Lờ đi phần chưa biết thì người hỏi thường nhận ra.

## Nhà tuyển dụng gửi đề nghị thấp hơn mong muốn. Nên làm gì?
- [x] Cảm ơn, nêu lý do và mức mong muốn, để ngỏ các phần khác của gói đãi ngộ
- [ ] Nhận trước cho chắc rồi bàn lại lương sau thời gian thử việc
- [ ] Nói đang có đề nghị cao hơn, dù chưa có, để họ nâng mức
- [ ] Từ chối lịch sự và chờ họ chủ động đưa ra mức mới
> Thương lượng lịch sự, có cơ sở là chuyện bình thường. Nói dối về đề nghị khác dễ bị hỏi lại; từ chối ngay thì thường là hết chuyện.

## Image build lại mất lâu vì tải lại thư viện mỗi lần. Sửa `Dockerfile`?
- [x] Chép tệp khai báo và restore trước mã
- [ ] Gộp restore và build vào một lệnh `RUN`
- [ ] Thêm `--no-cache` cho bước restore
- [ ] Tách image chạy khỏi image build
> Tận dụng cache lớp. Gộp lệnh thì sửa một dòng mã là restore lại; tách image làm image nhỏ đi chứ không build nhanh hơn.

## Pod đang khởi động chưa nối được database. Probe nào giữ request lại?
- [x] Readiness
- [ ] Liveness
- [ ] Startup
- [ ] Cả ba như nhau
> Chưa sẵn sàng thì không nhận request. Startup probe chỉ hoãn hai probe kia, và hỏng thì container bị khởi động lại.

## Vượt `limits` CPU thì container bị gì?
- [x] Bị bóp, chạy chậm lại
- [ ] Bị diệt với mã 137
- [ ] Bị đuổi khỏi node
- [ ] Mượn thêm từ pod khác
> Mã 137 là chuyện của bộ nhớ. CPU mượn được phần trống tới mức `limits`, không hơn.

## Nhánh đã chia sẻ cho người khác có nên rebase?
- [x] Không, vì đổi mã commit
- [ ] Có, nếu dùng `--force-with-lease`
- [ ] Có, vì nội dung không đổi
- [ ] Không, vì mất lịch sử merge
> Rebase viết lại lịch sử, người khác sẽ còn giữ commit cũ. `--force-with-lease` chỉ tránh đè commit chưa thấy, không cứu nhánh của họ.

## Dự án trong CV, câu xoáy hay gặp nhất nên chuẩn bị?
- [x] Tải gấp mười thì gì hỏng trước
- [ ] Dự án dùng những công nghệ nào
- [ ] Mất bao lâu để làm xong dự án
- [ ] Đã viết bao nhiêu test cho dự án
> Kiểm tra hiểu biết thật: phải biết nút thắt nằm ở đâu và vì sao. Các câu kia có thể gặp nhưng trả lời được ngay.

## Giới thiệu bản thân nên dài khoảng bao lâu?
- [x] 60 đến 90 giây
- [ ] 15 đến 20 giây
- [ ] 3 đến 5 phút
- [ ] Tới khi họ ngắt lời
> Ngắn, có điểm nhấn. Quá ngắn thì người hỏi không có gì để hỏi tiếp.

## CV của người dưới 5 năm kinh nghiệm nên dài?
- [x] Một trang
- [ ] Hai đến ba trang
- [ ] Bốn trang kèm dự án
- [ ] Nửa trang
> Được đọc rất nhanh, nên giữ phần mạnh nhất.

## Trước khi nhận đề nghị lương cần hỏi rõ điều gì?
- [x] Lương gross hay net
- [ ] Ngày trả lương hằng tháng
- [ ] Lương của người cùng đội
- [ ] Lịch xét tăng lương năm sau
> Cùng một con số, gross và net chênh nhau đáng kể ở số thực nhận. Lịch xét tăng lương nên hỏi, nhưng sau câu này.

## Hỏi ngược câu nào cho thấy bạn quan tâm công việc thật?
- [x] Sáu tháng đầu làm tốt là thế nào
- [ ] Công ty có kế hoạch gì năm tới
- [ ] Đội có hay làm thêm giờ không
- [ ] Lộ trình thăng tiến ra sao
> Nó hướng về việc bạn sẽ đóng góp gì. Hỏi về làm thêm hay thăng tiến là chính đáng, nhưng nói về phần bạn nhận.

## Vì sao nên ghi âm khi phỏng vấn thử?
- [x] Chấm đúng những gì đã nói ra
- [ ] Để chỉnh giọng và tốc độ nói
- [ ] Để so với đáp án mẫu từng chữ
- [ ] Để người khác nghe rồi góp ý
> Khác với điều định nói: nhớ lại thì ta tự điền phần thiếu. Giọng và góp ý là lợi ích phụ.

## Đáp đúng định nghĩa nhưng không ví dụ, theo thang 0–3 được?
- [x] 1
- [ ] 0
- [ ] 2
- [ ] 3
> 2 điểm cần ví dụ hoặc lý do; 0 là sai hoặc không trả lời.

## Kể một dự án nên chuẩn bị mấy độ dài?
- [x] Ba: 30 giây, 2 phút, đào sâu
- [ ] Hai: bản nói và bản viết
- [ ] Một bản 5 phút thật kỹ
- [ ] Ba: cho HR, kỹ sư, sếp
> Theo thời gian người hỏi cho. Người nghe khác nhau thì đổi trọng tâm, vẫn từ ba độ dài đó.

## Pod bị `OOMKilled` đều đặn mỗi 6 giờ. Tăng `limits` gấp đôi thì mỗi 12 giờ bị một lần. Kết luận?
- [x] Có rò rỉ, cần tìm thứ giữ bộ nhớ
- [ ] Đã sửa xong, vì lỗi thưa đi một nửa
- [ ] Node thiếu CPU nên GC không kịp chạy
- [ ] `requests` đang đặt thấp hơn `limits`
> Bộ nhớ tăng đều theo thời gian thì tăng giới hạn chỉ hoãn lại. Lấy dump ở hai thời điểm rồi so kiểu nào tăng.

## Unit test giả lập (mock) mọi thứ và đều xanh, nhưng câu SQL sai cú pháp. Loại test nào bắt được?
- [x] Integration test với database thật
- [ ] Thêm unit test cho repository giả
- [ ] Kiểm tra kiểu lúc biên dịch C#
- [ ] Đo độ phủ mã đạt 100 phần trăm
> Mock trả về đúng thứ bạn dặn, không hề chạy SQL. Độ phủ cao vẫn không chứng minh câu lệnh đúng.

## Tính năng mới bật sau feature flag cho 5% người dùng. Lợi ích chính khi có lỗi?
- [x] Tắt ngay mà không cần phát hành lại
- [ ] Lỗi được tự sửa cho 95% còn lại
- [ ] Không cần viết test cho tính năng đó
- [ ] Database tự quay về trạng thái cũ
> Tắt cờ chỉ mất vài giây. Dữ liệu đã ghi thì không tự hoàn lại, và cờ dùng xong nên dọn để mã không rối.

## Postmortem ghi "Nguyên nhân: anh B gõ nhầm lệnh". Vì sao chưa đạt?
- [x] Chưa hỏi vì sao một lệnh nhầm gây hại được
- [ ] Chưa ghi rõ họ tên đầy đủ của anh B
- [ ] Chưa nêu hình thức kỷ luật với anh B
- [ ] Chưa gửi báo cáo cho toàn bộ khách hàng
> Ai cũng có lúc gõ nhầm. Cần tìm lỗ hổng của hệ thống: thiếu quyền hạn chế, thiếu bước xác nhận, thiếu bản sao lưu.

## Người phỏng vấn nói một điều kỹ thuật mà bạn tin là sai. Nên làm gì?
- [x] Nêu cách hiểu của mình kèm lý do, lịch sự
- [ ] Đồng ý ngay để không làm mất lòng họ
- [ ] Nói thẳng là họ sai rồi chuyển câu khác
- [ ] Im lặng và ghi nhớ để phàn nàn sau
> Có khi họ đang thử bạn, có khi bạn hiểu khác ngữ cảnh. Đề nghị cách kiểm chứng cho thấy bạn dựa vào bằng chứng.

## Hai ứng viên cùng làm được bài coding. Điều gì thường tạo khác biệt?
- [x] Giải thích lựa chọn và tự kiểm tra ca biên
- [ ] Gõ nhanh hơn và không nói gì khi làm
- [ ] Dùng nhiều cú pháp mới của ngôn ngữ
- [ ] Viết mã ngắn nhất, tên biến một ký tự
> Người phỏng vấn hình dung việc làm cùng bạn mỗi ngày. Mã dễ đọc và cách trao đổi quan trọng không kém đáp án.

## Bị từ chối sau vòng thiết kế hệ thống. Việc nào có ích nhất ngay hôm đó?
- [x] Ghi lại câu hỏi và chỗ mình bị bí
- [ ] Nộp lại đúng vị trí đó bằng email khác
- [ ] Viết thư tranh luận về kết quả chấm
- [ ] Ngừng nộp nơi khác cho tới khi giỏi hẳn
> Trí nhớ về buổi phỏng vấn phai rất nhanh. Danh sách này là kế hoạch ôn sát nhất cho lần sau.

## "Bạn có câu hỏi nào không?" Câu nào nên để dành cho vòng nhân sự thay vì vòng kỹ thuật?
- [x] "Chính sách bảo hiểm và ngày phép thế nào?"
- [ ] "Đội xử lý sự cố ngoài giờ ra sao?"
- [ ] "Phần nào của hệ thống khó sửa nhất?"
- [ ] "Một thay đổi mất bao lâu để lên production?"
> Người phỏng vấn kỹ thuật thường không nắm chính sách. Hỏi họ về công việc hằng ngày thì được câu trả lời thật hơn.
