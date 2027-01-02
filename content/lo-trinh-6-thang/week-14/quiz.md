---
title: Test tuần 14: Docker và môi trường triển khai
---

## Image khác container?
- [x] Image là mẫu, container là tiến trình chạy từ mẫu
- [ ] Image là bản đang chạy, container là tệp đóng gói
- [ ] Image chứa dữ liệu ghi thêm, container chỉ đọc
- [ ] Image chạy trên host, container chạy trong máy ảo riêng
> Một image chạy được nhiều container. Container mới là thứ đang chạy và có lớp ghi; image chỉ đọc. Container cũng không phải máy ảo riêng.

## Lợi ích của multi-stage build?
- [x] Image cuối chỉ chứa phần cần chạy
- [ ] Image cuối giữ cả SDK để build lại được
- [ ] Các stage chạy song song thành nhiều container
- [ ] Mỗi stage thành một layer đều nằm trong image cuối
> Nhỏ và ít bề mặt tấn công. SDK của stage build không vào image cuối, và layer của stage trước cũng vậy.

## Dữ liệu PostgreSQL trong container giữ lại bằng gì?
- [x] Volume
- [ ] Lớp ghi của container
- [ ] Một layer mới của image
- [ ] Thẻ (tag) của image
> Xóa container không mất volume. Lớp ghi mất theo container; layer và thẻ của image không nhận dữ liệu lúc chạy.

## Trong docker compose, API gọi DB bằng host nào?
- [x] Tên service của DB
- [ ] `localhost` kèm cổng
- [ ] IP của máy host
- [ ] Tên image của DB
> Compose có DNS nội bộ. `localhost` trỏ về chính container API, tên image không phải tên trong DNS.

## depends_on đơn thuần có đảm bảo DB sẵn sàng không?
- [x] Không, cần healthcheck với condition
- [ ] Có, chờ tới khi nhận kết nối
- [ ] Có, nếu image có `EXPOSE`
- [ ] Không, cần thêm `restart: always`
> Container khởi động chưa phải dịch vụ sẵn sàng. `EXPOSE` không kiểm gì và `restart` chỉ chạy lại tiến trình chết, không chờ DB nghe cổng.

## Cấu hình theo môi trường nên đặt ở đâu?
- [x] Biến môi trường hoặc kho cấu hình
- [ ] Trong `appsettings.json` đóng cùng image
- [ ] Trong `ARG` của Dockerfile lúc build
- [ ] Trong nhánh Git riêng cho môi trường
> Một image, nhiều môi trường. Đóng cấu hình vào image, `ARG` hay nhánh riêng đều buộc mỗi môi trường một bản build.

## Reverse proxy thường làm gì?
- [x] Kết thúc TLS và chuyển tiếp request
- [ ] Chạy mã nghiệp vụ thay cho API
- [ ] Lưu phiên và dữ liệu người dùng
- [ ] Build và phát hành image mới
> Ví dụ Nginx, Caddy, ALB. Proxy không chạy nghiệp vụ, không giữ dữ liệu người dùng và không build.

## CI pipeline tối thiểu gồm?
- [x] Build và chạy test mỗi lần đẩy code
- [ ] Build và deploy thẳng khi đẩy code
- [ ] Chạy linter và chờ người duyệt
- [ ] Đóng image và gắn thẻ `latest`
> Phát hiện lỗi sớm. Deploy hay gắn `latest` mà không chạy test thì không bắt được lỗi; linter không thay test.

## Image khác container thế nào?
- [x] Image là bản đóng gói, container là bản đang chạy
- [ ] Image là container đã dừng, chờ chạy lại
- [ ] Image chứa cấu hình, còn container chỉ chứa dữ liệu
- [ ] Image là một volume chỉ đọc dùng chung
> Một image tạo được nhiều container. Container đã dừng vẫn là container; image mới là khuôn chứa cả mã lẫn cấu hình mặc định.

## Trong -p 8080:80, số nào là cổng trên host?
- [x] 8080
- [ ] 80
- [ ] Cả hai số
- [ ] Không số nào
> Cú pháp là host:container. 80 là cổng bên trong container.

## Muốn dữ liệu database sống qua việc xóa container thì dùng gì?
- [x] Volume
- [ ] Bind vào `/tmp`
- [ ] Lớp ghi riêng
- [ ] `docker commit`
> Lớp ghi của container mất khi xóa. `/tmp` có thể bị dọn, lớp ghi mất theo container, `docker commit` không lấy dữ liệu trong volume.

## Trong Compose, service api kết nối database ở service db bằng host nào?
- [x] db
- [ ] `localhost`
- [ ] `service_db`
- [ ] `127.0.0.1`
> Các service gọi nhau bằng tên service. `localhost` và `127.0.0.1` là chính container api; `service_db` không phải tên đã khai.

## depends_on thông thường không đảm bảo điều gì?
- [x] DB đã sẵn sàng nhận kết nối
- [ ] Container DB được khởi động trước
- [ ] Container DB nằm cùng một mạng
- [ ] Thứ tự tắt ngược với thứ tự bật
> Cần healthcheck và condition service_healthy. Thứ tự khởi động và mạng chung vẫn được bảo đảm; chỉ việc sẵn sàng là không.

## Lệnh docker compose down -v khác down ở điểm nào?
- [x] Xóa cả named volume
- [ ] Xóa cả image đã build
- [ ] Xóa cả file `.env`
- [ ] Chỉ dừng, không xóa container
> Cẩn thận vì mất dữ liệu. `-v` không đụng tới image hay `.env`, và container vẫn bị xóa như `down` thường.

## Lợi ích chính của multi-stage build là gì?
- [x] Image chạy nhỏ, không kèm SDK
- [ ] Build nhanh hơn vì bỏ được cache
- [ ] Một image chạy được mọi kiến trúc
- [ ] Test tự chạy trước khi phát hành
> Chỉ chép kết quả publish sang runtime. Nhiều stage không tự làm build nhanh, không tạo đa kiến trúc và không tự chạy test.

## Vì sao chép file .csproj và restore trước khi chép mã nguồn?
- [x] Tận dụng cache layer khi chỉ đổi code
- [ ] Để mã nguồn không lọt vào image
- [ ] Vì `restore` cần mạng còn build thì không
- [ ] Để giảm số layer của image cuối
> Layer restore chỉ chạy lại khi dependency đổi. Mã nguồn vẫn được chép ở bước sau; mục đích là cache, không phải giấu mã hay bớt layer.

## .dockerignore dùng để làm gì?
- [x] Loại file khỏi build context
- [ ] Loại file khỏi Git trước khi commit
- [ ] Xóa file khỏi image sau khi build
- [ ] Ẩn biến môi trường lúc chạy
> Ví dụ bin, obj, .git. Nó không ảnh hưởng Git, không xóa gì sau build và không tác động lúc chạy.

## Vì sao nên chạy container bằng user không phải root?
- [x] Giảm thiệt hại nếu bị chiếm quyền
- [ ] Để container khởi động nhanh hơn
- [ ] Vì root không mở được cổng cao
- [ ] Để image nhỏ đi đáng kể
> Nguyên tắc quyền tối thiểu. Quyền của user không làm khởi động nhanh hay image nhỏ; non-root thậm chí không mở được cổng thấp ở một số môi trường.

## Trong .NET, nguồn cấu hình nào thường ghi đè appsettings.json?
- [x] Biến môi trường
- [ ] `launchSettings.json` trên server
- [ ] `appsettings.Development.json`
- [ ] Giá trị mặc định trong lớp options
> Nguồn nạp sau ghi đè nguồn trước. `launchSettings.json` chỉ dùng khi chạy ở máy phát triển; mặc định trong lớp options bị mọi nguồn cấu hình đè.

## Fail fast với cấu hình nghĩa là gì?
- [x] Thiếu cấu hình bắt buộc thì dừng lúc khởi động
- [ ] Thiếu khóa thì dùng giá trị mặc định và ghi log
- [ ] Lỗi cấu hình trả 500 ở request đầu cần tới
- [ ] Tự khởi động lại cho tới khi cấu hình đủ
> Lỗi lộ ra sớm, lúc deploy. Dùng mặc định hay đợi tới request đầu là giấu lỗi; vòng khởi động lại không bổ sung cấu hình.

## Vì sao một image nên chạy được ở mọi môi trường?
- [x] Thứ đã test chính là thứ được deploy
- [ ] Để khỏi phải quản lý cấu hình nữa
- [ ] Để mọi môi trường dùng chung database
- [ ] Để registry đỡ tốn dung lượng lưu trữ
> Chỉ cấu hình bên ngoài thay đổi. Mỗi môi trường vẫn cần cấu hình và database riêng; tiết kiệm registry chỉ là phụ.

## Reverse proxy thường đảm nhận việc gì?
- [x] Kết thúc TLS và định tuyến request
- [ ] Chạy migration cho database
- [ ] Sinh mã JWT cho người dùng
- [ ] Co giãn số bản sao của API
> Còn nén, cache tĩnh, giới hạn. Migration, cấp JWT hay co giãn thuộc ứng dụng và nền tảng điều phối.

## HSTS yêu cầu trình duyệt làm gì?
- [x] Chỉ dùng HTTPS với site này
- [ ] Chuyển HTTP sang HTTPS ở server
- [ ] Từ chối cookie không có `Secure`
- [ ] Kiểm chứng chỉ theo mã đã ghim
> Chống hạ cấp xuống HTTP. Chuyển hướng ở server, cờ `Secure` và ghim chứng chỉ là các cơ chế khác.

## Vì sao chỉ tin X-Forwarded-For từ proxy đã biết?
- [x] Client có thể tự giả header này
- [ ] Vì header này làm request chậm đi
- [ ] Vì proxy lạ sẽ mã hóa header đó
- [ ] Vì header chỉ hợp lệ trên HTTP/2
> Tin bừa thì rate limit theo IP bị qua mặt. Header này không làm chậm, không bị mã hóa riêng và dùng được ở mọi phiên bản HTTP.

## CI có mục tiêu chính là gì?
- [x] Phát hiện lỗi sớm ở mỗi thay đổi
- [ ] Tự động đưa code lên production
- [ ] Thay thế hẳn việc review code
- [ ] Giữ lịch sử commit cho thẳng
> Giữ nhánh chính luôn xanh. CI không tự deploy, không thay review và không quản hình dạng lịch sử commit.

## Branch protection giúp gì?
- [x] Chặn merge khi CI đỏ
- [ ] Cấm mọi người tạo nhánh mới
- [ ] Tự sửa xung đột khi gộp
- [ ] Chạy test trên máy tác giả
> Đảm bảo code vào main đã được kiểm. Bảo vệ nhánh đặt điều kiện gộp; nó không sửa xung đột hay chạy gì trên máy tác giả.

## Làm sao kiểm tra README đủ để dựng lại dự án?
- [x] Xóa sạch rồi làm đúng theo README
- [ ] Nhờ tác giả đọc lại thật kỹ
- [ ] Đếm đủ các mục theo mẫu
- [ ] Chạy lại lệnh trên máy đang có sẵn
> Lộ ra những bước chỉ có trong đầu. Đọc lại, đếm mục hay chạy trên máy cũ đều dựa vào những thứ đã có sẵn.

## EXPOSE trong Dockerfile có tự mở cổng ra host không?
- [x] Không, chỉ mang tính khai báo
- [ ] Có, mở đúng cổng đã khai
- [ ] Có, khi chạy kèm `-d`
- [ ] Không, nó chặn mọi cổng khác
> Muốn mở phải dùng -p hoặc ports. `-d` chỉ là chạy nền, và `EXPOSE` cũng không chặn cổng nào.

## Image 1,2 GB, mỗi lần sửa một dòng code phải đẩy lại 900 MB. Nghi vấn đề nào?
- [x] Layer lớn nằm sau bước chép mã nguồn
- [ ] Image nền bị đổi ở mỗi lần build
- [ ] Thiếu `.dockerignore` cho thư mục `.git`
- [ ] Registry xóa cache sau mỗi lần đẩy
> Layer đứng sau chỗ thay đổi đều phải dựng và đẩy lại. Xem `docker history` để thấy layer nào đổi. Image nền đổi hay thiếu `.dockerignore` không giải thích việc cứ sửa một dòng là đẩy lại cả khối lớn.

## Xóa file 500 MB bằng `RUN rm` ở layer sau layer đã chép nó. Kích thước image?
- [x] Gần như không giảm
- [ ] Giảm đúng 500 MB
- [ ] Giảm sau lần build kế
- [ ] Tăng thêm 500 MB
> Layer trước vẫn giữ file. Lệnh `rm` chỉ thêm dấu xóa ở lớp mới, build bao nhiêu lần dữ liệu vẫn nằm ở lớp cũ.

## `docker compose down` rồi `up -d`. Dữ liệu trong volume có tên còn không?
- [x] Còn, vì không có cờ `-v`
- [ ] Mất, vì `down` xóa volume
- [ ] Còn nếu chưa đổi image
- [ ] Còn nhưng chỉ đọc được
> Chỉ `down -v` mới xóa volume. `down` mặc định giữ volume có tên, và gắn lại với quyền đọc ghi như trước.

## Một container bị giết liên tục với mã 137 nhưng `OOMKilled=false`. Khả năng nên xét?
- [x] Không dừng kịp khi nhận `SIGTERM` nên bị `SIGKILL`
- [ ] Kernel diệt tiến trình do máy host hết bộ nhớ tổng
- [ ] Healthcheck hỏng nên Docker giết nó
- [ ] Ứng dụng ném ngoại lệ không được bắt
> 137 là bị `SIGKILL`, không nhất thiết do hết bộ nhớ. Máy cạn bộ nhớ cũng có thể gây 137, nhưng khi container hay bị dừng hoặc triển khai lại thì hết thời hạn dừng là khả năng nên xét; healthcheck và ngoại lệ không tự sinh mã này.

## Hai môi trường chạy cùng mã commit nhưng hành vi khác nhau, image được build riêng từng nơi. Rủi ro gốc?
- [x] Hai lần build lấy phiên bản phụ thuộc khác nhau
- [ ] Cùng mã commit nhưng ra mã máy khác nhau
- [ ] Registry gộp layer của hai image
- [ ] Biến môi trường bị ghi vào image lúc build
> Build một lần rồi đưa đúng image đó qua các môi trường. Điểm khác không nằm ở registry hay việc ghi biến, mà ở hai lần phân giải phụ thuộc và image nền riêng.

## Sau proxy, mọi người dùng cùng bị giới hạn tốc độ một lượt. Vì sao?
- [x] App thấy IP của proxy thay vì IP client
- [ ] Proxy gộp các request thành một
- [ ] Kết nối TLS dùng chung một phiên
- [ ] Bộ đếm được lưu trên proxy
> Cần đọc `X-Forwarded-For` từ proxy tin cậy. Proxy không gộp request; app chỉ lấy nhầm địa chỉ làm khóa đếm.

## Secret được in ra log CI dù đã khai trong kho secret. Tình huống nào che không nổi?
- [x] Secret bị biến đổi, ví dụ mã hóa base64
- [ ] Secret được truyền qua biến `env`
- [ ] Secret được dùng trong `docker login`
- [ ] Secret được đọc ở một job song song
> Bộ che chỉ khớp đúng chuỗi gốc. Truyền qua `env`, dùng để đăng nhập hay đọc ở job khác vẫn giữ nguyên chuỗi nên vẫn bị che.

## Branch protection bắt CI xanh nhưng nhánh đã cũ so với `main`. Vẫn lọt được gì?
- [x] Hai thay đổi riêng lẻ xanh, gộp lại thì hỏng
- [ ] Commit chưa được ký bởi tác giả
- [ ] Test bị bỏ qua vì CI dùng lại cache cũ của main
- [ ] Review hết hạn do nhánh đổi tên
> Yêu cầu nhánh cập nhật hoặc dùng hàng đợi gộp. CI xanh của nhánh cũ chỉ nói về mã trước khi gộp với `main` mới.

## Volume và bind mount khác nhau chính?
- [ ] Bind chỉ dùng được cho database, volume thì không
- [x] Volume do Docker quản, bind trỏ đường dẫn host
- [ ] Volume nằm trong image, bind nằm ngoài image
- [ ] Volume mất khi container dừng, bind thì còn
> Cả hai đều sống ngoài container. Cả hai dùng cho dữ liệu bất kỳ, nằm ngoài image và còn lại khi container dừng.

## Healthcheck thất bại trong Compose thuần. Mặc định?
- [ ] Tự xóa container
- [ ] Docker tự khởi động lại nó
- [x] Chỉ đánh dấu unhealthy
- [ ] Dừng cả dự án
> Restart policy dựa vào tiến trình thoát. Docker thuần không xóa hay khởi động lại chỉ vì unhealthy; restart policy phản ứng khi tiến trình thoát.

## Quét image trong CI để?
- [ ] Giảm dung lượng image tự động
- [x] Phát hiện gói có lỗ hổng đã biết
- [ ] Kiểm lại cú pháp của tệp Dockerfile
- [ ] Chạy unit test bên trong image
> Cập nhật base image. Quét không làm image nhỏ, không kiểm cú pháp và không chạy test.

## Migration database khi có nhiều bản app nên chạy?
- [ ] Ở request đầu tiên tới
- [x] Một bước riêng, chạy một lần
- [ ] Trong từng bản app lúc khởi động
- [ ] Bằng tay trên từng máy
> Tránh chạy đồng thời. Chạy trong từng bản hoặc ở request đầu gây đua nhau; làm tay dễ sót và sai.

## Log của app trong container nên ra đâu?
- [x] stdout và stderr
- [ ] Tệp trong container
- [ ] Trong image
- [ ] Biến môi trường
> Nền tảng thu gom. Tệp trong container mất theo container và nền tảng không tự đọc được.

## Đặt giới hạn bộ nhớ cho container để?
- [ ] Image nhỏ đi đáng kể
- [ ] Ứng dụng chạy nhanh hơn
- [ ] Volume của nó không bị đầy
- [x] Một dịch vụ không ăn hết máy
> Vượt thì bị giết. Giới hạn không làm image nhỏ hay app nhanh, và không liên quan dung lượng volume.

## `.env` chứa secret. Git?
- [ ] Cứ commit rồi xóa đi ở commit kế tiếp
- [x] Đưa vào `.gitignore` và giữ tệp mẫu
- [ ] Đổi đuôi tệp để Git không hiểu
- [ ] Commit vì repo đang để riêng tư
> Tệp mẫu cho biết cần biến nào. Xóa ở commit sau vẫn còn trong lịch sử; đổi đuôi hay repo riêng tư không che được nội dung.

## CI chạy trên mỗi PR nhằm?
- [ ] Triển khai thẳng mã lên production
- [ ] Sao lưu nhánh của người viết
- [x] Bắt lỗi trước khi vào nhánh chính
- [ ] Thay cho người review mã
> Cổng chất lượng. Kiểm trên PR không triển khai, không sao lưu và không thay người review.
