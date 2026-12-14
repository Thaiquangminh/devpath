---
title: Test tuần 12: Architecture và clean boundaries
---

## Trong Clean Architecture, chiều phụ thuộc hướng về đâu?
- [x] Vào trong, về domain
- [ ] Ra hạ tầng
- [ ] Về UI
- [ ] Hai chiều
> Domain không biết DB hay HTTP.

## Quy tắc "mèo chỉ được nhận nuôi khi còn available" thuộc tầng nào?
- [x] Domain
- [ ] Controller
- [ ] Frontend
- [ ] Migration
> Đây là quy tắc nghiệp vụ.

## Fat controller là gì?
- [x] Controller ôm cả nghiệp vụ và truy vấn
- [ ] Controller có nhiều route
- [ ] File lớn do comment
- [ ] Controller không có constructor
> Khó test và khó thay đổi.

## DbContext của EF Core đã đóng vai trò gì?
- [x] Unit of Work, DbSet gần giống repository
- [ ] Load balancer
- [ ] Message broker
- [ ] Logger
> Thêm lớp bọc cần có lý do.

## CQRS mức vừa đủ là?
- [x] Tách model đọc và ghi, không bắt buộc hai DB
- [ ] Bắt buộc event sourcing
- [ ] Hai ngôn ngữ
- [ ] Hai frontend
> Chỉ tách khi mang lại lợi ích.

## Value object khác entity?
- [x] So sánh theo giá trị, không có định danh
- [ ] Luôn có id
- [ ] Luôn là bảng riêng
- [ ] Luôn thay đổi được
> Ví dụ Money, Address.

## Anemic domain model là?
- [x] Đối tượng chỉ có dữ liệu, quy tắc nằm rải bên ngoài
- [ ] Domain quá nhiều method
- [ ] Không có database
- [ ] Domain dùng enum
> Quy tắc dễ bị lặp và bỏ sót.

## Ranh giới module tốt nghĩa là?
- [x] Module giao tiếp qua hợp đồng công khai
- [ ] Truy cập thẳng bảng của nhau
- [ ] Mọi class public
- [ ] Dùng chung biến static
> Đổi bên trong không lan ra ngoài.
