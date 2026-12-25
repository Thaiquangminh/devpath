---
title: Test tuần 2: Async và đồng thời chuyên sâu
---

## Một hàm async chạy thế nào trước await đầu tiên chưa xong?
- [x] Đồng bộ trên luồng của nơi gọi
- [ ] Luôn trên luồng mới
- [ ] Trên luồng GC
- [ ] Không chạy cho tới khi được await
> Việc nặng CPU ở đầu hàm vẫn chặn nơi gọi.

## Trả thẳng Task từ hàm có using gây lỗi gì?
- [x] Tài nguyên bị hủy trước khi tác vụ hoàn thành
- [ ] Tác vụ chạy hai lần
- [ ] Rò rỉ kết nối vĩnh viễn
- [ ] Không biên dịch được
> Phải await bên trong phạm vi của using.

## Triệu chứng điển hình của cạn thread pool là gì?
- [x] Phản hồi rất chậm trong khi CPU thấp
- [ ] CPU 100% ở mọi nhân
- [ ] Ổ đĩa đầy
- [ ] Lỗi 404 tăng
> Luồng đều đang bị chặn chờ, việc mới phải xếp hàng.

## Vì sao Parallel.ForEach với lambda async là lỗi?
- [x] Lambda thành async void nên vòng lặp không chờ việc xong
- [ ] Parallel.ForEach không chạy song song
- [ ] Lambda không được dùng await
- [ ] Nó luôn gây deadlock
> Dùng Parallel.ForEachAsync.

## Hàng đợi không giới hạn nguy hiểm vì sao?
- [x] Bên xử lý chậm thì bộ nhớ tăng tới khi sập
- [ ] Nó chậm hơn khi ít dữ liệu
- [ ] Không dùng được với async
- [ ] Mất thứ tự phần tử
> Giới hạn tạo áp lực ngược lên bên gửi.

## SKIP LOCKED trong câu lấy việc để làm gì?
- [x] Nhiều worker không lấy trùng và không chờ nhau
- [ ] Bỏ qua lỗi cú pháp
- [ ] Tăng mức cô lập
- [ ] Xóa việc đã xong
> Dòng đang bị worker khác khóa sẽ được bỏ qua.

## Dữ liệu đọc rất nhiều, đổi rất hiếm nên chia sẻ thế nào?
- [x] Dựng bản bất biến mới rồi thay tham chiếu
- [ ] Khóa quanh mỗi lần đọc
- [ ] Mỗi lần đọc nạp lại từ database
- [ ] Dùng Thread.Sleep
> Người đọc không cần khóa.

## Phát biểu đúng về ConcurrentDictionary?
- [x] Từng thao tác an toàn nhưng chuỗi kiểm tra rồi ghi thì không
- [ ] Mọi chuỗi thao tác đều nguyên tử
- [ ] Hàm trong GetOrAdd luôn chạy đúng một lần
- [ ] Count luôn miễn phí
> Dùng GetOrAdd hoặc AddOrUpdate thay cho kiểm tra rồi ghi.
