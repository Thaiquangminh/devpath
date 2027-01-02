---
title: Test tuần 2: Mô hình chiến thuật
---

## Đặc điểm nào đúng với value object?
- [x] Bất biến và so sánh theo giá trị
- [ ] Có id riêng và so sánh theo id
- [ ] Sửa được từng phần, so theo giá trị
- [ ] Bất biến và so sánh theo tham chiếu
> Đổi giá trị nghĩa là tạo đối tượng mới. So theo id là entity; sửa được từng phần thì mất bảo đảm hợp lệ.

## Điều gì quyết định ranh giới của aggregate?
- [x] Các bất biến phải đúng ngay sau mỗi transaction
- [ ] Các bảng có khóa ngoại nối với nhau
- [ ] Các dữ liệu thường được hiển thị cùng nhau
- [ ] Các lớp do cùng một đội phụ trách
> Điều gì được phép lệch vài giây thì không cần nằm chung. Khóa ngoại nói về liên hệ, không nói điều gì phải đúng cùng lúc.

## Aggregate tham chiếu aggregate khác bằng gì?
- [x] Id
- [ ] Đối tượng, nạp trễ khi cần
- [ ] Interface của aggregate kia
- [ ] Repository của aggregate kia
> Giữ đối tượng khiến ranh giới phình to. Nạp trễ vẫn cho phép sửa xuyên ranh giới trong một transaction.

## Đơn hàng nên giữ gì về giá sản phẩm?
- [x] Bản chụp giá lúc mua
- [ ] Id sản phẩm để tra giá hiện tại
- [ ] Tham chiếu tới dòng giá mới nhất
- [ ] Phần trăm giảm so với giá hiện tại
> Đổi giá sau này không được làm đổi đơn cũ. Tra giá hiện tại thì hóa đơn năm ngoái đổi theo bảng giá hôm nay.

## Quy tắc cần dữ liệu của hai aggregate nên đặt ở đâu?
- [x] Domain service dạng hàm thuần
- [ ] Aggregate được sửa sau cùng
- [ ] Domain service có tiêm repository
- [ ] Application service của use case
> Nạp dữ liệu trước rồi truyền vào. Domain service tiêm repository vẫn chạy nhưng quy tắc dính I/O, khó kiểm thử.

## Bảo đảm mỗi mèo chỉ có một hồ sơ được duyệt, cách đơn giản và chắc nhất?
- [x] Unique index có điều kiện trong database
- [ ] `SELECT` kiểm tra trước rồi `UPDATE`
- [ ] Khóa lạc quan trên từng hồ sơ
- [ ] Kiểm tra trong phương thức `Approve`
> SELECT trước không an toàn khi hai người duyệt cùng lúc. Khóa lạc quan theo hồ sơ không giúp, vì hai người sửa hai hồ sơ khác nhau.

## Vì sao không phát thẳng domain event ra module khác?
- [x] Mô hình bên trong sẽ thành hợp đồng công khai khó đổi
- [ ] Module khác có thể không đọc được kiểu của nó
- [ ] Domain event chỉ tồn tại trong một transaction
- [ ] Broker giới hạn kích thước của mỗi sự kiện
> Hãy dịch sang integration event. Không phải không gửi được, mà gửi rồi thì khó đổi lại.

## Email xác nhận sau khi duyệt nên gửi theo cách nào?
- [x] Ghi outbox trong transaction rồi gửi sau
- [ ] Gửi trong transaction, lỗi thì hoàn tác việc duyệt
- [ ] Gửi ngay sau khi commit trong cùng request
- [ ] Gửi bằng `Task.Run` để không phải chờ
> Máy chủ mail hỏng không được làm hỏng việc duyệt. Gửi sau commit hay `Task.Run` đều mất email nếu tiến trình tắt giữa chừng.

## Phương thức `Charge(string customerId, string orderId, decimal amount)` hay bị truyền lộn hai mã. Cải thiện?
- [x] Dùng kiểu `CustomerId` và `OrderId`
- [ ] Gộp hai mã vào một kiểu `EntityId`
- [ ] Kiểm tra hai mã khác nhau khi chạy
- [ ] Đặt `using CustomerId = System.String`
> Hai kiểu riêng khiến truyền lộn bị chặn ngay lúc biên dịch. Bí danh `using` chỉ là tên khác của `string`, trình biên dịch vẫn cho truyền lộn.

## Aggregate `Customer` chứa mọi đơn hàng 10 năm. Vấn đề đầu tiên?
- [x] Nạp nặng và xung đột khi ghi
- [ ] Không xóa được khách đã có đơn
- [ ] Đơn cũ bị tính lại theo giá mới
- [ ] Truy vấn đơn phải qua hai bảng
> Giữ aggregate nhỏ, đơn hàng tham chiếu bằng id. Thêm một đơn mới cũng phải nạp 10 năm lịch sử.

## “Tổng các dòng phải bằng tổng đơn” gợi ý thiết kế nào?
- [x] Đơn và dòng chung một aggregate
- [ ] Sự kiện cập nhật tổng sau mỗi dòng
- [ ] Domain service cộng lại mỗi đêm
- [ ] Trigger tính tổng ở hai aggregate
> Bất biến đúng ngay thì nằm chung ranh giới. Dùng sự kiện thì có khoảng thời gian tổng sai, trái với “phải bằng”.

## Duyệt hồ sơ xong phải cập nhật thống kê trại, trễ được vài phút. Cách nào?
- [x] Sự kiện qua outbox
- [ ] Cùng transaction với hồ sơ
- [ ] Gọi HTTP sang module thống kê
- [ ] Đưa thống kê vào aggregate hồ sơ
> Không phải bất biến nên được phép trễ. Cùng transaction thì mọi lượt duyệt tranh nhau dòng thống kê của trại.

## Quy tắc “tối đa 2 hồ sơ đang mở mỗi người” và hai request tới cùng lúc. Chỉ đếm trước rồi ghi thì sao?
- [x] Cả hai cùng qua và vượt giới hạn
- [ ] Request sau chờ request đầu xong rồi đếm
- [ ] Database tự hoàn tác request đến sau
- [ ] Cả hai thấy đủ 2 nên cùng bị từ chối
> Cần ràng buộc hoặc khóa ở database. Ở mức `READ COMMITTED`, hai câu đếm không khóa nhau nên cùng thấy số cũ.

## Lập trình viên viết use case quên gọi phát sự kiện sau khi lưu. Thiết kế nào ngăn được?
- [x] Repository ghi sự kiện khi lưu
- [ ] Thêm mục nhắc vào checklist review
- [ ] Aggregate tự gửi khi đổi trạng thái
- [ ] Lớp nền có hàm `Publish` để gọi
> Đường lưu duy nhất lo việc đó. Hàm có sẵn vẫn phải nhớ gọi, đúng là lỗi đang gặp.

## Factory `Adoption.Request` và hàm dựng lại từ database khác nhau thế nào?
- [x] Chỉ factory chạy quy tắc tạo mới
- [ ] Chỉ hàm dựng lại được phép đặt id
- [ ] Hàm dựng lại phải kiểm chặt hơn
- [ ] Chúng như nhau, chỉ khác tên gọi
> Dữ liệu cũ có thể hợp lệ theo luật cũ. Dựng lại mà kiểm theo luật mới thì hồ sơ cũ không mở ra được nữa.

## Application service có `if (order.Total > 50_000_000 && !order.ManagerApproved)`. Nên chuyển đi đâu?
- [x] Phương thức của aggregate đơn hàng
- [ ] Validator của request tạo đơn
- [ ] Domain service về đơn hàng
- [ ] Middleware kiểm tra phân quyền
> Đó là quy tắc nghiệp vụ trên trạng thái của đơn. Chỉ cần dữ liệu của chính đơn nên không cần domain service.

## Value object `Weight` có đơn vị. Lợi ích so với `double`?
- [x] Không cộng nhầm gram với kilogram
- [ ] Tính toán nhanh hơn `double`
- [ ] Hiển thị đúng định dạng địa phương
- [ ] Lưu vào database ít cột hơn
> Đơn vị đi cùng số nên lỗi nhầm bị chặn. Thường phải lưu thêm đơn vị nên không ít cột hơn.

## Handler gửi email chạy trong transaction, máy chủ thư chậm 30 giây. Hậu quả?
- [x] Giữ khóa lâu và kéo chậm việc chính
- [ ] Email bị gửi lặp vì hết thời gian chờ
- [ ] Transaction tự commit rồi mới gửi thư
- [ ] Chỉ request đó chậm, còn lại bình thường
> I/O ngoài không nên nằm trong transaction. Các request khác đụng cùng dòng cũng phải chờ, và kết nối bị chiếm.

## `AdoptionApproved` được ghi trong aggregate nhưng lưu thất bại. Sự kiện nên ra sao?
- [x] Không được phát đi
- [ ] Vẫn phát, vì aggregate đã ghi nhận
- [ ] Phát kèm cờ báo việc lưu thất bại
- [ ] Giữ lại để phát ở lần lưu sau
> Sự kiện chỉ có nghĩa khi thay đổi được commit. Lần sau phải nạp lại aggregate và chạy lại use case, sự kiện cũ bị bỏ.

## Hai người nghiệp vụ nói quy tắc duyệt khác nhau giữa các trại. Mã nên phản ánh thế nào?
- [x] Policy rõ ràng được chọn theo trại
- [ ] Lấy quy tắc chặt nhất cho mọi trại
- [ ] `if` theo mã trại ở những chỗ khác nhau
- [ ] Cột `rule_type` để giao diện xử lý
> Sự khác biệt là khái niệm nghiệp vụ, nên đặt tên. Lấy luật chặt nhất là tự đổi nghiệp vụ của các trại còn lại.

## Kiểu `CatId` bọc `Guid`, API JSON trả về `{"catId": {"value": "…"}}` làm giao diện hỏng. Sửa ở đâu?
- [x] Ở lớp chuyển đổi JSON hoặc DTO của biên API
- [ ] Bỏ `CatId` và quay lại dùng `Guid` ở mọi nơi
- [ ] Sửa giao diện để đọc thêm một tầng `value` nữa
- [ ] Đổi `CatId` thành `class` để JSON tự bỏ một tầng
> Hình dạng JSON là chuyện của biên. Không nên để cách hiển thị quyết định kiểu trong domain.

## Aggregate `Cat` có `ApplicationIds` là danh sách mã 3.000 hồ sơ từng nộp. Quy tắc nào của mèo dùng nó?
- [x] Không có, nên bỏ danh sách này khỏi aggregate
- [ ] Có, vì mèo phải biết hết các hồ sơ của chính nó
- [ ] Có, vì tham chiếu bằng id thì không tốn chi phí gì
- [ ] Không có, nên đổi danh sách mã thành danh sách hồ sơ
> Aggregate chỉ giữ thứ cần để ra quyết định. "Hồ sơ của mèo này" là câu truy vấn, không phải trạng thái của mèo.

## Hai value object `DateRange` khác nhau ở `To`, một bên là ngày cuối tính cả, một bên không tính. Hậu quả?
- [x] Lệch một ngày ở những chỗ rất khó thấy
- [ ] Trình biên dịch báo lỗi vì hai kiểu trùng tên
- [ ] Hai khoảng không bao giờ so sánh được với nhau
- [ ] Database từ chối lưu vì sai định dạng ngày tháng
> Chọn một quy ước (nửa mở) cho cả hệ thống, và chỉ đổi sang cách nói "đến hết ngày" ở giao diện.

## "Mỗi người tối đa 2 hồ sơ đang mở." Cách nào giữ được luật khi có request đồng thời?
- [x] Khóa dòng của người đó rồi mới đếm và ghi
- [ ] Đếm hai lần liên tiếp trước khi ghi hồ sơ mới
- [ ] Kiểm tra ở giao diện và khóa nút sau khi bấm
- [ ] Đếm trong domain service vì hàm thuần chạy nhanh hơn
> Phải có thứ khiến hai request xếp hàng: khóa dòng, aggregate riêng có phiên bản, hoặc mức cô lập serializable. Đếm hai lần vẫn có khe hở.

## Kiểm thử của `Approve` phải dựng 7 đối tượng giả. Nói lên điều gì về thiết kế?
- [x] Quyết định đang trộn lẫn với việc nạp dữ liệu
- [ ] Cần thư viện tạo đối tượng giả mạnh hơn
- [ ] Kiểm thử domain luôn cần đối tượng giả
- [ ] Cần chuyển sang kiểm thử qua giao diện
> Theo kiểu bánh kẹp, phần quyết định chỉ nhận dữ liệu đã nạp nên không cần giả thứ gì.

## Xóa một mèo thì hồ sơ của nó phải đóng. Lập trình viên đặt `ON DELETE CASCADE`. Điều gì mất?
- [x] Quy tắc đóng hồ sơ và sự kiện báo cho người nộp
- [ ] Khả năng tạo lại mèo mới có cùng tên với mèo đã xóa
- [ ] Tính nhất quán, vì cascade chạy ở ngoài transaction chính
- [ ] Hiệu năng, vì cascade luôn phải quét hết mọi bảng liên quan
> Cascade xóa dòng trong im lặng: không lý do, không thông báo. Trong nghiệp vụ thường cũng không có "xóa", mà là "mèo rời trại".

## Domain event `CatReserved` được đặt trong Contracts để module khác nghe trực tiếp. Cần sửa gì?
- [x] Dịch sang một sự kiện tích hợp riêng
- [ ] Không cần, vì Contracts là nơi để mọi sự kiện
- [ ] Chuyển module khác vào chung module để nghe được
- [ ] Thêm số phiên bản vào domain event rồi giữ nguyên
> Sự kiện nội bộ phải đổi tự do theo mô hình. Bản công khai chỉ có kiểu đơn giản và đổi theo luật tương thích.

## Cần thêm bước "phỏng vấn" giữa nộp và duyệt. Thiết kế có sơ đồ trạng thái trong aggregate thì sửa thế nào?
- [x] Thêm trạng thái và phương thức, sửa luật duyệt
- [ ] Thêm một cột `bool` ở bảng và kiểm tra ở giao diện
- [ ] Thêm điều kiện vào từng Controller có gọi tới duyệt
- [ ] Thêm một bảng phỏng vấn, còn quy tắc duyệt giữ nguyên
> Luật chuyển trạng thái nằm một chỗ nên thay đổi cũng nằm một chỗ, và kiểm thử cũ chỉ ra ngay các luồng bị ảnh hưởng.
