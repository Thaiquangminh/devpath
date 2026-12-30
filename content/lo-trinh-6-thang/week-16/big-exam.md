---
title: Test lớn 4 (tuần 13–16): Test, Docker, AWS
---

<!-- exercise -->
Thời gian gợi ý: 100 phút. Không xem lại bài.

**Phần A. Câu ngắn (15 phút)**

1. Liệt kê test cần có cho chức năng duyệt đơn.
2. Nêu các điểm chính của Dockerfile multi-stage cho API .NET.
3. Sơ đồ triển khai AWS tối thiểu, an toàn.

**Phần B. Đọc số liệu (25 phút)**

4. Bài đo tải: k6 kiểu đóng, 20 người ảo, không `sleep`, 5 phút. Kết quả: 60.000 request, p99 = 9 ms, lớn nhất 4.100 ms. Đồng nghiệp kết luận "hệ thống không bao giờ chậm". Hãy phản biện và nêu cách đo lại.
5. Pipeline: `restore` 40 giây, `build` 60 giây, rồi song song `unit` 10, `integration` 150, `image` 90. a) Tổng thời gian? b) Chia `integration` làm 3 phần, mỗi phần tốn thêm 20 giây chuẩn bị: tổng còn bao nhiêu? c) Bước tiếp theo nên tối ưu gì?
6. API tối đa 8 bản sao, pool 15, triển khai kiểu tạo đủ bản mới rồi mới tắt bản cũ. Hai worker pool 5. `max_connections = 150`. a) Lúc cao nhất cần bao nhiêu kết nối? b) Có an toàn không? c) Đề xuất.
7. Hàm xử lý ảnh: 2.000 ảnh/ngày, mỗi ảnh 4 giây ở 1 GB, giá 0,0000166667 USD mỗi GB-giây và 0,20 USD mỗi triệu lần gọi. Chi phí một tháng 30 ngày?

**Phần C. Đọc cấu hình (30 phút)**

8. Tìm ít nhất 7 vấn đề trong hai file, xếp theo mức nghiêm trọng:

```dockerfile
FROM mcr.microsoft.com/dotnet/sdk:latest
WORKDIR /app
COPY . .
ARG DB_PASSWORD
ENV ConnectionStrings__Default="Host=db;Password=${DB_PASSWORD}"
RUN dotnet restore && dotnet publish -c Release -o out
ENTRYPOINT dotnet out/CatHub.Api.dll
```

```yaml
services:
  api:
    build: { context: ., args: { DB_PASSWORD: prod-9f3k } }
    ports: ["8080:8080"]
    depends_on: [db]
  db:
    image: postgres
    ports: ["5432:5432"]
    healthcheck: { test: ["CMD-SHELL", "pg_isready"] }
```

9. Migration chạy lúc 10 giờ sáng trên bảng `cats` 40 triệu dòng. Chỉ ra vấn đề của **từng dòng** và viết lại:

```sql
ALTER TABLE cats ADD COLUMN public_id uuid NOT NULL DEFAULT gen_random_uuid();
CREATE UNIQUE INDEX ux_cats_public ON cats (public_id);
UPDATE cats SET city = trim(city);
ALTER TABLE cats RENAME COLUMN name TO title;
```

10. Policy sau cho API đọc, ghi và liệt kê ảnh trong `cats/`. Nó sai ở đâu? Viết lại.

```json
{ "Effect": "Allow", "Action": "s3:*", "Resource": "arn:aws:s3:::cathub-media" }
```

**Phần D. Thiết kế (30 phút)**

11. *"Người dùng tải video mèo tối đa 200 MB. Hệ thống tạo ảnh bìa và bản 720p, mất 1–12 phút mỗi video. 300 video mỗi ngày, có lúc 40 cái trong 10 phút. Ngân sách cho phần này: 60 USD/tháng."* Nộp:
   - Luồng tải lên, gồm cách giới hạn kích thước **thật** và chống thay file sau khi duyệt.
   - Chọn Lambda, Fargate hay Fargate Spot, có tính tiền.
   - Cấu hình hàng đợi: visibility timeout, số lần thử, DLQ, phân loại lỗi.
   - Ba test tự động quan trọng nhất và chạy ở đâu.
   - Hai cảnh báo, mỗi cái đủ điều kiện, ảnh hưởng, việc cần làm.
   - Điều gì chỉ kiểm tra được trên AWS thật.

### Phần bổ sung
1. Container API khởi động rồi thoát ngay trên ECS, máy bạn chạy tốt. Nêu trình tự kiểm.
2. CI mất 25 phút. Cần dữ liệu gì và đổi những gì theo thứ tự?
3. Cần đổi `photo_url` (URL đầy đủ) thành `object_key` trên bảng đang chạy. Viết các bước.
4. Người dùng báo tải ảnh xong nhưng trạng thái `pending` mãi. Lần theo luồng nào?
5. Hóa đơn AWS tăng gấp ba trong tuần. Tìm nguyên nhân thế nào?
6. Khóa truy cập AWS lỡ commit lên repo công khai. Việc làm trong 30 phút đầu.

<!-- answer -->
**Phần A**

1. Unit cho quy tắc domain; integration với PostgreSQL thật (Testcontainers) cho giao dịch và unique index; test đồng thời hai lần duyệt; test phân quyền.
2. Stage build dùng SDK, `dotnet publish`; stage chạy dùng ASP.NET runtime, user không phải root, không chứa secret.
3. ALB (HTTPS) → ECS Fargate trong subnet private → RDS private; secret ở Secrets Manager; quyền qua task role; log ở CloudWatch; đặt budget alert.

**Phần B**

4. Có ít nhất một lần chậm 4,1 giây. Kiểu đóng: khi server đứng thì cả 20 người ảo ngừng gửi, nên 4 giây tệ hại chỉ góp khoảng 20 mẫu trên 60.000, không chạm tới p99. Đo lại kiểu mở (`constant-arrival-rate`, 200 request/giây, đúng tốc độ trung bình cũ), xem p99, số `dropped_iterations` và biểu đồ theo thời gian.
5. a) 40 + 60 + 150 = **250 giây**. b) Mỗi phần 50 + 20 = 70; đường dài nhất giờ là `image` 90 → **190 giây**. c) `image` (cache lớp) hoặc `restore`/`build`; chia test nhỏ hơn nữa vô ích.
6. a) 16 × 15 + 10 = **250**. b) Không. c) Triển khai từng bản một (9 × 15 + 10 = 145, vẫn sát), giảm pool xuống 8 (16 × 8 + 10 = 138) hoặc 6 (106, dưới 80%), hoặc dùng RDS Proxy.
7. 60.000 × 4 × 0,0000166667 + 60.000 × 0,0000002 = 4,00 + 0,01 ≈ **4 USD**.

**Phần C**

8. Theo mức nghiêm trọng:
   1. Mật khẩu production nằm trong file Compose, trong git, trong `docker history` và trong biến của image.
   2. PostgreSQL mở ra mọi card mạng.
   3. Chạy bằng root.
   4. Không có volume: `down` là mất dữ liệu.
   5. `ENTRYPOINT` dạng chuỗi: không nhận `SIGTERM`, tắt mất 10 giây và cắt request.
   6. `depends_on` không chờ sẵn sàng; `pg_isready` không có `-h` nên báo xanh khi server tạm đang chạy.
   7. Một stage dùng SDK: image hơn 900 MB kèm mã nguồn.
   8. `COPY . .` trước `restore`: mất cache. `sdk:latest` và `postgres` không ghim phiên bản.
   9. Dịch vụ `db` không có `POSTGRES_PASSWORD` nên không khởi động được.

9. Từng dòng:
   - Mặc định khác nhau từng dòng: viết lại cả bảng, chặn cả đọc lẫn ghi nhiều phút.
   - `CREATE UNIQUE INDEX` chặn ghi.
   - Cập nhật 40 triệu dòng trong một transaction: khóa lâu, phình bảng; và sửa cả những dòng không cần sửa.
   - Đổi tên cột: bản ứng dụng cũ đang chạy hỏng ngay lập tức.

```sql
SET lock_timeout = '2s';
ALTER TABLE cats ADD COLUMN public_id uuid;                              -- tức thì
ALTER TABLE cats ALTER COLUMN public_id SET DEFAULT gen_random_uuid();   -- chỉ cho dòng mới
-- lặp theo khoảng id, mỗi lô 5.000, có nghỉ:
UPDATE cats SET public_id = gen_random_uuid() WHERE id > $1 AND id <= $2 AND public_id IS NULL;
CREATE UNIQUE INDEX CONCURRENTLY ux_cats_public ON cats (public_id);     -- ngoài transaction
ALTER TABLE cats ADD CONSTRAINT public_id_nn CHECK (public_id IS NOT NULL) NOT VALID;
ALTER TABLE cats VALIDATE CONSTRAINT public_id_nn;
ALTER TABLE cats ALTER COLUMN public_id SET NOT NULL;                    -- dùng lại kết quả đã kiểm tra
ALTER TABLE cats DROP CONSTRAINT public_id_nn;
-- theo lô: UPDATE cats SET city = trim(city) WHERE id > $1 AND id <= $2 AND city <> trim(city);
-- đổi tên: thêm title, ghi cả hai, chép, chuyển đọc, để lần phát hành sau mới xóa name
```

10. `s3:*` quá rộng (xóa object, đổi policy, xóa bucket). ARN bucket không khớp object nào, nên `GetObject` và `PutObject` vẫn bị từ chối. Không giới hạn `cats/`.

```json
[
  { "Effect": "Allow", "Action": ["s3:GetObject", "s3:PutObject"], "Resource": "arn:aws:s3:::cathub-media/cats/*" },
  { "Effect": "Allow", "Action": "s3:ListBucket", "Resource": "arn:aws:s3:::cathub-media",
    "Condition": { "StringLike": { "s3:prefix": "cats/*" } } }
]
```

**Phần D**

11. Các ý chính:
   - **Tải lên:** presigned POST có `content-length-range` tới 200 MB vào `tmp/` (hoặc tải nhiều phần, rồi kiểm tra kích thước lúc xác nhận). Xác nhận bằng `videoId`, kiểm tra quyền, chép sang key chính thức, ghi outbox cùng transaction. Lifecycle dọn `tmp/` và các upload dở.
   - **Tính toán:** 12 phút sát trần 15 phút của Lambda, quá rủi ro. Fargate 2 vCPU, 4 GB: mỗi giờ 2 × 0,04048 + 4 × 0,004445 ≈ 0,099 USD. 300 video × trung bình 5 phút × 30 ngày = 750 giờ ≈ **74 USD**, vượt ngân sách. Fargate Spot thường rẻ hơn khoảng 70%: cỡ **22–30 USD**, chấp nhận bị thu hồi vì việc làm lại được. Số worker tăng theo độ sâu hàng đợi, về 0 khi rảnh.
   - **Lúc đông:** 40 video × 5 phút = 200 phút việc; 10 worker xong trong khoảng 20 phút. Nói rõ điều này với người dùng.
   - **Hàng đợi:** visibility timeout 5 phút, gia hạn đều khi đang làm (không đặt cứng 72 phút). Thử 3 lần, DLQ 14 ngày. File không phải video hoặc quá dài: `failed` ngay. `SIGTERM`: không `ack`, để worker khác làm.
   - **Test:** xác nhận file 201 MB bị từ chối (integration); cùng message chạy hai lần chỉ ra một kết quả và một thông báo (integration); worker chết giữa chừng rồi làm lại xong (chạy với giả lập SQS mỗi PR).
   - **Cảnh báo:** *Tuổi việc cũ nhất > 30 phút* → người dùng chờ lâu → xem số worker, giới hạn Spot, chuyển tạm sang Fargate thường. *DLQ > 0* → có lỗi chưa biết → xem message và log theo `videoId`, không cần gọi dậy ban đêm.
   - **Chỉ AWS thật mới biết:** quyền của task role, tần suất Spot bị thu hồi, thời gian kéo image lúc tăng từ 0, chi phí truyền dữ liệu, CORS của bucket.

**Thang điểm** (100): A 12; B 24 (mỗi câu 6); C 34 (câu 8: 14, câu 9: 13, câu 10: 7); D 30 (tải lên 7, chọn và tính tiền 7, hàng đợi 7, test 4, cảnh báo 3, AWS thật 2). Bỏ qua mật khẩu production ở câu 8 thì phần C tối đa 20.

### Phần bổ sung
Mỗi câu 3 điểm, tổng 18, đạt từ 13.
1. Lý do dừng và mã thoát của task, log CloudWatch, biến môi trường và secret, quyền execution role, kiến trúc image, cổng và health check.
2. Đo từng bước, vẽ đường dài nhất; cache phụ thuộc theo lockfile, chạy song song, tách test chậm; đo lại sau mỗi thay đổi.
3. Thêm cột, code ghi cả hai, chép theo lô, chuyển đọc, ngừng ghi cột cũ, xóa ở bản sau.
4. Object có trên S3 không, sự kiện hoặc lời xác nhận, độ sâu queue và DLQ, log worker theo mã ảnh, câu cập nhật trạng thái.
5. Cost Explorer theo dịch vụ, ngày, tag; soi NAT, truyền dữ liệu, log, tài nguyên quên tắt, vòng lặp Lambda.
6. Vô hiệu khóa ngay, cấp cách xác thực tạm thời thay thế, xem CloudTrail, gỡ tài nguyên lạ, rồi mới dọn lịch sử Git.
