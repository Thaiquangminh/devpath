---
title: Test tuần 2: Xử lý và phân tích dữ liệu
---

## Vì sao đọc CSV có số điện thoại bằng kiểu chữ?
- [x] Để không mất số 0 ở đầu
- [ ] Để tìm kiếm số nhanh hơn
- [ ] Vì số điện thoại quá dài cho kiểu `int64`
- [ ] Để giữ dấu phân cách nghìn
> Tự đoán kiểu sẽ biến 090… thành số.

## Doanh thu tăng gấp đôi sau khi JOIN bảng khách hàng. Nguyên nhân hay gặp nhất?
- [x] Khóa ở bảng khách bị trùng
- [ ] Khóa ở bảng đơn hàng có giá trị trống
- [ ] Kiểu `inner` tự nhân đôi dòng khớp
- [ ] Hai cột khóa khác tên nhau
> Mỗi dòng đơn bị nhân theo số dòng khách trùng.

## Cột thu nhập thiếu 20%, chủ yếu ở người thu nhập cao. Nên làm gì?
- [x] Thêm cột đánh dấu bị thiếu và xử lý riêng
- [ ] Điền trung bình thu nhập của mọi người
- [ ] Xóa mọi dòng thiếu thu nhập
- [ ] Điền 0 cho các dòng thiếu
> Bản thân việc thiếu đã mang thông tin.

## Hai chuỗi 'Huế' nhìn y hệt nhưng so sánh khác nhau. Vì sao?
- [x] Khác dạng chuẩn hóa Unicode
- [ ] Một chuỗi có BOM ở đầu file
- [ ] Khác encoding giữa UTF-8 và ASCII
- [ ] Python so chuỗi theo địa chỉ bộ nhớ
> Đưa về cùng một dạng NFC trước khi so.

## Hàm cửa sổ khác GROUP BY ở điểm nào?
- [x] Giữ nguyên từng dòng
- [ ] Gộp nhanh hơn trên bảng lớn
- [ ] Không cần chia nhóm bằng `PARTITION BY`
- [ ] Lọc được ngay trong `WHERE`
> GROUP BY gộp nhiều dòng thành một.

## Lấy đơn mới nhất của mỗi khách bằng SQL thì dùng gì?
- [x] row_number() theo khách, sắp ngày giảm dần, lọc = 1
- [ ] `GROUP BY` khách rồi lấy `max` của mọi cột
- [ ] `ORDER BY ngay DESC LIMIT 1`
- [ ] `rank()` trên toàn bảng theo ngày, lọc = 1
> Bọc trong CTE rồi mới lọc được.

## Pipeline 'chạy lại không sai' cần gì?
- [x] Upsert theo khóa hoặc ghi đè theo phân vùng
- [ ] Chạy job đúng một lần nhờ lịch cron
- [ ] Xóa toàn bộ bảng đích rồi chỉ nạp phần mới
- [ ] Ghi log mỗi lần chạy để đối chiếu
> Chạy hai lần vẫn ra cùng kết quả.

## Vì sao tải tăng dần nên lùi mốc lại vài phút?
- [x] Để không bỏ sót dòng được ghi muộn
- [ ] Để giảm tải cho database nguồn
- [ ] Để tránh ghi trùng dòng đã tải
- [ ] Để bù chênh lệch múi giờ giữa hai máy
> Phần trùng do lấy lùi được upsert xử lý.

## Biểu đồ cột có trục bắt đầu từ 90 gây ra điều gì?
- [x] Phóng đại khác biệt
- [ ] Che mất giá trị lớn nhất
- [ ] Làm cột không xếp được theo thứ tự
- [ ] Đổi đơn vị của trục tung
> Mắt so chiều dài cột nên trục phải từ 0.

## Thưởng nhân viên theo số ticket đóng, ticket bị đóng khi chưa xong. Đó là minh họa của?
- [x] Định luật Goodhart
- [ ] Nghịch lý Simpson
- [ ] Thiên lệch sống sót
- [ ] Hồi quy về trung bình
> Chỉ số thành mục tiêu thì thôi là thước đo tốt.

## Cột "ngày hủy" trống ở 90% đơn. Có nên bỏ cột?
- [x] Không, trống nghĩa là đơn chưa hủy
- [ ] Có, thiếu quá nửa thì vô dụng
- [ ] Có, sau khi ghi tỉ lệ thiếu
- [ ] Không, nhưng phải điền ngày trung vị

> Hỏi vì sao thiếu trước khi xử lý.

## Bảng có cột `doanh_thu_t1` tới `doanh_thu_t12`. Vì sao nên `melt`?
- [x] Để nhóm và lọc theo tháng như một cột
- [ ] Để bảng ít dòng hơn và tải nhanh
- [ ] Để mỗi tháng có một kiểu dữ liệu riêng
- [ ] Để `merge` được mà không cần khóa

> Dạng tidy: mỗi thuộc tính một cột.

## Trung bình trượt 7 ngày nhưng ngày không có đơn thì không có dòng. Sửa?
- [x] Ghép với bảng lịch trước khi tính
- [ ] Đổi `ROWS` thành `ORDER BY` giảm dần
- [ ] Chia tổng cho 7 bất kể có dòng nào
- [ ] Tăng cửa sổ lên 14 dòng

> `ROWS` đếm dòng chứ không đếm ngày.

## Đếm phễu chỉ kiểm "có xem, có thêm giỏ, có mua". Sai ở đâu?
- [x] Không xét thứ tự thời gian các bước
- [ ] Đếm theo người thay vì theo lượt
- [ ] Không chia ra theo từng thiết bị
- [ ] Thiếu khoảng tin cậy ở mỗi bước

> Người mua trước rồi mới xem không đi qua phễu.

## Tổng người dùng tăng đều nhưng doanh thu đứng yên. Bảng nào lộ vấn đề?
- [x] Giữ chân theo nhóm bắt đầu
- [ ] Bảng tổng đăng ký lũy kế
- [ ] Phễu đăng ký của tuần này
- [ ] Cây chỉ số của lượt truy cập

> Người mới vào bù cho người cũ rời đi.

## Lọc đơn ngày 24/12 sao cho không sót giây cuối?
- [x] `>= '24/12' AND < '25/12'`
- [ ] `BETWEEN '24/12' AND '24/12 23:59'`
- [ ] `<= '24/12'`
- [ ] `= '24/12'`

> Khoảng nửa mở lấy trọn ngày. (Ngày viết tắt cho gọn.)

## Giao dịch commit muộn mang `cap_nhat_luc` cũ hơn mốc. Hậu quả nếu không xử lý?
- [x] Dòng đó không bao giờ được tải
- [ ] Dòng đó được tải hai lần liên tiếp
- [ ] Mốc tự lùi về để lấy lại
- [ ] Job dừng và báo lỗi thứ tự

> Lấy lùi một khoảng rồi bỏ trùng.

## Upsert không so thời gian cập nhật, chạy bù dữ liệu cũ. Rủi ro?
- [x] Bản cũ ghi đè lên bản mới hơn
- [ ] Sinh ra hai dòng cùng khóa
- [ ] Job lỗi vì vi phạm khóa chính
- [ ] Dữ liệu cũ bị bỏ qua âm thầm

> Thêm điều kiện chỉ ghi đè khi bản đến mới hơn.

## Muốn chặn thẻ gian lận ngay lúc thanh toán. Batch hay streaming?
- [x] Streaming hoặc xử lý ngay khi gọi
- [ ] Batch chạy mỗi đêm
- [ ] Batch chạy mỗi giờ
- [ ] ELT vào lớp bronze rồi báo sáng hôm sau

> Quyết định cần trong vài giây.

## Biểu đồ doanh thu tháng này (mới 10 ngày) cạnh các tháng đủ. Sửa?
- [x] Đánh dấu chưa đủ tháng hoặc so cùng 10 ngày
- [ ] Nhân doanh thu 10 ngày đầu với 3 để ước cả tháng
- [ ] Đổi sang biểu đồ tròn theo tháng
- [ ] Cắt trục tung để cột cao lên

> Nếu không sẽ trông như tụt dốc.

## Hai định nghĩa "người dùng hoạt động" cho hai con số khác nhau. Cách chữa?
- [x] Viết một định nghĩa và tính ở một chỗ
- [ ] Lấy trung bình của hai con số
- [ ] Chọn con số lớn hơn để báo cáo
- [ ] Để mỗi đội dùng định nghĩa của mình

> Chỉ số phải có định nghĩa rõ, một nguồn.

## Doanh thu = lượt truy cập × tỉ lệ mua × giá trị đơn giảm 10%. Làm gì?
- [x] Xem nhánh nào trong ba nhánh giảm
- [ ] Giảm giá để tăng tỉ lệ mua ngay
- [ ] Tăng quảng cáo để bù lượt truy cập
- [ ] Đổi công thức tính doanh thu

> Cây chỉ số chỉ ra chỗ cần đào.

## Đội điền trung vị vào cột tiền thiếu rồi báo cáo tổng doanh thu cho kế toán. Vấn đề?
- [ ] Điền trung vị làm số đơn bị đếm thêm lần nữa
- [ ] pandas không cho điền trung vị vào cột tiền
- [x] Tổng chứa số đoán mà người đọc tưởng là thật
- [ ] Trung vị làm tổng luôn thấp hơn doanh thu thật
> Điền để phân tích có thể được, nhưng sổ sách phải ghi rõ đơn chưa rõ tiền.

## Lọc `WHERE rn = 1` ngay trong câu có `row_number()` bị lỗi. Vì sao?
- [x] `WHERE` chạy trước khi hàm cửa sổ được tính
- [ ] `row_number()` chỉ dùng được cùng `GROUP BY`
- [ ] `rn` phải được khai báo trước ở mệnh đề `FROM`
- [ ] Hàm cửa sổ chỉ trả giá trị sau khi `LIMIT`
> Bọc trong CTE hoặc truy vấn con rồi lọc bên ngoài.

## Pipeline nhận ngày xử lý làm tham số thay vì gọi `now()`. Được gì?
- [ ] Chạy nhanh hơn vì không phải hỏi giờ hệ thống
- [ ] Không cần khử trùng khi chạy lại nhiều lần nữa
- [x] Chạy bù một ngày cũ cho đúng kết quả ngày đó
- [ ] Tự chuyển dữ liệu về đúng múi giờ Việt Nam
> Đầu ra chỉ phụ thuộc tham số và dữ liệu. Khử trùng vẫn cần như cũ.

## Báo cáo theo tháng đăng ký: nhóm tháng 6 có `m2` bằng 0 khi dữ liệu dừng ở cuối tháng 6. Sửa?
- [ ] Lấy `m2` của nhóm trước điền tạm vào ô đó
- [ ] Giữ 0 vì đúng là chưa ai quay lại cả
- [ ] Bỏ hẳn nhóm tháng 6 ra khỏi bảng giữ chân
- [x] Để trống ô của những tháng chưa diễn ra
> 0% nghĩa là đã hết tháng mà không ai quay lại. Nhóm này vẫn có `m0` để xem.

## Muốn đọc 3 cột từ file 50 cột, 20 GB, trên laptop. Cách hợp lý?
- [ ] Đọc cả file bằng pandas rồi mới bỏ cột thừa
- [x] Đổi sang Parquet hoặc đọc bằng DuckDB
- [ ] Mở bằng Excel rồi xóa các cột không cần
- [ ] Dựng một cụm máy để chia file ra xử lý
> Lưu theo cột cho phép chỉ đọc 3 cột. Chưa cần tới cụm máy.

## Đơn commit muộn 20 phút, pipeline lùi mốc 10 phút. Chuyện gì xảy ra và ai phát hiện?
- [ ] Pipeline báo lỗi vì giờ của đơn cũ hơn mốc
- [ ] Đơn được lấy ở lần chạy sau nhờ khoảng lùi mốc
- [x] Đơn bị sót, chỉ đối soát với nguồn mới thấy
- [ ] Đơn được lấy hai lần rồi upsert khử trùng
> Khoảng lùi nhỏ hơn độ trễ thì đơn nằm ngoài cửa sổ đọc mãi mãi.

## Biểu đồ đường doanh thu có hai trục tung khác đơn vị để "thấy tương quan". Rủi ro?
- [x] Chỉnh thang đo là tạo được mối liên hệ tùy ý
- [ ] Hai đơn vị khác nhau làm thư viện vẽ bị lỗi
- [ ] Người xem không đọc được hai đường cùng lúc
- [ ] Biểu đồ đường bắt buộc trục phải bắt đầu từ 0
> Hai trục co giãn độc lập nên hai đường muốn trùng hay ngược đều được.

## Chỉ số "số bài học được mở" được đặt làm mục tiêu thưởng. Điều dễ xảy ra?
- [ ] Chỉ số ngừng tăng vì không ai quan tâm tới
- [x] Người ta mở bài cho đủ số mà không học
- [ ] Người học học kỹ hơn vì được khuyến khích
- [ ] Số bài hoàn thành tự tăng theo cùng tỉ lệ
> Định luật Goodhart. Cần một chỉ số đối trọng, ví dụ tỉ lệ làm đúng bài kiểm tra.
