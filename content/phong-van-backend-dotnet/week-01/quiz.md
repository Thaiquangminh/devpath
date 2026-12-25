---
title: Test tuần 1: C# và .NET cốt lõi
---

## Phát biểu nào đúng về nơi lưu của struct?
- [x] Phụ thuộc vào thứ chứa nó; là trường của class thì nằm trên heap
- [ ] Luôn nằm trên stack
- [ ] Luôn nằm trên heap
- [ ] Nằm trong thanh ghi và không bao giờ ở bộ nhớ
> Biến cục bộ thường ở stack, còn phần tử mảng hay trường của class thì ở heap.

## Ghi đè Equals mà quên GetHashCode gây hậu quả gì?
- [x] Dictionary và HashSet có thể không tìm thấy khóa bằng nhau
- [ ] Chương trình không biên dịch được
- [ ] Toán tử == ngừng hoạt động
- [ ] GC không dọn được đối tượng
> Hai đối tượng bằng nhau phải có cùng mã băm.

## Gọi phương thức được khai báo bằng new ở lớp con thông qua biến kiểu cha thì chạy bản nào?
- [x] Bản của lớp cha
- [ ] Bản của lớp con
- [ ] Ném ngoại lệ
- [ ] Cả hai bản
> new chỉ che phương thức; override mới thay thế khi gọi đa hình.

## Lợi ích chính của async trên máy chủ web là gì?
- [x] Không giữ luồng khi chờ I/O nên phục vụ được nhiều yêu cầu hơn
- [ ] Mỗi truy vấn database chạy nhanh hơn
- [ ] Mã chạy song song trên mọi nhân CPU
- [ ] Giảm dung lượng phản hồi
> Từng yêu cầu không nhanh hơn, nhưng khả năng chịu tải tăng.

## Vì sao tránh async void?
- [x] Nơi gọi không chờ được và ngoại lệ có thể làm sập tiến trình
- [ ] Vì nó chạy chậm hơn async Task
- [ ] Vì nó luôn gây deadlock
- [ ] Vì trình biên dịch cấm
> Chỉ nên dùng cho trình xử lý sự kiện giao diện.

## Vì sao .NET vẫn có thể rò rỉ bộ nhớ?
- [x] Đối tượng không còn cần nhưng vẫn bị tham chiếu nên GC không dọn
- [ ] GC không dọn gen 2
- [ ] GC chỉ chạy một lần khi khởi động
- [ ] Kiểu string không bao giờ được dọn
> Event chưa hủy đăng ký và cache static là hai thủ phạm hay gặp.

## Gọi ToList() trước Where trên một IQueryable gây ra điều gì?
- [x] Tải toàn bộ dữ liệu về bộ nhớ rồi mới lọc
- [ ] Truy vấn SQL chạy nhanh hơn
- [ ] Lỗi biên dịch
- [ ] Điều kiện lọc bị bỏ qua
> Phần sau ToList chạy trong bộ nhớ, không dịch sang SQL.

## Cần khóa một đoạn mã có await bên trong thì dùng gì?
- [x] SemaphoreSlim với WaitAsync
- [ ] lock
- [ ] Thread.Sleep
- [ ] volatile
> lock gắn với luồng nên không đi cùng await.
