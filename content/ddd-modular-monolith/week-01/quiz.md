---
title: Test tuần 1: Khám phá nghiệp vụ và chia ranh giới
---

## Phần nào của DDD đáng dùng cho hầu hết dự án?
- [x] Phần chiến lược: ngôn ngữ chung và ranh giới
- [ ] Phần chiến thuật: mỗi bảng là một aggregate riêng
- [ ] Event sourcing cho mọi thay đổi dữ liệu
- [ ] Repository và interface cho từng entity
> Phần chiến thuật chỉ đáng ở nơi quy tắc phức tạp.

## Subdomain chung (generic) nên xử lý thế nào?
- [x] Mua hoặc dùng giải pháp có sẵn
- [ ] Giao cho người giỏi nhất tự xây
- [ ] Áp dụng DDD đầy đủ
- [ ] Bỏ khỏi sản phẩm
> Nó không tạo ra khác biệt với đối thủ.

## Giấy đỏ trong event storming đánh dấu điều gì?
- [x] Thắc mắc hoặc tranh cãi chưa giải quyết
- [ ] Sự kiện quan trọng nhất của cả quy trình nghiệp vụ
- [ ] Hệ thống bên ngoài mà quy trình phải gọi
- [ ] Đoạn mã cũ đang lỗi và cần được sửa
> Đó thường là sản phẩm giá trị nhất của buổi làm việc.

## Vì sao đi ngược từ sự kiện cuối về đầu?
- [x] Để lộ ra các bước còn thiếu
- [ ] Để tiết kiệm thời gian
- [ ] Để xác định công nghệ
- [ ] Để chia việc đều cho cả đội
> Câu hỏi "trước đó phải có gì" rất hiệu quả.

## Bounded context là gì?
- [x] Phạm vi mà mỗi thuật ngữ có đúng một nghĩa
- [ ] Một nhóm bảng trong database có khóa ngoại với nhau
- [ ] Một microservice bắt buộc phải triển khai riêng
- [ ] Một thư mục gom mọi entity dùng chung
> Ngoài phạm vi đó, cùng một từ có thể mang nghĩa khác.

## Tích hợp với hệ thống cũ có mô hình khó hiểu nên dùng gì?
- [x] Anti-corruption layer
- [ ] Shared kernel
- [ ] Dùng thẳng mô hình của họ khắp nơi
- [ ] Sao chép database của họ
> Lớp dịch giữ cho mô hình của mình sạch.

## Luật nào của modular monolith hay bị vi phạm nhất?
- [x] Không đọc bảng của module khác
- [ ] Một ứng dụng một lần triển khai
- [ ] Mỗi module có endpoint
- [ ] Có dự án Host
> Một câu JOIN chéo là một ranh giới đã mất.

## Vì sao nên bắt đầu bằng modular monolith thay vì microservices?
- [x] Đổi ranh giới còn rẻ khi chưa hiểu hết nghiệp vụ
- [ ] Microservices không hỗ trợ tốt cho ứng dụng viết bằng .NET
- [ ] Monolith luôn chạy nhanh hơn trong mọi trường hợp
- [ ] Monolith thì không cần viết kiểm thử tích hợp
> Ranh giới sai qua mạng rất đắt để sửa.
