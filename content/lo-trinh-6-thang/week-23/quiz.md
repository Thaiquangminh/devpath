---
title: Test tuần 23: Observability nâng cao và tối ưu theo số liệu
---

## Trace id dùng để làm gì?
- [x] Nối log và span của cùng một request
- [ ] Đặt tên bảng
- [ ] Mã hóa
- [ ] Đếm user
> Theo dõi xuyên service.

## Span là gì?
- [x] Một đơn vị công việc trong trace, có thời lượng
- [ ] Một bảng log
- [ ] Một server
- [ ] Một index
> Span lồng nhau cho thấy thời gian đi đâu.

## Label metric nào nguy hiểm vì cardinality cao?
- [x] userId
- [ ] method
- [ ] status code
- [ ] region
> Mỗi giá trị tạo một chuỗi số liệu.

## Metric phù hợp để đo phân bố latency?
- [x] Histogram
- [ ] Counter
- [ ] Chuỗi log
- [ ] Boolean
> Từ histogram tính được percentile.

## RED method gồm?
- [x] Rate, Errors, Duration
- [ ] Read, Edit, Delete
- [ ] RAM, Egress, Disk
- [ ] Retry, Event, DNS
> Dùng cho dịch vụ nhận request.

## Regression guard hiệu năng là?
- [x] Kiểm tra tự động so với ngưỡng baseline
- [ ] Tắt test
- [ ] Chỉ nhìn bằng mắt
- [ ] Khóa nhánh main mãi
> Phát hiện chậm đi sớm.

## View nào cho biết query tốn tổng thời gian nhất?
- [x] pg_stat_statements
- [ ] pg_tables
- [ ] pg_roles
- [ ] pg_views
> Đây là extension cần bật.

## Phát hiện index ít dùng bằng?
- [x] pg_stat_user_indexes (idx_scan)
- [ ] information_schema.columns
- [ ] SELECT version()
- [ ] pg_sleep
> Kiểm tra cả replica và chu kỳ dài trước khi xóa.
