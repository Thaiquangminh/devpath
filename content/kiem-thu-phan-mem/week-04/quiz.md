---
title: Test tuần 4
---

## Muốn biết dịch vụ chịu được 200 req/s từ khách công khai không. Dùng executor nào?
- [ ] Một người dùng ảo lặp liên tục
- [ ] Một số vòng lặp cố định được chia đều cho mọi người dùng
- [ ] Số người dùng ảo cố định và `sleep`
- [x] Executor theo tốc độ đến không đổi
> Khách thật không chờ nhau.

## p50 40 ms, p99 3 giây. Đọc đúng nhất?
- [ ] Thời gian trung bình là khoảng 1,5 giây cho mỗi request
- [ ] Hệ thống đạt vì trung vị đang rất thấp
- [ ] 99% request mất khoảng 3 giây để trả lời
- [x] Đa số nhanh nhưng có đuôi rất chậm cần tìm
> 1% vẫn chậm tới mức đó hoặc hơn.

## Sau khi nới semaphore, thông lượng tăng rồi lại đi ngang ở mức mới. Nghĩa là?
- [ ] Cần quay lại giá trị semaphore cũ ngay
- [ ] Thay đổi vừa rồi không có tác dụng gì
- [x] Nút cổ chai đã chuyển sang chỗ khác
- [ ] Công cụ đo đã chạm tới giới hạn lý thuyết của chính nó
> Tối ưu là quá trình lặp.

## Bảng benchmark: nhanh hơn 30 ns ở đoạn chạy một lần mỗi request 5 ms. Đáng làm?
- [ ] Đáng vì mọi nano giây đều cộng dồn lại
- [ ] Đáng vì nhanh gấp đôi là lợi ích lớn
- [ ] Không kết luận được nếu thiếu load test
- [x] Không đáng nếu phải đổi lấy mã khó đọc
> 30 ns trên 5 ms là 0,0006%.

## Heap sau mỗi lần GC thế hệ 2 tăng đều theo giờ. Nghi ngờ?
- [ ] Cấp phát ngắn hạn quá nhiều
- [ ] Pool kết nối đặt quá nhỏ
- [ ] JIT biên dịch lại quá thường
- [x] Tham chiếu sống lâu hơn dự định
> Đối tượng không được thu hồi.

## Test đỏ chỉ trên CI chạy Linux, máy phát triển là macOS. Giả thuyết đáng kiểm?
- [ ] Docker tắt chạy song song
- [x] Đường dẫn khác chữ hoa thường
- [ ] CI dùng ngôn ngữ C# khác
- [ ] Linux không chạy được xUnit
> Hệ tệp phân biệt hoa thường.

## Hai project test đều xanh riêng, đỏ khi `dotnet test` cả solution. Vì sao có thể?
- [ ] Project sau kế thừa cấu hình project trước
- [ ] xUnit trộn mã của hai assembly làm một
- [x] Chúng chạy cùng lúc và dùng chung tài nguyên
- [ ] Một solution chỉ cho phép chạy duy nhất một project test
> Song song giữa các assembly.

## Nên đặt mutation testing ở đâu trong pipeline?
- [x] Job định kỳ, không chặn mỗi lần push
- [ ] Không bao giờ chạy trên CI
- [ ] Tầng đầu tiên trước khi biên dịch
- [ ] Trong e2e sau khi đã deploy
> Chậm nên không hợp làm cổng nhanh.

## Bộ e2e 300 ca, đỏ vài ca mỗi lần, mất 90 phút. Hướng cải thiện tốt nhất?
- [ ] Chỉ chạy e2e trước khi phát hành lớn
- [ ] Thuê thêm máy để chạy cả 300 ca song song
- [ ] Cấu hình chạy lại mỗi ca bị đỏ tối đa thêm năm lần nữa
- [x] Đẩy phần lớn xuống mức thấp, giữ vài luồng
> Phải giảm chi phí và độ mong manh.

## Hệ thống cũ không có test, sắp sửa một hàm. Phủ test ở đâu trước?
- [ ] Những module ổn định nhiều năm nay
- [ ] Những file nhỏ dễ viết test nhất
- [x] Quanh hành vi của chỗ sắp sửa
- [ ] Toàn bộ hệ thống đến khi đủ 80%
> Đầu tư nơi sắp thay đổi.

## Load test xanh nhưng `checks` thất bại nhiều. Vì sao có thể vẫn xanh?
- [ ] Ngưỡng p95 ghi đè mọi kết quả khác
- [ ] `check` chỉ chạy ở lần lặp đầu tiên
- [x] Không đặt ngưỡng trên chỉ số `checks`
- [ ] k6 không đọc được nội dung response
> `check` không tự làm đỏ.

## Khi quá tải, thiết kế nào tốt hơn cho người dùng?
- [ ] Tăng timeout client lên vài phút
- [x] Giới hạn hàng đợi và từ chối sớm
- [ ] Nhận mọi request và xếp hàng vô hạn
- [ ] Tắt log để xử lý được nhanh hơn
> Chậm cho tất cả là kết cục tệ hơn.

## Đội tắt 40 test "tạm thời", không ai theo dõi. Hệ quả chính?
- [ ] Pipeline chậm đi do bỏ qua test
- [ ] Độ phủ báo cáo tăng lên đáng kể
- [x] Vùng đó mất bảo vệ mà không ai hay
- [ ] Các test còn lại thành chập chờn
> Cần chủ và hạn.

## Một `Task.Delay` cố định trong test nên thay bằng gì?
- [ ] Gọi `GC.Collect` trước khi khẳng định
- [ ] `Thread.Sleep` với thời lượng dài hơn
- [x] Chờ điều kiện quan sát được, có thời hạn
- [ ] Vòng lặp rỗng đếm tới một số lớn
> Nhanh trên máy mạnh, không đỏ trên máy yếu.

## `--job short` cho Error rất lớn. Muốn so hai bản chênh 5%?
- [x] Chạy job đầy đủ trên máy ít nhiễu
- [ ] Lấy kết quả tốt nhất trong ba lần
- [ ] Chỉ nhìn cột Gen0 rồi kết luận
- [ ] Giảm `N` cho phép đo nhanh hơn
> Cần nhiều lần đo hơn.

## Thay đổi đụng đường chuyển tiền. Lớp phòng nào **không** đủ nếu đứng một mình?
- [ ] Khóa idempotency ở cổng
- [x] Cảnh báo sau khi đã triển khai
- [ ] Test bảng quyết định số tiền
- [ ] Integration test đồng thời
> Phát hiện sau không lấy lại được tiền.
