---
title: Test tuần 25: Capstone: reliability, test và documentation
---

## Failure testing là?
- [x] Cố tình gây lỗi có kiểm soát để xem hệ phản ứng
- [ ] Chờ sự cố thật
- [ ] Chỉ test đường đẹp
- [ ] Xóa production
> Bắt đầu ở môi trường thử.

## Test race condition tốt nên?
- [x] Chạy nhiều request đồng thời, lặp lại
- [ ] Một request
- [ ] Đọc code là đủ
- [ ] Tắt transaction
> Lỗi đồng thời xuất hiện ngẫu nhiên.

## Performance baseline cần ghi kèm?
- [x] Điều kiện đo: dữ liệu, tải, cấu hình
- [ ] Chỉ một con số
- [ ] Tên người đo
- [ ] Không gì
> Không cùng điều kiện thì không so được.

## Runbook tốt là?
- [x] Các bước cụ thể người khác làm theo được
- [ ] Tài liệu lý thuyết dài
- [ ] Trí nhớ của một người
- [ ] Danh sách ý tưởng
> Dùng lúc đang áp lực.

## Security review nên kiểm tra đầu tiên?
- [x] Phân quyền theo đối tượng và secret
- [ ] Màu UI
- [ ] Tên biến
- [ ] Số commit
> Đây là lỗi phổ biến và nặng.

## Trình bày kiến trúc nên nhấn vào?
- [x] Vấn đề, lựa chọn, đánh đổi
- [ ] Danh sách thư viện
- [ ] Từng file
- [ ] Lịch sử git
> Đánh đổi cho thấy hiểu sâu.

## README cần cho phép điều gì?
- [x] Người mới chạy được dự án
- [ ] Ẩn cách chạy
- [ ] Lưu mật khẩu
- [ ] Thay test
> Thử trên máy sạch.

## Test chập chờn (flaky) nên xử lý?
- [x] Tìm nguyên nhân và sửa sớm
- [ ] Chạy lại đến khi xanh
- [ ] Xóa toàn bộ test
- [ ] Bỏ CI
> Nếu không, mọi người mất tin vào test.
