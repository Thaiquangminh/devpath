---
title: Test tuần 1: Độ phức tạp, mảng và bảng băm
---

## Một vòng lặp n lần, bên trong có vòng for (j = 1; j < n; j *= 2). Độ phức tạp là gì?
- [x] O(n log n)
- [ ] O(n²)
- [ ] O(n)
- [ ] O(log n)
> j nhân đôi mỗi lần nên vòng trong chạy khoảng log n bước.

## Vì sao List<T>.Add được xem là O(1) amortized?
- [x] Thỉnh thoảng phải chép sang mảng gấp đôi, nhưng chia đều cho mọi lần Add thì mỗi lần vẫn là hằng số
- [ ] Vì List không bao giờ phải cấp lại bộ nhớ
- [ ] Vì List dùng danh sách liên kết
- [ ] Vì hệ điều hành chép hộ
> Tổng chi phí chép cho n lần Add là O(n).

## Với quy ước p[0] = 0 và p[i] là tổng i phần tử đầu, tổng đoạn từ l đến r (tính cả hai đầu) là gì?
- [x] p[r + 1] - p[l]
- [ ] p[r] - p[l]
- [ ] p[r] - p[l - 1]
- [ ] p[r + 1] - p[l + 1]
> p[r + 1] gồm các phần tử 0..r, trừ đi các phần tử 0..l-1.

## Đề cho n ≤ 200.000. Mức nào là mục tiêu hợp lý?
- [x] O(n log n)
- [ ] O(n²)
- [ ] O(2^n)
- [ ] O(n³)
> n² là 4·10^10 phép tính, quá chậm; n log n chỉ khoảng 3,5 triệu.

## Điều gì bắt buộc với hai khóa bằng nhau theo Equals trong Dictionary?
- [x] Phải có cùng GetHashCode
- [ ] Phải là cùng một tham chiếu
- [ ] Phải là kiểu string
- [ ] Phải được thêm vào cùng lúc
> Khác hash code thì bảng tìm ở ngăn khác và không thấy khóa.

## Khi đếm đoạn con có tổng k bằng prefix sum và Dictionary, vì sao phải khởi tạo số lần xuất hiện của prefix 0 là 1?
- [x] Để đếm được các đoạn bắt đầu từ đầu mảng
- [ ] Để tránh chia cho 0
- [ ] Để Dictionary không rỗng
- [ ] Để xử lý số âm
> Đoạn từ đầu mảng có tổng k cần một prefix rỗng bằng 0.

## Vì sao cửa sổ trượt tìm đoạn có tổng ≥ target bị sai khi mảng có số âm?
- [x] Giãn cửa sổ chưa chắc làm tổng tăng nên quy tắc co, giãn không còn đúng
- [ ] C# không cộng được số âm
- [ ] Cửa sổ sẽ dài hơn mảng
- [ ] Bộ nhớ tăng lên O(n²)
> Kỹ thuật này cần tính đơn điệu của tổng.

## Cửa sổ trượt có vòng while bên trong vòng for. Vì sao vẫn là O(n)?
- [x] Con trỏ trái chỉ tiến, tổng số bước tối đa là n
- [ ] Vòng while chỉ chạy một lần
- [ ] Trình biên dịch tối ưu vòng while
- [ ] Thật ra nó là O(n²)
> Mỗi phần tử vào cửa sổ một lần và ra tối đa một lần.
