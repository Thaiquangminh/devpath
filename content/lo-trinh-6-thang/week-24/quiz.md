---
title: Test tuần 24: Capstone: hoàn thiện kiến trúc CatHub
---

## Capstone nên chốt phạm vi để làm gì?
- [x] Hoàn thành được và đo được
- [ ] Thêm vô hạn tính năng
- [ ] Tránh viết tài liệu
- [ ] Bỏ test
> Phạm vi rõ kèm tiêu chí xong.

## Vertical slice là?
- [x] Một tính năng xuyên từ API tới DB
- [ ] Làm hết DB trước rồi mới API
- [ ] Chia theo người
- [ ] Chỉ làm UI
> Có thể chạy thử sớm.

## Migration nên được quản lý thế nào?
- [x] Theo phiên bản trong git
- [ ] Sửa tay trên server
- [ ] Không lưu
- [ ] Gộp vào README
> Dựng lại được môi trường.

## Sơ đồ kiến trúc tốt cần?
- [x] Thành phần, luồng dữ liệu, ranh giới
- [ ] Mọi biến trong code
- [ ] Chỉ logo dịch vụ
- [ ] Ảnh chụp IDE
> Người mới đọc hiểu được.

## Pipeline deploy cần có gì khi lỗi?
- [x] Đường rollback
- [ ] Deploy lại liên tục
- [ ] Xóa DB
- [ ] Tắt log
> Rollback phải được thử trước.

## Thêm cache trong capstone cần kèm?
- [x] Cách invalidation và số đo trước sau
- [ ] Không cần đo
- [ ] TTL vô hạn
- [ ] Cache mọi thứ
> Cache không có lý do là nợ.

## Job nền cần theo dõi gì?
- [x] Độ sâu queue, lỗi, thời gian xử lý
- [ ] Màu nút
- [ ] Số file CSS
- [ ] Không cần
> Job lỗi âm thầm rất khó thấy.

## Review capstone nên so với?
- [x] Yêu cầu và tiêu chí đã đặt
- [ ] Số dòng code
- [ ] Độ dài commit
- [ ] Số package
> Đối chiếu kết quả đo.
