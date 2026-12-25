---
title: Test tuần 5: Quay lui, quy hoạch động và tham lam
---

## Trong quay lui, vì sao phải thêm bản sao của current vào kết quả?
- [x] Vì current còn bị sửa tiếp, thêm thẳng thì mọi kết quả trỏ tới cùng một danh sách
- [ ] Để tiết kiệm bộ nhớ
- [ ] Vì List không cho thêm List
- [ ] Để kết quả được sắp xếp
> List là kiểu tham chiếu.

## Hai dấu hiệu của bài dùng được quy hoạch động là gì?
- [x] Bài toán con lặp lại và lời giải tối ưu ghép từ lời giải tối ưu của bài con
- [ ] Mảng đã sắp xếp và không có phần tử trùng
- [ ] Đồ thị có trọng số âm và có vòng
- [ ] Dữ liệu là chuỗi và rất ngắn
> Không lặp lại thì ghi nhớ không có tác dụng.

## Với đồng xu [1, 3, 4] và số tiền 6, số đồng ít nhất là bao nhiêu?
- [x] 2
- [ ] 3
- [ ] 4
- [ ] 6
> 3 + 3. Tham lam lấy 4 + 1 + 1 cho kết quả 3 đồng, không tối ưu.

## Trong ba lô 0/1 dùng mảng một chiều, vì sao duyệt sức chứa từ lớn xuống nhỏ?
- [x] Để mỗi món chỉ được lấy tối đa một lần
- [ ] Để chạy nhanh hơn
- [ ] Để tránh chỉ số âm
- [ ] Để kết quả được sắp xếp
> Duyệt xuôi sẽ dùng lại giá trị đã tính cả món hiện tại.

## Trong LCS, khi hai ký tự cuối giống nhau thì dp[i, j] bằng gì?
- [x] dp[i-1, j-1] + 1
- [ ] dp[i-1, j] + dp[i, j-1]
- [ ] max(dp[i-1, j], dp[i, j-1]) + 1
- [ ] dp[i-1, j-1]
> Ghép ký tự chung vào LCS của hai phần còn lại.

## Muốn chọn nhiều cuộc họp nhất không chồng nhau, sắp xếp theo gì?
- [x] Thời điểm kết thúc tăng dần
- [ ] Thời điểm bắt đầu tăng dần
- [ ] Độ dài tăng dần
- [ ] Độ dài giảm dần
> Kết thúc sớm nhất để lại nhiều chỗ trống nhất.

## Khi gộp khoảng đã sắp theo điểm đầu, vì sao lấy Max của hai điểm cuối?
- [x] Khoảng sau có thể nằm lọt trong khoảng trước
- [ ] Để tránh số âm
- [ ] Vì khoảng sau luôn dài hơn
- [ ] Để đếm số khoảng
> Ví dụ (1, 10) và (2, 3): kết quả phải là (1, 10).

## Quay lui sinh mọi hoán vị của n phần tử tốn bao nhiêu?
- [x] O(n · n!)
- [ ] O(n²)
- [ ] O(2^n)
- [ ] O(n log n)
> Có n! hoán vị, chép mỗi hoán vị tốn n.
