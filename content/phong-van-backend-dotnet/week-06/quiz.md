---
title: Test tuần 6: DevOps, hành vi và phỏng vấn thử
---

## Kiểm tra readiness của pod thất bại thì Kubernetes làm gì?
- [x] Ngừng gửi request tới pod đó
- [ ] Khởi động lại pod
- [ ] Xóa Deployment
- [ ] Tăng số bản sao
> Liveness thất bại mới khởi động lại container.

## Vì sao không nên để liveness probe kiểm tra database?
- [x] Database chậm sẽ khiến mọi pod bị khởi động lại hàng loạt
- [ ] Vì Kubernetes cấm truy cập database
- [ ] Vì probe chỉ hỗ trợ TCP
- [ ] Vì database không trả về HTTP
> Khởi động lại ứng dụng không chữa được database.

## Vừa phát hành thì tỉ lệ lỗi tăng vọt. Việc nên làm trước là gì?
- [x] Quay lui để giảm thiệt hại rồi mới điều tra
- [ ] Tìm nguyên nhân gốc trước, giữ nguyên bản lỗi
- [ ] Viết postmortem
- [ ] Tăng độ phủ kiểm thử
> Người dùng cần hệ thống ổn trước, nguyên nhân tìm sau.

## Hạn chế lớn nhất khi kiểm thử bằng EF Core InMemory là gì?
- [x] Không chạy SQL thật và không kiểm tra ràng buộc quan hệ
- [ ] Quá chậm
- [ ] Phải trả phí
- [ ] Không hỗ trợ LINQ
> Dùng Testcontainers với đúng loại database thì đáng tin hơn.

## Gạch đầu dòng CV nào mạnh nhất?
- [x] Giảm thời gian tải trang từ 6 giây xuống 300 ms bằng cách bỏ N+1 và thêm index
- [ ] Phụ trách tối ưu hệ thống
- [ ] Biết tối ưu database
- [ ] Tham gia dự án lớn
> Có hành động cụ thể và kết quả đo được, với điều kiện số liệu là thật.

## Trong STAR, phần nào nên chiếm nhiều thời gian nhất?
- [x] Hành động của chính bạn
- [ ] Bối cảnh
- [ ] Nhiệm vụ
- [ ] Lời cảm ơn
> Người nghe cần biết bạn đã làm gì và vì sao.

## Cách trả lời tốt khi gặp câu hỏi kỹ thuật bạn không biết?
- [x] Nói thật, nêu phần liên quan mình biết rồi suy luận thành tiếng
- [ ] Đoán bừa thật tự tin
- [ ] Im lặng
- [ ] Đổi chủ đề
> Trung thực và cách suy nghĩ được đánh giá cao hơn đoán mò.

## Nhà tuyển dụng gửi đề nghị thấp hơn mong muốn. Nên làm gì?
- [x] Cảm ơn, nêu lý do và mức mong muốn, để ngỏ các phần khác của gói đãi ngộ
- [ ] Từ chối ngay không giải thích
- [ ] Bịa ra một đề nghị cao hơn từ nơi khác
- [ ] Nhận ngay rồi đòi tăng tuần sau
> Thương lượng lịch sự, có cơ sở là chuyện bình thường.
