---
title: Test tuần 14: Docker và môi trường triển khai
---

## Image khác container?
- [x] Image là mẫu, container là tiến trình chạy từ mẫu
- [ ] Giống nhau
- [ ] Container là file nguồn
- [ ] Image là máy ảo đang chạy
> Một image chạy được nhiều container.

## Lợi ích của multi-stage build?
- [x] Image cuối chỉ chứa phần cần chạy
- [ ] Build không cần mạng
- [ ] Tự deploy
- [ ] Tự viết test
> Nhỏ và ít bề mặt tấn công.

## Dữ liệu PostgreSQL trong container giữ lại bằng gì?
- [x] Volume
- [ ] ENV
- [ ] EXPOSE
- [ ] Label
> Xóa container không mất volume.

## Trong docker compose, API gọi DB bằng host nào?
- [x] Tên service của DB
- [ ] localhost
- [ ] 127.0.0.1 của máy host
- [ ] IP công cộng
> Compose có DNS nội bộ.

## depends_on đơn thuần có đảm bảo DB sẵn sàng không?
- [x] Không, cần healthcheck với condition
- [ ] Có
- [ ] Có nếu có volume
- [ ] Chỉ trên Linux
> Container khởi động chưa phải dịch vụ sẵn sàng.

## Cấu hình theo môi trường nên đặt ở đâu?
- [x] Biến môi trường hoặc kho cấu hình
- [ ] Hard-code
- [ ] Trong image production
- [ ] Trong frontend công khai
> Một image, nhiều môi trường.

## Reverse proxy thường làm gì?
- [x] Kết thúc TLS và chuyển tiếp request
- [ ] Biên dịch C#
- [ ] Lưu dữ liệu chính
- [ ] Chạy migration
> Ví dụ Nginx, Caddy, ALB.

## CI pipeline tối thiểu gồm?
- [x] Build và chạy test mỗi lần đẩy code
- [ ] Deploy thẳng không test
- [ ] Chỉ format
- [ ] Chỉ gửi email
> Phát hiện lỗi sớm.

## Image khác container thế nào?
- [x] Image là bản đóng gói, container là bản đang chạy
- [ ] Image là tiến trình, container là file cấu hình
- [ ] Image chứa dữ liệu người dùng, container chứa code
- [ ] Image chỉ chạy được một lần, container chạy mãi
> Một image tạo được nhiều container.

## Trong -p 8080:80, số nào là cổng trên host?
- [x] 8080
- [ ] 80
- [ ] Cả hai
- [ ] Không số nào
> Cú pháp là host:container.

## Muốn dữ liệu database sống qua việc xóa container thì dùng gì?
- [x] Volume
- [ ] Biến môi trường
- [ ] Lệnh EXPOSE
- [ ] Lớp ghi của container
> Lớp ghi của container mất khi xóa.

## Trong Compose, service api kết nối database ở service db bằng host nào?
- [x] db
- [ ] localhost
- [ ] 127.0.0.1
- [ ] host.internal.db
> Các service gọi nhau bằng tên service.

## depends_on thông thường không đảm bảo điều gì?
- [x] DB đã sẵn sàng nhận kết nối
- [ ] Container DB được khởi động trước
- [ ] Thứ tự tạo các container
- [ ] Việc khai báo quan hệ giữa service
> Cần healthcheck và condition service_healthy.

## Lệnh docker compose down -v khác down ở điểm nào?
- [x] Xóa cả named volume
- [ ] In log chi tiết hơn
- [ ] Chỉ dừng mà không xóa
- [ ] Build lại toàn bộ image
> Cẩn thận vì mất dữ liệu.

## Lợi ích chính của multi-stage build là gì?
- [x] Image chạy nhỏ, không kèm SDK
- [ ] Build không cần Dockerfile nữa
- [ ] Container tự scale theo tải
- [ ] Secret được tự động mã hóa
> Chỉ chép kết quả publish sang runtime.

## Vì sao chép file .csproj và restore trước khi chép mã nguồn?
- [x] Tận dụng cache layer khi chỉ đổi code
- [ ] Vì restore không đọc được file mã nguồn
- [ ] Để image cuối chứa luôn bộ SDK
- [ ] Để container chạy bằng quyền root
> Layer restore chỉ chạy lại khi dependency đổi.

## .dockerignore dùng để làm gì?
- [x] Loại file khỏi build context
- [ ] Chặn cổng không cho truy cập
- [ ] Bỏ qua lỗi khi build image
- [ ] Ẩn biến môi trường lúc chạy
> Ví dụ bin, obj, .git.

## Vì sao nên chạy container bằng user không phải root?
- [x] Giảm thiệt hại nếu bị chiếm quyền
- [ ] Giúp image build nhanh gấp đôi
- [ ] Root không mở được cổng nào cả
- [ ] User thường được cấp nhiều RAM hơn
> Nguyên tắc quyền tối thiểu.

## Trong .NET, nguồn cấu hình nào thường ghi đè appsettings.json?
- [x] Biến môi trường
- [ ] Giá trị mặc định trong code
- [ ] File README
- [ ] File .csproj
> Nguồn nạp sau ghi đè nguồn trước.

## Fail fast với cấu hình nghĩa là gì?
- [x] Thiếu cấu hình bắt buộc thì dừng lúc khởi động
- [ ] Bỏ qua cấu hình thiếu và dùng chuỗi rỗng
- [ ] Chờ tới request đầu tiên mới báo thiếu
- [ ] Tự sinh secret ngẫu nhiên khi bị thiếu
> Lỗi lộ ra sớm, lúc deploy.

## Vì sao một image nên chạy được ở mọi môi trường?
- [x] Thứ đã test chính là thứ được deploy
- [ ] Để mỗi môi trường có mã nguồn riêng
- [ ] Để secret được đóng sẵn trong image
- [ ] Để bỏ luôn được biến môi trường
> Chỉ cấu hình bên ngoài thay đổi.

## Reverse proxy thường đảm nhận việc gì?
- [x] Kết thúc TLS và định tuyến request
- [ ] Thực hiện migration cho database
- [ ] Biên dịch mã C# thành DLL
- [ ] Lưu trữ lâu dài file người dùng
> Còn nén, cache tĩnh, giới hạn.

## HSTS yêu cầu trình duyệt làm gì?
- [x] Chỉ dùng HTTPS với site này
- [ ] Xóa cookie sau mỗi request
- [ ] Tắt cache cho mọi tài nguyên
- [ ] Gửi mật khẩu dạng đã băm
> Chống hạ cấp xuống HTTP.

## Vì sao chỉ tin X-Forwarded-For từ proxy đã biết?
- [x] Client có thể tự giả header này
- [ ] Header này làm request chậm đi
- [ ] Trình duyệt không gửi được header
- [ ] Nó chứa mật khẩu dạng chữ thường
> Tin bừa thì rate limit theo IP bị qua mặt.

## CI có mục tiêu chính là gì?
- [x] Phát hiện lỗi sớm ở mỗi thay đổi
- [ ] Thay toàn bộ việc review code
- [ ] Tự viết tính năng theo ticket
- [ ] Backup database production hằng đêm
> Giữ nhánh chính luôn xanh.

## Branch protection giúp gì?
- [x] Chặn merge khi CI đỏ
- [ ] Mã hóa toàn bộ repository
- [ ] Tự sửa các test thất bại
- [ ] Ẩn lịch sử commit với đội
> Đảm bảo code vào main đã được kiểm.

## Làm sao kiểm tra README đủ để dựng lại dự án?
- [x] Xóa sạch rồi làm đúng theo README
- [ ] Đọc lại README thật kỹ bằng mắt
- [ ] Chạy trên máy đã cài sẵn mọi thứ
- [ ] Hỏi người viết xem họ còn nhớ không
> Lộ ra những bước chỉ có trong đầu.

## EXPOSE trong Dockerfile có tự mở cổng ra host không?
- [x] Không, chỉ mang tính khai báo
- [ ] Có, luôn mở đúng cổng đó
- [ ] Có, nhưng chỉ khi chạy bằng root
- [ ] Có, nếu image dùng multi-stage
> Muốn mở phải dùng -p hoặc ports.
