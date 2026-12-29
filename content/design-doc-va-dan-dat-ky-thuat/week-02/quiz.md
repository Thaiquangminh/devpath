---
title: Test tuần 2: Dẫn dắt khi có chuyện và khi cần thay đổi
---

## Việc đầu tiên khi sự cố xảy ra ngay sau một bản phát hành?
- [x] Quay lui bản đó nếu làm được, rồi mới tìm nguyên nhân
- [ ] Xem khác biệt của bản đó để biết chắc dòng gây lỗi
- [ ] Sửa lỗi thật nhanh rồi phát hành thêm một bản vá
- [ ] Báo khách hàng rồi chờ đủ người trong đội vào xử lý
> Giảm tác hại cho người dùng trước. Vá tiến có vẻ nhanh nhưng dễ kéo dài sự cố hoặc thêm lỗi mới.

## Người chỉ huy sự cố nên làm gì?
- [x] Điều phối và quyết định, không tự gỡ lỗi
- [ ] Gỡ lỗi phần khó nhất vì có kinh nghiệm nhất
- [ ] Trả lời khách hàng và viết thông báo ra ngoài
- [ ] Ghi dòng thời gian và chuẩn bị postmortem
> Cần một người giữ bức tranh chung. Trả lời khách và ghi chép là vai trò khác, có thể giao cho người khác.

## Việc cần làm nào trong postmortem là tốt?
- [x] Tự quay lui khi tỉ lệ lỗi trên 2%, có người nhận và hạn
- [ ] Cải thiện quy trình phát hành để giảm rủi ro, cả đội cùng làm
- [ ] Nhắc người trực theo dõi biểu đồ kỹ hơn sau mỗi lần phát hành
- [ ] Nghiên cứu các giải pháp giám sát mới, bắt đầu từ quý sau
> Sửa hệ thống thay vì mong con người không mắc lỗi. Việc của “cả đội” và không có tiêu chí xong thì hiếm khi được làm.

## Khung phản hồi hiệu quả gồm gì?
- [x] Tình huống, hành vi, ảnh hưởng
- [ ] Khen, chê, rồi lại khen
- [ ] Vấn đề, nguyên nhân, lời khuyên
- [ ] Hành vi, tính cách, cách sửa
> Nói về hành vi quan sát được, không phán xét con người. Kẹp chê giữa hai lời khen làm người nghe bỏ lỡ điều chính.

## Giao việc tốt nhất là giao điều gì?
- [x] Kết quả cần đạt và mức tự quyết
- [ ] Các bước thực hiện và hạn chót
- [ ] Kết quả cần đạt và cách làm mẫu
- [ ] Phần việc nhỏ và người kiểm tra
> Người nhận có chỗ để nghĩ và lớn lên. Đưa kèm cách làm mẫu là lấy mất phần tự nghĩ.

## Trình bày nợ kỹ thuật với người không kỹ thuật bằng cách nào?
- [x] Nói về thời gian, tiền, rủi ro mà họ quan tâm
- [ ] Nói về số lỗi, độ phủ kiểm thử, độ phức tạp của mã
- [ ] Nói bằng phép so sánh đời thường để họ dễ hình dung
- [ ] Nói rằng nếu không trả sớm thì sẽ phải viết lại hết
> Dịch vấn đề sang điều người nghe quan tâm. Phép so sánh giúp hiểu khái niệm nhưng không giúp họ quyết định chi tiền.

## Cách tăng khả năng một đề xuất lớn được duyệt?
- [x] Xin một bước thử nhỏ, có thể dừng
- [ ] Xin trọn gói để khỏi phải xin nhiều lần
- [ ] Trình bày chi tiết hết phần kỹ thuật
- [ ] Chờ tới lúc sự cố xảy ra rồi trình lại
> Kết quả thử là bằng chứng thuyết phục nhất. Xin trọn gói đẩy toàn bộ rủi ro vào một lần quyết.

## Điều gì phân biệt senior rõ nhất?
- [x] Tự biến vấn đề mơ hồ thành kết quả và giúp người khác giỏi lên
- [ ] Giải được các bài kỹ thuật khó nhất mà người khác không làm nổi
- [ ] Có nhiều năm kinh nghiệm trên cùng một hệ thống lớn, phức tạp
- [ ] Làm xong nhiều việc hơn và nhanh hơn các thành viên khác
> Phạm vi ảnh hưởng quan trọng hơn số năm. Giỏi một mình chưa đủ nếu vấn đề vẫn phải có người khác làm rõ hộ.

## Lỗi mất dữ liệu đang tiếp diễn và chưa rõ nguyên nhân. Đòn giảm hại nào hợp lý?
- [x] Chuyển hệ thống sang chỉ đọc
- [ ] Sao lưu ngay dữ liệu hiện tại
- [ ] Quay lui bản phát hành gần nhất
- [ ] Tăng mức log để tìm nguyên nhân
> Ngăn thiệt hại lan rộng trước. Sao lưu có ích nhưng không ngăn mất tiếp; quay lui chỉ đúng khi nghi bản phát hành.

## Hai người cùng sửa hai thứ trong lúc sự cố, không báo nhau. Nguy cơ?
- [x] Không biết thao tác nào gây ra thay đổi
- [ ] Hai thao tác khóa nhau làm hệ thống treo
- [ ] Người chỉ huy phải ghi hai dòng thời gian
- [ ] Sự cố lâu hơn vì không ai được chia việc
> Một kênh chung, báo trước khi làm. Khôi phục được mà không rõ nhờ đâu thì không biết phải giữ thay đổi nào.

## Postmortem kết luận “nguyên nhân: lỗi con người”. Nên hỏi tiếp gì?
- [x] Vì sao hệ thống để thao tác đó lọt qua?
- [ ] Ai đã thao tác và đã được đào tạo chưa?
- [ ] Lần trước có ai mắc lỗi tương tự không?
- [ ] Quy trình có ghi rõ bước này hay không?
> Lỗi con người là điểm bắt đầu, không phải kết luận. Quy trình ghi rõ rồi vẫn có người làm sai; cần hỏi tới chốt chặn.

## Việc sau sự cố không có người nhận và hạn. Chuyện gì thường xảy ra?
- [x] Không ai làm và lỗi quay lại
- [ ] Quản lý sẽ tự phân công lại sau đó
- [ ] Mỗi người làm một phần nên khá chậm
- [ ] Việc được gộp vào dự án lớn kế tiếp
> Trách nhiệm chung dễ thành không ai. Trông đợi ai đó tự nhận hoặc phân công lại chính là cách việc bị quên.

## Kèm người bằng cách “hỏi thay vì trả lời”. Khi nào không nên?
- [x] Khi đang gấp và họ chưa có nền
- [ ] Khi họ đã có nền và việc không gấp
- [ ] Khi họ hỏi về mục đích của công việc
- [ ] Khi câu trả lời có nhiều phương án
> Cách giúp phải hợp người và hoàn cảnh. Nhiều phương án là lúc câu hỏi gợi mở có ích nhất.

## Muốn đội bớt phụ thuộc vào bạn ở việc phát hành. Cách tốt nhất?
- [x] Viết runbook và để người khác làm, bạn xem
- [ ] Viết runbook thật kỹ rồi gửi cho cả đội
- [ ] Cho người khác xem bạn phát hành vài lần
- [ ] Ghi hình lại một lần phát hành để tham khảo
> Chuyển kiến thức vào hệ thống và người khác. Runbook chưa ai chạy thử thường thiếu bước chỉ bạn biết.

## Trước họp quyết định, một trưởng nhóm có ảnh hưởng tỏ ra phản đối. Làm gì?
- [x] Gặp riêng, nghe lo ngại rồi chỉnh đề xuất
- [ ] Chuẩn bị số liệu để phản biện trong họp
- [ ] Xin thêm ủng hộ từ các trưởng nhóm khác
- [ ] Trình bày phần họ phản đối cuối cùng
> Phản đối là thông tin. Phản biện trước đông người khiến họ khó đổi ý.

## Đề xuất chỉ có một lựa chọn “làm theo tôi”. Thiếu gì quan trọng?
- [x] So sánh với phương án khác và không làm
- [ ] Kế hoạch chi tiết theo từng tuần
- [ ] Danh sách công nghệ sẽ sử dụng
- [ ] Tên những người đã đồng ý trước
> Người quyết định cần thấy cái giá của từng hướng. Kế hoạch chi tiết chỉ có nghĩa khi đã chọn hướng.

## Người làm lâu năm nhưng chỉ nhận việc đã chia nhỏ. Điều nào đúng?
- [x] Số năm không tự tạo ra senior
- [ ] Đủ năm thì phạm vi sẽ tự mở rộng
- [ ] Họ là senior ở phần mình làm lâu
- [ ] Họ cần học thêm công nghệ mới hơn
> Phạm vi ảnh hưởng mới là thước đo. Thạo một phần hệ thống khác với tự biến vấn đề mơ hồ thành việc rõ.

## Đồng đội mới bị review gay gắt công khai và im lặng từ đó. Người senior nên làm gì?
- [x] Nói riêng với cả hai và đặt chuẩn góp ý
- [ ] Lên tiếng ngay trong PR để bênh người mới
- [ ] Khuyên người mới quen dần với góp ý thẳng
- [ ] Tự review các PR của người mới từ nay về sau
> Nâng người khác gồm cả giữ môi trường lành. Tranh luận công khai dễ làm cả hai mất mặt, và chuẩn góp ý vẫn chưa đổi.

## Cập nhật tiến độ cho sếp không rành kỹ thuật nên gồm gì?
- [x] Tình trạng, rủi ro và điều cần họ quyết
- [ ] Các việc đã làm trong tuần và số giờ của từng việc
- [ ] Số PR đã merge, độ phủ và số lỗi đã đóng
- [ ] Phần trăm hoàn thành và lời cam kết đúng hạn
> Viết cho điều người đọc cần làm. “Xong 80%” không cho biết có rủi ro gì và sếp cần làm gì.

## Giao cho người khác việc mình làm nhanh hơn gấp đôi. Vì sao vẫn đáng?
- [x] Họ lớn lên và đội bớt một điểm nghẽn
- [ ] Bạn có thời gian để nhận thêm việc gấp khác
- [ ] Người mới thường làm cẩn thận hơn người cũ
- [ ] Khối lượng công việc được chia đều cho cả đội
> Đầu tư thời gian hôm nay cho năng lực đội. Rảnh tay cho mình chỉ là lợi ích phụ, và ban đầu bạn còn tốn giờ kèm.

## Người trực muốn khởi động lại cả cụm ngay vì "lần trước làm vậy là hết". Người chỉ huy nên nói gì?
- [x] Lấy log và dump trong 2 phút rồi hãy khởi động lại
- [ ] Đồng ý ngay, vì khôi phục luôn quan trọng hơn tất cả
- [ ] Không được, phải tìm ra nguyên nhân gốc trước đã
- [ ] Tùy bạn, vì người xử lý mới là người quyết định
> Khôi phục trước, nhưng bằng chứng mất rồi thì lần thứ ba vẫn sẽ xảy ra. Hai phút lấy dump là cái giá hợp lý.

## Bản cập nhật sự cố lúc 15:00 không có gì mới so với 14:40. Có nên gửi không?
- [x] Có, nói vẫn đang làm gì và giờ cập nhật tiếp
- [ ] Không, chỉ gửi khi có tiến triển để khỏi gây nhiễu
- [ ] Không, vì gửi tin không mới sẽ khiến lãnh đạo lo hơn
- [ ] Có, nhưng nên thêm giờ dự kiến xong cho họ yên tâm
> Im lặng khiến mọi người nhắn hỏi riêng người đang xử lý. Hứa giờ khi chưa biết thì còn tệ hơn.

## Bạn giao mức "cứ làm, báo trước khi làm việc khó đảo ngược". Người nhận tự xóa một bảng cũ. Lỗi ở khâu nào?
- [x] Hai bên chưa thống nhất việc nào là khó đảo ngược
- [ ] Người nhận chưa đủ giỏi nên không được giao việc này
- [ ] Bạn phải duyệt mọi thao tác trên database của họ
- [ ] Không có lỗi, vì bảng cũ thì ai cũng có quyền xóa
> Mức tự quyết cần kèm ví dụ: xóa dữ liệu, đổi API công khai, gửi thư cho khách. Duyệt mọi thứ là bỏ luôn việc giao.

## Phản hồi: "Em làm việc thiếu trách nhiệm." Viết lại theo khung tình huống, hành vi, ảnh hưởng?
- [x] Hôm thứ Ba em merge khi CI đỏ, cả đội dừng hai tiếng
- [ ] Em cần có trách nhiệm hơn với công việc chung của đội
- [ ] Mọi người đều thấy dạo này em làm việc không cẩn thận
- [ ] Anh rất thất vọng vì em làm ảnh hưởng tới cả đội mình
> Người nghe tranh cãi được về "thiếu trách nhiệm", nhưng không tranh cãi được về một việc cụ thể có ngày và hậu quả.

## Đội có 3 sự cố trong quý, thời gian khôi phục trung bình tăng từ 20 lên 50 phút. Kết luận thận trọng?
- [x] Mẫu quá ít, nên đọc từng vụ thay vì tin vào trung bình
- [ ] Đội xử lý kém đi hơn hai lần, cần thay quy trình ngay
- [ ] Hệ thống kém ổn định hơn vì số phút đã tăng gấp hai
- [ ] Không cần quan tâm vì chỉ có ba sự cố trong cả quý
> Một vụ dài 110 phút là đủ kéo trung bình lên. Con số gợi ra câu hỏi, câu trả lời nằm trong dòng thời gian của từng vụ.

## "Cần nâng PostgreSQL vì bản cũ lỗi thời" bị gác lại. Cách nói nào đánh trúng người quyết?
- [x] Bản này hết vá bảo mật, kiểm toán tháng 6 sẽ đánh lỗi
- [ ] Bản mới có nhiều tính năng hay mà lập trình viên thích
- [ ] Các công ty khác đều đã nâng cấp lên bản mới hết rồi
- [ ] Nâng cấp là thông lệ tốt mà mọi đội kỹ thuật nên làm
> Rủi ro có thời hạn và hậu quả rõ thì so được với việc khác. "Thông lệ tốt" thì lúc nào cũng xếp sau.

## Bạn được hỏi cùng một câu về cách chạy dự án lần thứ tư trong tháng. Việc có tác dụng lâu nhất?
- [x] Viết hướng dẫn rồi nhờ người mới làm theo và sửa
- [ ] Trả lời nhanh hơn bằng một đoạn văn lưu sẵn ở máy
- [ ] Yêu cầu mọi người tự tìm hiểu trước khi hỏi mình
- [ ] Tổ chức một buổi chia sẻ dài hai tiếng cho cả đội
> Tài liệu được người mới thử là tài liệu đúng. Buổi chia sẻ giúp người có mặt, không giúp người vào sau.

## Hai lựa chọn: tự làm tính năng khó trong 1 tuần, hoặc kèm hai người làm trong 3 tuần, hạn là 5 tuần. Vì sao nên chọn cách sau?
- [x] Vẫn kịp hạn và đội có thêm hai người làm được
- [ ] Mã do nhiều người viết luôn tốt hơn mã một người
- [ ] Bạn sẽ không phải chịu trách nhiệm nếu bị trễ hạn
- [ ] Làm lâu hơn thì chắc chắn sẽ ít lỗi hơn về sau
> Còn dư thời gian là lúc rẻ nhất để đầu tư vào người. Nếu hạn là 1 tuần thì câu trả lời có thể khác, và nên nói rõ lý do.
