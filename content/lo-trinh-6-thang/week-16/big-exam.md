---
title: Test lớn 4 (tuần 13–16): Test, Docker, AWS
---

<!-- exercise -->
1. Liệt kê test cần có cho chức năng duyệt đơn.
2. Nêu các điểm chính của Dockerfile multi-stage cho API .NET.
3. Sơ đồ triển khai AWS tối thiểu, an toàn.

<!-- answer -->
1. Unit cho quy tắc domain; integration với PostgreSQL thật (Testcontainers) cho giao dịch và unique index; test đồng thời hai lần duyệt; test phân quyền.
2. Stage build dùng SDK, `dotnet publish`; stage chạy dùng ASP.NET runtime, user không phải root, không chứa secret.
3. ALB (HTTPS) → ECS Fargate trong subnet private → RDS private; secret ở Secrets Manager; quyền qua task role; log ở CloudWatch; đặt budget alert.
