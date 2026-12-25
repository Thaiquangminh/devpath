---
title: Test tuần 4: Bảo mật hạ tầng và chuỗi cung ứng
---

## Khóa API vừa lộ trên GitHub công khai. Việc đầu tiên là gì?
- [x] Thu hồi hoặc đổi khóa
- [ ] Xóa commit
- [ ] Tìm người gây ra
- [ ] Chuyển kho sang riêng tư
> Bot có thể đã lấy khóa trong vài phút.

## Vì sao xóa file bí mật ở lớp Docker sau không an toàn?
- [x] Lớp trước vẫn còn chứa file
- [ ] Docker tự khôi phục file
- [ ] File được chép sang máy chủ
- [ ] Lệnh rm không chạy trong Dockerfile
> Mỗi lệnh RUN tạo một lớp, xóa chỉ che đi ở lớp trên.

## CI nên cài thư viện npm bằng lệnh nào?
- [x] npm ci
- [ ] npm install
- [ ] npm update
- [ ] npm install --force
> Nó cài đúng file khóa, không tự đổi phiên bản.

## Vì sao nên ghim GitHub Action theo mã commit?
- [x] Nhãn phiên bản có thể bị dời sang mã độc
- [ ] Mã commit chạy nhanh hơn
- [ ] Nhãn không được hỗ trợ
- [ ] Để giấu phiên bản
> Mã commit đầy đủ thì không đổi được nội dung.

## Gắn docker.sock vào container có rủi ro gì?
- [x] Container điều khiển được Docker và chiếm máy chủ
- [ ] Container chạy chậm
- [ ] Mất mạng
- [ ] Không có rủi ro nếu không có --privileged
> Nó tạo được container mới gắn cả ổ đĩa máy chủ.

## Trong mô hình chia trách nhiệm của cloud, việc nào luôn là của khách hàng?
- [x] Quyền truy cập và dữ liệu
- [ ] Bảo vệ tòa nhà
- [ ] Vá phần mềm ảo hóa
- [ ] Thay ổ cứng hỏng
> Dịch vụ quản lý sẵn cũng không lo hộ hai phần này.

## Bản sao lưu chống mã độc tống tiền tốt cần gì?
- [x] Có bản ở nơi khác không sửa, không xóa được và đã thử khôi phục
- [ ] Nằm cùng máy cho nhanh
- [ ] Cùng tài khoản với production
- [ ] Chỉ cần chạy hằng tháng
> Kẻ tấn công thường xóa bản sao lưu trước.

## Hóa đơn cloud tăng vọt bất thường nên nghĩ tới gì?
- [x] Có thể tài khoản bị chiếm để đào tiền ảo
- [ ] Lỗi hiển thị, bỏ qua
- [ ] Nhà cung cấp tăng giá
- [ ] Cần mua thêm gói
> Cảnh báo chi phí cũng là cảnh báo bảo mật.
