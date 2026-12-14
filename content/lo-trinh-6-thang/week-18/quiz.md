---
title: Test tuần 18: Production readiness và vận hành
---

## SLI là gì?
- [x] Chỉ số đo được về chất lượng dịch vụ
- [ ] Hợp đồng phạt
- [ ] Mục tiêu doanh thu
- [ ] Công cụ deploy
> SLO là mục tiêu đặt trên SLI.

## Error budget của SLO 99,9% là?
- [x] 0,1% được phép lỗi
- [ ] 99,9% lỗi
- [ ] 1% lỗi
- [ ] Không có
> Hết ngân sách thì ưu tiên ổn định.

## Cảnh báo tốt nên dựa vào?
- [x] Triệu chứng người dùng thấy
- [ ] Mọi lần CPU nhấp nhô
- [ ] Số dòng code
- [ ] Giờ trong ngày
> Giảm mệt mỏi vì cảnh báo.

## Việc đầu tiên trong sự cố là?
- [x] Giảm ảnh hưởng cho người dùng
- [ ] Tìm người có lỗi
- [ ] Refactor
- [ ] Viết slide
> Rollback thường nhanh nhất.

## Postmortem nên có tính chất gì?
- [x] Không đổ lỗi cá nhân, có hành động cụ thể
- [ ] Chỉ ghi tên người sai
- [ ] Giữ kín với team
- [ ] Không cần timeline
> Mục tiêu là sửa hệ thống.

## RPO là gì?
- [x] Lượng dữ liệu tối đa chấp nhận mất, tính theo thời gian
- [ ] Thời gian khôi phục
- [ ] Số request mỗi giây
- [ ] Chi phí backup
> RTO là thời gian khôi phục.

## Backup chỉ đáng tin khi?
- [x] Đã thử restore thành công
- [ ] File tồn tại
- [ ] Chạy hằng ngày
- [ ] Dung lượng lớn
> Restore thử mới chứng minh được.

## Cách giảm chi phí đúng?
- [x] Đo, tìm khoản lớn rồi chỉnh đúng cỡ
- [ ] Tắt backup
- [ ] Tắt log mọi nơi
- [ ] Xóa giám sát
> Không đánh đổi an toàn một cách mù quáng.
