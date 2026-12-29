---
title: Test tuần 1: Khám phá nghiệp vụ và chia ranh giới
---

## Phần nào của DDD đáng dùng cho hầu hết dự án?
- [x] Phần chiến lược: ngôn ngữ chung và ranh giới
- [ ] Phần chiến thuật: entity, aggregate và repository
- [ ] Phần kiến trúc: bốn tầng với domain ở giữa
- [ ] Phần sự kiện: domain event và event sourcing
> Phần chiến thuật chỉ đáng ở nơi quy tắc phức tạp. Nhiều người gặp phần chiến thuật trước nên tưởng đó là DDD.

## Subdomain chung (generic) nên xử lý thế nào?
- [x] Mua hoặc dùng giải pháp có sẵn
- [ ] Tự làm đơn giản bằng CRUD
- [ ] Giao cho đội giỏi nhất làm kỹ
- [ ] Gộp vào subdomain cốt lõi
> Nó không tạo ra khác biệt với đối thủ. Tự làm bằng CRUD là hướng cho loại hỗ trợ, khi không có gì vừa để mua.

## Giấy đỏ trong event storming đánh dấu điều gì?
- [x] Thắc mắc hoặc tranh cãi chưa giải quyết
- [ ] Sự kiện gây lỗi cần xử lý ngoại lệ
- [ ] Lệnh do người dùng thực hiện
- [ ] Ranh giới giữa hai ngữ cảnh
> Đó thường là sản phẩm giá trị nhất của buổi làm việc. Lỗi đã biết cách xử lý thì vẫn là sự kiện bình thường.

## Vì sao đi ngược từ sự kiện cuối về đầu?
- [x] Để lộ ra các bước còn thiếu
- [ ] Để tìm những sự kiện xảy ra đồng thời
- [ ] Để xác định ai chịu trách nhiệm từng bước
- [ ] Để rút ngắn số bước trong quy trình
> Câu hỏi "trước đó phải có gì" rất hiệu quả. Đi xuôi dễ bỏ sót vì ta kể theo thói quen.

## Bounded context là gì?
- [x] Phạm vi mà mỗi thuật ngữ có đúng một nghĩa
- [ ] Một service có database và API riêng
- [ ] Một nhóm bảng có khóa ngoại với nhau
- [ ] Một nhóm entity lưu trong cùng transaction
> Ngoài phạm vi đó, cùng một từ có thể mang nghĩa khác. Nhóm lưu cùng transaction là aggregate; service là cách triển khai.

## Tích hợp với hệ thống cũ có mô hình khó hiểu nên dùng gì?
- [x] Anti-corruption layer
- [ ] Conformist
- [ ] Shared kernel
- [ ] Open host service
> Lớp dịch giữ cho mô hình của mình sạch. Open host service là phía cung cấp mở API; bạn đang ở phía nhận.

## Luật nào của modular monolith hay bị vi phạm nhất?
- [x] Không đọc bảng của module khác
- [ ] Mỗi module chỉ có một aggregate
- [ ] Module không được gọi API của nhau
- [ ] Các module phải cùng số tầng
> Một câu JOIN chéo là một ranh giới đã mất. Gọi API công khai của nhau là được phép; ba điều kia không phải luật.

## Vì sao nên bắt đầu bằng modular monolith thay vì microservices?
- [x] Đổi ranh giới còn rẻ khi chưa hiểu hết nghiệp vụ
- [ ] Không cần chia ranh giới cho tới khi đội đủ lớn
- [ ] Chạy nhanh hơn vì mọi thứ dùng chung bộ nhớ
- [ ] Mỗi module vẫn triển khai được một cách độc lập
> Ranh giới sai qua mạng rất đắt để sửa. Modular monolith triển khai chung một khối, nhưng vẫn có ranh giới.

## Công ty giao hàng có lợi thế là thuật toán ghép tài xế. Đầu tư mô hình kỹ nhất vào đâu?
- [x] Ghép tài xế với đơn
- [ ] Theo dõi đơn thời gian thực
- [ ] Thanh toán và đối soát
- [ ] Quản lý hồ sơ tài xế
> Đó là subdomain cốt lõi. Theo dõi đơn quan trọng với khách nhưng công ty giao hàng nào cũng có.

## Đồng nghiệp đòi áp dụng aggregate cho mọi bảng để “làm DDD cho đúng”. Đáp thế nào?
- [x] Chỉ dùng ở nơi có quy tắc đáng bảo vệ
- [ ] Đồng ý, để cấu trúc mã được thống nhất
- [ ] Đồng ý, nhưng gộp vài bảng vào một aggregate
- [ ] Chỉ dùng cho bảng có nhiều hơn mười cột
> Chiến thuật là công cụ, không phải tiêu chuẩn bắt buộc. Thống nhất hình thức không bù được chi phí ở những bảng chỉ có thêm, sửa, xóa.

## Event storming lộ ra câu “Hồ sơ treo bao lâu thì tự hủy?” không ai biết. Nên làm gì?
- [x] Dán giấy đỏ, giao người hỏi và hạn
- [ ] Chọn tạm 30 ngày rồi đưa vào cấu hình
- [ ] Bỏ qua, vì trường hợp đó hiếm khi xảy ra
- [ ] Dừng buổi họp để gọi hỏi cho ra ngay
> Điểm nóng được theo dõi tới khi có câu trả lời. Chọn tạm mà không ghi lại thì con số đoán thành quy tắc thật.

## “Sản phẩm” với kho là kiện hàng có kích thước, với bán hàng là mục có giá. Thiết kế?
- [x] Hai mô hình ở hai ngữ cảnh, chung mã
- [ ] Một lớp có đủ trường, bên nào dùng phần nấy
- [ ] Một lớp cha chung, hai lớp con cho hai bên
- [ ] Hai lớp cùng đọc một bảng `products` chung
> Mỗi ngữ cảnh mô hình theo mối quan tâm của nó. Chung bảng thì đổi cột cho kho vẫn làm hỏng bán hàng.

## Mã xử lý đơn đầy các so sánh `status == "S3"` của đối tác. Cải thiện?
- [x] Dịch sang khái niệm của mình ở một lớp
- [ ] Đưa `"S3"` vào hằng số có tên rõ nghĩa
- [ ] Tạo bảng tra mã trạng thái trong database
- [ ] Viết chú thích ý nghĩa ở từng chỗ so sánh
> Anti-corruption layer gom việc dịch về một chỗ. Hằng số dễ đọc hơn nhưng mô hình trạng thái của đối tác vẫn nằm khắp mã.

## Hai đội cùng sửa một thư viện domain chung và liên tục làm hỏng nhau. Đang dùng kiểu quan hệ nào?
- [x] Shared kernel
- [ ] Customer/Supplier
- [ ] Conformist
- [ ] Partnership
> Phần chung đòi phối hợp chặt, nên giữ nhỏ. Partnership là hai đội cùng kế hoạch nhưng mỗi bên có mô hình riêng; ở đây chung cả mã.

## Module Orders truy vấn thẳng `inventory.stock`. Thay đổi nào đúng hướng?
- [x] Gọi API công khai của Inventory
- [ ] Tạo view chỉ đọc cho Orders dùng
- [ ] Cấp quyền chỉ đọc bảng đó cho Orders
- [ ] Chuyển bảng `stock` sang schema chung
> Mỗi module sở hữu dữ liệu của mình. Quyền chỉ đọc vẫn để Orders phụ thuộc vào cột của Inventory.

## Khởi đầu dự án, chưa rõ ranh giới. Kiến trúc nào dễ sửa sai nhất?
- [x] Modular monolith
- [ ] Microservices theo từng danh từ
- [ ] Một khối không chia module
- [ ] Serverless mỗi hàm một việc
> Dời ranh giới trong một tiến trình rẻ hơn nhiều. Khối không chia cũng dễ dời, nhưng không có ranh giới nào để biết mình sai.

## Ba service `ProductService`, `OrderService`, `CustomerService` luôn phải sửa cùng nhau. Vì sao?
- [x] Chia theo danh từ thay vì nghiệp vụ
- [ ] Vì chúng dùng chung một database
- [ ] Vì chưa có hợp đồng API rõ ràng
- [ ] Vì chưa dùng hàng đợi giữa chúng
> Một khả năng nghiệp vụ bị cắt qua nhiều nơi. Hàng đợi hay hợp đồng không giúp khi một nghiệp vụ vẫn trải qua cả ba.

## Chuyên gia nghe tên phương thức `HandleType2()` và không hiểu. Vi phạm điều gì?
- [x] Ngôn ngữ chung
- [ ] Bounded context
- [ ] Tính đóng gói
- [ ] Đơn trách nhiệm
> Mã nên dùng đúng từ của nghiệp vụ. Có thể hàm cũng làm nhiều việc, nhưng điều chuyên gia vướng là cái tên.

## Để giảm trùng lặp, đội đưa mọi DTO, helper, entity vào `Shared`. Hệ quả?
- [x] Mọi module dính vào nhau qua đó
- [ ] Mã gọn hơn và mỗi module dễ đổi hơn
- [ ] Các module chạy chậm vì phải nạp `Shared`
- [ ] Module nào cũng phải triển khai riêng lẻ
> Shared phình to là monolith thứ hai. Mã gọn thật, nhưng đổi một entity ở đó thì mọi module phải theo.

## Quy tắc trong tiếng Việt: “không nhận hồ sơ nếu mèo đang điều trị”. Ai chủ sở hữu thông tin “đang điều trị”?
- [x] Ngữ cảnh Chăm sóc, báo sang Nhận nuôi
- [ ] Ngữ cảnh Nhận nuôi, vì nơi đó dùng nó
- [ ] Cả hai, mỗi bên tự cập nhật bản của mình
- [ ] Một bảng trạng thái mèo trong `Shared`
> Một nguồn sự thật, bên kia nhận bản cần dùng. Bên dùng thông tin để ra quyết định không phải là bên tạo ra nó.

## Mua phần mềm kế toán ngoài, mô hình hóa đơn của họ lan dần vào mã xét duyệt hồ sơ. Nên làm gì?
- [x] Đặt lớp dịch ở biên, giữ mô hình của mình
- [ ] Đổi mô hình xét duyệt cho khớp với phần mềm đã mua
- [ ] Tự viết lại phần kế toán để có mô hình thống nhất
- [ ] Đưa các lớp của phần mềm kế toán vào thư mục Shared
> Mua phần chung là đúng, nhưng phần cốt lõi không nên nói bằng ngôn ngữ của món đồ mua về.

## Sau 6 tháng, module Adoptions và Matching luôn phải sửa cùng nhau và gọi nhau hàng chục lần. Kết luận?
- [x] Ranh giới đặt sai, nên gộp lại làm một
- [ ] Cần tách thành hai service để buộc chúng độc lập
- [ ] Cần thêm interface để giảm số lời gọi giữa hai bên
- [ ] Cần đưa phần hai bên dùng chung vào thư mục Shared
> Luôn đổi cùng nhau nghĩa là cùng một thứ. Ở modular monolith gộp lại còn rẻ; tách service sẽ đóng băng cái sai.

## Vì sao "một từ, một nghĩa" chỉ yêu cầu trong một bounded context, không phải toàn công ty?
- [x] Các phòng ban có nhu cầu thật sự khác nhau
- [ ] Vì mỗi ngữ cảnh dùng một ngôn ngữ lập trình riêng
- [ ] Vì công ty nhỏ thì không cần thống nhất từ ngữ làm gì
- [ ] Vì mã nguồn không thể chứa hai lớp trùng tên với nhau
> Ép một định nghĩa "khách hàng" cho mọi phòng thì được một mô hình ai cũng thấy gượng. Thống nhất trong phạm vi, dịch ở ranh giới.

## Contracts của Care chứa interface có 35 phương thức, Adoptions chỉ dùng 2. Vấn đề?
- [x] Mỗi phương thức là một lời hứa phải giữ
- [ ] Interface nhiều phương thức làm chương trình chạy chậm
- [ ] Adoptions buộc phải viết mã cho cả 35 phương thức đó
- [ ] Trình biên dịch không cho dùng một phần của interface
> Đưa ra ngoài rồi thì khó rút lại vì không biết ai đang dựa vào. Contracts nên lớn lên theo nhu cầu thật.

## Trong event storming, "Hồ sơ đã duyệt" nằm giữa hai nhóm giấy: xét duyệt và chăm sóc. Nó gợi ý điều gì?
- [x] Chỗ hai ngữ cảnh bàn giao cho nhau
- [ ] Hai nhóm phải gộp vì cùng dùng một sự kiện
- [ ] Sự kiện bị dán nhầm nên phải tách thành hai tờ
- [ ] Sự kiện này phải là một bảng dùng chung của hai bên
> Sự kiện nằm ở mép thường trở thành sự kiện tích hợp giữa hai module.

## Đồng nghiệp nói: "Dùng DDD thì phải có microservices". Phản hồi chính xác nhất?
- [x] Ranh giới mô hình không bắt buộc ranh giới triển khai
- [ ] Đúng, vì mỗi bounded context phải có server riêng của nó
- [ ] Đúng, vì chung tiến trình thì không giữ được ranh giới nào
- [ ] Sai, vì DDD chỉ dùng được cho ứng dụng một khối truyền thống
> DDD nói về mô hình. Triển khai chung hay riêng là quyết định vận hành, và ranh giới trong một tiến trình giữ được bằng Contracts, `internal` và quyền database.

## Phần "ghép mèo" là cốt lõi nhưng hiện chỉ có một câu SQL sắp theo ngày đăng. Nên hiểu thế nào?
- [x] Cốt lõi về giá trị, chưa cần mô hình phức tạp
- [ ] Phân loại sai, vì cốt lõi thì phải có nhiều quy tắc
- [ ] Phải viết aggregate ngay cho xứng với phần cốt lõi
- [ ] Nên mua giải pháp ghép có sẵn vì hiện còn đơn giản
> Loại subdomain nói nên đầu tư vào đâu; độ phức tạp của mã đi theo quy tắc đang có thật. Khi quy tắc xuất hiện thì mô hình hóa.

## Người mới hỏi "vì sao `Listing` và `Patient` không kế thừa chung lớp `Cat`?". Trả lời ngắn nhất?
- [x] Lớp cha chung sẽ buộc hai ngữ cảnh đổi cùng nhau
- [ ] C# không cho hai lớp ở hai dự án kế thừa cùng một lớp
- [ ] Kế thừa làm truy vấn database phải nối thêm nhiều bảng
- [ ] Hai lớp không có thuộc tính nào trùng tên với nhau cả
> Chúng có trường trùng tên nhưng đổi vì lý do khác nhau. Kế thừa chung là shared kernel trá hình.
