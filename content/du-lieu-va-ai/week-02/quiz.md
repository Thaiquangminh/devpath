---
title: Test tuần 2: Xử lý và phân tích dữ liệu
---

## Vì sao đọc CSV có số điện thoại bằng kiểu chữ?
- [x] Để không mất số 0 ở đầu
- [ ] Để chạy nhanh hơn
- [ ] Để file nhỏ hơn
- [ ] Vì CSV không chứa số
> Tự đoán kiểu sẽ biến 090… thành số.

## Doanh thu tăng gấp đôi sau khi JOIN bảng khách hàng. Nguyên nhân hay gặp nhất?
- [x] Khóa ở bảng khách bị trùng
- [ ] Sai múi giờ
- [ ] Thiếu index
- [ ] Dữ liệu bị nén
> Mỗi dòng đơn bị nhân theo số dòng khách trùng.

## Cột thu nhập thiếu 20%, chủ yếu ở người thu nhập cao. Nên làm gì?
- [x] Thêm cột đánh dấu bị thiếu và xử lý riêng
- [ ] Điền 0
- [ ] Xóa cả cột ngay
- [ ] Điền giá trị lớn nhất
> Bản thân việc thiếu đã mang thông tin.

## Hai chuỗi 'Huế' nhìn y hệt nhưng so sánh khác nhau. Vì sao?
- [x] Khác dạng chuẩn hóa Unicode
- [ ] Khác phông chữ
- [ ] Khác múi giờ
- [ ] Khác kiểu số
> Đưa về cùng một dạng NFC trước khi so.

## Hàm cửa sổ khác GROUP BY ở điểm nào?
- [x] Giữ nguyên từng dòng
- [ ] Luôn nhanh hơn
- [ ] Không dùng được với sum
- [ ] Chỉ chạy trên OLAP
> GROUP BY gộp nhiều dòng thành một.

## Lấy đơn mới nhất của mỗi khách bằng SQL thì dùng gì?
- [x] row_number() theo khách, sắp ngày giảm dần, lọc = 1
- [ ] count(*) theo khách
- [ ] lag() theo ngày
- [ ] avg() OVER ()
> Bọc trong CTE rồi mới lọc được.

## Pipeline 'chạy lại không sai' cần gì?
- [x] Upsert theo khóa hoặc ghi đè theo phân vùng
- [ ] Chạy đúng một lần mỗi ngày
- [ ] INSERT kèm now()
- [ ] Máy chủ mạnh hơn
> Chạy hai lần vẫn ra cùng kết quả.

## Vì sao tải tăng dần nên lùi mốc lại vài phút?
- [x] Để không bỏ sót dòng được ghi muộn
- [ ] Để giảm số dòng
- [ ] Để tránh múi giờ
- [ ] Để tăng tốc
> Phần trùng do lấy lùi được upsert xử lý.

## Biểu đồ cột có trục bắt đầu từ 90 gây ra điều gì?
- [x] Phóng đại khác biệt
- [ ] Làm số nhỏ đi
- [ ] Không ảnh hưởng
- [ ] Làm mất nhãn
> Mắt so chiều dài cột nên trục phải từ 0.

## Thưởng nhân viên theo số ticket đóng, ticket bị đóng khi chưa xong. Đó là minh họa của?
- [x] Định luật Goodhart
- [ ] Nghịch lý Simpson
- [ ] Quy tắc số 3
- [ ] Trôi dữ liệu
> Chỉ số thành mục tiêu thì thôi là thước đo tốt.
