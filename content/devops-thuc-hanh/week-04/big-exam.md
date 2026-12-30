---
title: Bài test lớn: từ máy cá nhân tới production
---

<!-- exercise -->
Thời gian 2 giờ, được tra tài liệu. Bối cảnh: CatHub có 6 lập trình viên, một API .NET, một worker và PostgreSQL. Hiện triển khai bằng cách SSH vào máy chủ rồi `git pull`, mỗi tuần một lần, thỉnh thoảng sập 10 phút.

1. **Đường đi.** Vẽ pipeline từ commit tới production: các bước, cổng chặn, artifact, cách quay lại. Mỗi bước ghi lý do.
2. **Dockerfile.** Chỉ ra ít nhất 6 vấn đề và viết lại:

```dockerfile
FROM mcr.microsoft.com/dotnet/sdk:latest
ENV NUGET_TOKEN=ghp_abc123
COPY . /app
WORKDIR /app
RUN dotnet restore
RUN dotnet build
EXPOSE 5432
CMD dotnet run --project src
```

3. **Kubernetes.** Cập nhật xong thì 2% request lỗi trong 20 giây, sau đó bình thường. Liệt kê ba nguyên nhân có thể và cách kiểm chứng từng cái.
4. **Schema.** Đổi cột `price` từ `int` (đồng) sang bảng giá theo tiền tệ, không dừng hệ thống. Viết các lần phát hành.
5. **Lựa chọn.** Đội này có nên dùng Kubernetes không? Viết khuyến nghị nửa trang kèm điều kiện để đổi ý.

**Phần mở rộng**

6. Bản mới đã lên production 10 phút, tỉ lệ lỗi tăng từ 0,1% lên 3%. Viết từng bước bạn làm, ai được báo, và điều kiện để phát hành lại.
7. Bản sao lưu database chạy đều mỗi đêm. Viết cách chứng minh nó dùng được và ghi RPO, RTO đạt được.

### Phần bổ sung

8. Pod API bị `OOMKilled` vài lần mỗi ngày, limit 256 MB, không có request. Viết cách điều tra và cấu hình bạn đề xuất.
9. `terraform plan` trong PR hiện `-/+` trên database production vì ai đó đổi một thuộc tính. Bạn làm gì?
10. Workflow triển khai dùng khóa cloud trong secrets, `permissions: write-all`, action theo `@main`. Viết lại phần quyền và giải thích từng thay đổi.
11. Worker đọc hàng đợi bị tồn 100.000 message dù HPA theo CPU không tăng Pod. Giải thích và thiết kế lại.
12. Đội muốn chuyển sang GitOps. Viết kế hoạch chuyển, gồm bí mật, quyền và cách xử lý lúc sự cố.
13. `docker compose` trên máy chủ duy nhất đang mở cổng database ra Internet. Nêu rủi ro, việc làm ngay và việc làm sau.

<!-- answer -->
Tự chấm 20 điểm, mỗi câu 4 điểm, đạt từ 14.

1. PR nhỏ → build, test, test tích hợp với PostgreSQL → merge → build image một lần, quét, đẩy theo digest → staging, test khói → migration tương thích ngược → production cuốn chiếu → theo dõi 10 phút, tự quay lại. Quay lại là triển khai digest trước. Mất điểm nếu build lại cho production hoặc không nói tới schema.
2. `latest`; token trong `ENV` (phải đổi token ngay); chép cả thư mục trước khi restore nên hỏng cache và thiếu `.dockerignore`; image cuối chứa SDK; chạy bằng root; `dotnet run` ở production và cấu hình Debug; dạng chuỗi nên không nhận SIGTERM; `EXPOSE` sai cổng. Bản sửa giống bài 2.
3. (a) Pod cũ bị tắt khi vẫn còn nhận request: xem có `preStop` chưa, chạy thử bắn tải khi cập nhật. (b) Pod mới nhận request quá sớm: thiếu readiness hoặc probe quá dễ; so giờ Pod sẵn sàng với giờ có lỗi. (c) Hai phiên bản không tương thích với schema hoặc cache: xem log lỗi theo phiên bản. Cũng chấp nhận: bị bóp CPU khi khởi động.
4. (1) thêm bảng `prices(product_id, currency, amount)`; (2) ghi cả hai nơi, chép dữ liệu cũ theo lô, đối chiếu tổng; (3) đọc từ bảng mới sau cờ tính năng; (4) thôi ghi cột cũ; (5) xóa cột. Mỗi bước quay lại được.
5. Khuyến nghị hợp lý: **chưa**. Dùng container trên dịch vụ quản lý sẵn (ECS Fargate, Cloud Run, App Service) hoặc Compose trên hai máy sau load balancer, cộng pipeline ở câu 1. Đổi ý khi có hơn khoảng 10 dịch vụ, nhiều đội, cần chính sách mạng và tự co giãn phức tạp, và có người lo vận hành cụm. Chọn Kubernetes vẫn được điểm nếu nêu đủ chi phí.

**Phần mở rộng**

6. Đạt khi: quay lại trước, điều tra sau; kiểm tra migration còn tương thích; thông báo một kênh chung; giữ log và số liệu; chỉ phát hành lại khi tái hiện được lỗi và có test hoặc cảnh báo bắt nó.
7. Khôi phục định kỳ ra môi trường riêng, đếm và đối chiếu vài bảng, chạy ứng dụng trên đó, đo thời gian. RPO là khoảng cách giữa hai lần sao lưu (tới 24 giờ), RTO là số đo được.

### Phần bổ sung: đáp án và cách chấm

Mỗi câu 4 điểm, tổng phần này 24, đạt từ 17.

8. Xem `describe`, `logs --previous`, đồ thị bộ nhớ (1); phân biệt rò rỉ với mức dùng thật cao hay heap không chừa phần ngoài (1); đặt request bằng limit theo số đo, chừa khoảng 25% (1); cảnh báo trước ngưỡng và sửa gốc nếu rò rỉ (1).
9. Không apply (1); đọc dòng `forces replacement` để biết thuộc tính nào (1); tìm cách đổi không tạo lại hoặc làm theo kiểu mở rộng rồi chuyển dữ liệu (1); thêm `prevent_destroy` và cờ chống xóa, kiểm bản sao lưu (1).
10. `contents: read` mặc định, cấp thêm theo job (1); `id-token: write` chỉ cho job triển khai và dùng OIDC thay khóa (1); điều kiện tin cậy theo repo và nhánh hoặc environment (1); ghim action theo SHA (1).
11. Việc chờ I/O nên CPU thấp trong khi hàng dài (1); co giãn theo độ dài hàng hoặc tuổi message, ví dụ KEDA (1); đặt trần theo sức chịu của database (1); xử lý chạy lại không sai và có hàng lỗi (1).
12. Tách kho cấu hình, chuyển từng ứng dụng, bật `prune` sau cùng (1); bí mật mã hóa hoặc tham chiếu kho bí mật (1); bảo vệ nhánh, bot chỉ sửa tag ở nơi cho phép (1); quy trình tạm dừng đồng bộ, đưa bản sửa vào git, bật lại, có cảnh báo (1).
13. Rủi ro dò mật khẩu, khai thác lỗ hổng, mất dữ liệu (1); đóng ngay bằng `127.0.0.1` hoặc bỏ `ports`, kiểm lại từ ngoài (1); đổi mật khẩu và xem log truy cập (1); sau đó sao lưu có thử khôi phục, mạng riêng, cập nhật (1).
