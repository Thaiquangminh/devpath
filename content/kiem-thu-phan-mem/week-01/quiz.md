---
title: Test tuần 1
---

## Test kiểm đơn hết hạn lấy giá trị mong đợi bằng cách gọi lại `Expiry.ShouldExpire`. Vấn đề?
- [ ] Gọi hàm hai lần làm test chậm đi đáng kể
- [ ] Hàm tĩnh không gọi được hai lần trong test
- [ ] xUnit cấm gọi mã sản phẩm trong khẳng định
- [x] Mã sai thì giá trị mong đợi cũng sai theo
> Giá trị mong đợi phải đến từ quy tắc, viết độc lập với mã.

## Bug "hai lần bấm thanh toán bị trừ hai lần". Mức test thấp nhất bắt chắc chắn?
- [ ] End-to-end qua trình duyệt, bấm nút thật chậm rãi
- [x] Integration với database và hai request song song
- [ ] Unit với kho trong bộ nhớ, gọi hàm một lần duy nhất
- [ ] Test kiến trúc kiểm quan hệ giữa các project
> Lỗi là cuộc đua trên dữ liệu thật.

## Test nào gãy khi refactor nhiều nhất?
- [ ] Khẳng định trạng thái đơn sau thanh toán
- [ ] Khẳng định mã trạng thái HTTP của API
- [x] Khẳng định thứ tự năm lời gọi nội bộ
- [ ] Khẳng định tổng tiền của đơn trả về
> Thứ tự lời gọi là cách làm, không phải kết quả.

## `[Theory]` có 30 dòng cùng rơi vào một nhánh. Nên?
- [ ] Thêm 30 dòng nữa để tăng độ tin cậy của bộ test
- [ ] Đổi thành 30 phương thức `[Fact]` riêng biệt
- [ ] Giữ nguyên vì mỗi dòng là một test độc lập
- [x] Giữ các dòng đại diện cho từng nhánh và biên
> Số lượng không thêm thông tin nếu không thêm tình huống.

## `IClassFixture<ApiFixture>` tạo fixture bao nhiêu lần cho lớp có 10 test?
- [ ] 11
- [ ] 10
- [ ] 0
- [x] 1
> Một instance fixture dùng chung cho cả lớp.

## Stub trả `true` cho mọi số tiền. Test "trừ đúng 600.000" cần thêm gì?
- [ ] Thêm một `Assert.True` cho giá trị stub
- [x] Khẳng định lời gọi với đúng số tiền đó
- [ ] Đổi stub sang trả về giá trị `false`
- [ ] Chạy test hai lần với cùng một đơn hàng
> Stub không kiểm tham số; phải khẳng định tương tác.

## Đâu là fake đúng nghĩa?
- [x] Kho đơn lưu trong `Dictionary` của bộ nhớ
- [ ] Đối tượng kiểm số lần một hàm được gọi
- [ ] Cổng thanh toán luôn trả về cùng một giá trị
- [ ] Đối tượng trống chỉ để điền tham số hàm
> Fake có hành vi thật nhưng đơn giản hóa.

## Bốn lớp test đặt `CultureInfo.DefaultThreadCurrentCulture` khác nhau. Hậu quả?
- [ ] Trình chạy test dừng ngay khi phát hiện
- [x] Định dạng số ở lớp khác đỏ thất thường
- [ ] Mỗi lớp giữ culture riêng nên không sao
- [ ] Chỉ ảnh hưởng tới các test đồng bộ
> Đó là thiết lập toàn tiến trình.

## Bộ test 12 phút khiến đội gộp nhiều thay đổi rồi mới chạy. Hệ quả?
- [ ] Máy CI hết bộ nhớ khi chạy cả gói lớn
- [x] Đỏ thì khó biết thay đổi nào gây ra
- [ ] Độ phủ giảm dần theo số lần gộp lại
- [ ] Test chập chờn tự biến mất khi chạy ít
> Phản hồi chậm làm mỗi lô lớn hơn và việc khoanh vùng đắt hơn.

## Đẩy `FakeTimeProvider` giúp gì cho vòng thử lại có backoff?
- [ ] Giảm số lần thử cần thiết khi chạy thật
- [x] Kiểm được lịch thử lại mà không chờ thật
- [ ] Làm dịch vụ ngoài phản hồi nhanh hơn
- [ ] Tự bỏ qua mọi lệnh `await` trong hàm
> Thời gian thành đầu vào của test.

## Sửa bug bằng cách viết mã trước rồi thêm test xanh. Thiếu bước nào?
- [ ] Chạy test trên máy thứ hai
- [ ] Tăng độ phủ của cả tệp đó
- [x] Thấy test đỏ trên mã còn lỗi
- [ ] Đặt tên test theo mã bug
> Test chưa từng đỏ thì chưa chứng minh nó bắt được lỗi.

## Dòng nào cho thông báo lỗi hữu ích nhất khi đỏ?
- [ ] `Assert.True(result == PayResult.Paid)`
- [ ] `Assert.NotEqual(PayResult.Declined, result)`
- [ ] `Assert.NotNull(result.ToString())`
- [x] `Assert.Equal(PayResult.Paid, result)`
> Nói rõ mong đợi và thực tế.

## Repository chỉ dựng SQL và ánh xạ. Test hiệu quả nhất?
- [x] Chạy trên PostgreSQL thật
- [ ] So chuỗi SQL với mẫu
- [ ] Đếm số dòng mã được phủ
- [ ] Mock `NpgsqlCommand`
> Điều đáng ngờ là câu SQL có đúng không.

## Khách hàng không quan tâm điều nào dưới đây?
- [ ] Người khác có xem được đơn không
- [ ] Tiền bị trừ mấy lần cho một đơn
- [x] Đơn được đọc từ kho mấy lần
- [ ] Đơn quá 7 ngày có hoàn được không
> Vì thế không nên khóa nó trong test.

## `static` counter làm test đỏ khi chạy cả bộ. Tắt song song thì xanh. Đã sửa xong chưa?
- [ ] Chưa, cần tăng thêm thời gian chờ
- [ ] Rồi, miễn CI cũng tắt song song theo
- [x] Chưa, trạng thái dùng chung vẫn còn đó
- [ ] Rồi, song song là nguồn gốc của vấn đề
> Chạy tuần tự chỉ che; thứ tự chạy đổi là lỗi lộ lại.

## Kết quả `await substitute.ChargeAsync(...)` khi chưa cấu hình `Returns`?
- [x] `false`
- [ ] `true`
- [ ] Ném ngoại lệ
- [ ] Treo mãi mãi
> Task hoàn thành với giá trị mặc định, dễ làm test "từ chối" xanh nhầm.
