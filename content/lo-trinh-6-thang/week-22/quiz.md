---
title: Test tuần 22: Refactor, technical debt và quyết định kiến trúc
---

## Technical debt là gì?
- [x] Cái giá trả sau của lựa chọn nhanh trước mắt
- [ ] Mọi dòng code cũ
- [ ] Tiền AWS
- [ ] Số bug bằng 0
> Ghi rõ tác động để ưu tiên.

## ADR ghi gì?
- [x] Bối cảnh, quyết định, hệ quả
- [ ] Mật khẩu
- [ ] Danh sách commit
- [ ] Lịch nghỉ
> Người sau hiểu vì sao.

## Trước khi refactor nên có?
- [x] Test mô tả hành vi hiện tại
- [ ] Nhánh xóa test
- [ ] Deploy thẳng
- [ ] Đổi luôn tính năng
> Giữ hành vi không đổi.

## Strangler fig là?
- [x] Thay dần hệ cũ từng phần
- [ ] Viết lại toàn bộ một lần
- [ ] Xóa hệ cũ trước
- [ ] Một loại index
> Giảm rủi ro.

## Coupling cao gây gì?
- [x] Đổi một chỗ vỡ nhiều chỗ
- [ ] Tăng hiệu năng chắc chắn
- [ ] Ít bug hơn
- [ ] Dễ test hơn
> Mục tiêu là coupling thấp, cohesion cao.

## Thay đổi nào phá vỡ API?
- [x] Xóa hoặc đổi nghĩa một trường
- [ ] Thêm trường tùy chọn
- [ ] Thêm endpoint
- [ ] Tăng tốc
> Client cũ có thể hỏng.

## Khi nào chấp nhận code khó đọc hơn để nhanh hơn?
- [x] Khi số đo chứng minh đó là nút thắt
- [ ] Luôn luôn
- [ ] Khi thích
- [ ] Không bao giờ đo
> Ghi chú lý do bên cạnh.

## Quyết định khó đảo ngược nên?
- [x] Cân nhắc kỹ và ghi ADR
- [ ] Quyết trong 1 phút
- [ ] Không ghi
- [ ] Để mỗi người làm một kiểu
> Chi phí sửa sai cao.
