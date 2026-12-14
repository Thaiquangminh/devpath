---
title: Test tuần 5: Đo hiệu năng và profiling
---

## Việc đầu tiên khi tối ưu hiệu năng là gì?
- [x] Đo và xác định nút thắt
- [ ] Thêm cache
- [ ] Nâng cấu hình máy
- [ ] Viết lại bằng ngôn ngữ khác
> Không đo thì không biết sửa gì và có tốt hơn không.

## p95 = 300ms nghĩa là gì?
- [x] 95% request xong trong không quá 300ms
- [ ] Trung bình là 300ms
- [ ] 95 request mất 300ms
- [ ] Chậm nhất là 300ms
> Percentile cho thấy trải nghiệm phần đuôi.

## Vì sao không chỉ nhìn latency trung bình?
- [x] Trung bình che mất các request rất chậm
- [ ] Trung bình khó tính
- [ ] Trung bình luôn lớn hơn p99
- [ ] Công cụ không hỗ trợ
> Vài request chậm ít ảnh hưởng trung bình.

## Công cụ nào theo dõi counter của tiến trình .NET đang chạy?
- [x] dotnet-counters
- [ ] git bisect
- [ ] psql
- [ ] npm audit
> dotnet-counters xem CPU, GC, thread pool theo thời gian thực.

## Truy vấn EF Core chỉ đọc nên thêm gì để giảm chi phí?
- [x] AsNoTracking()
- [ ] ToList() sớm
- [ ] Include mọi bảng
- [ ] Lazy loading
> Không cần change tracker khi không sửa entity.

## Projection (Select) giúp gì?
- [x] Chỉ lấy cột cần dùng
- [ ] Tự tạo index
- [ ] Khóa dòng
- [ ] Tăng pool size
> Giảm dữ liệu truyền và bộ nhớ.

## Cache phù hợp nhất với dữ liệu nào?
- [x] Đọc nhiều, ít đổi, chấp nhận hơi cũ
- [ ] Đổi liên tục và cần chính xác tuyệt đối
- [ ] Chỉ dùng một lần
- [ ] Mật khẩu dạng rõ
> Cache đổi độ tươi lấy tốc độ.

## Dấu hiệu của N+1 query?
- [x] Một request sinh rất nhiều truy vấn gần giống nhau
- [ ] Một truy vấn có JOIN
- [ ] Có index thừa
- [ ] CPU bằng 0
> Xem log SQL để phát hiện.
