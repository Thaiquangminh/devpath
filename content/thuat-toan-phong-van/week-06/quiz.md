---
title: Test tuần 6: Sắp xếp, chuỗi, thiết kế cấu trúc và phỏng vấn
---

## List<T>.Sort trong .NET có tính chất nào?
- [x] Không ổn định, xấu nhất O(n log n)
- [ ] Ổn định, xấu nhất O(n²)
- [ ] Ổn định, luôn O(n)
- [ ] Không ổn định, xấu nhất O(n²)
> Introsort chuyển sang heapsort khi đệ quy quá sâu. OrderBy thì ổn định.

## Vì sao không nên viết comparer bằng a - b?
- [x] Phép trừ có thể tràn số và cho dấu sai
- [ ] Vì chậm hơn CompareTo
- [ ] Vì comparer phải trả về bool
- [ ] Vì chỉ dùng được với số dương lẻ
> Ví dụ int.MinValue - 1 ra số dương.

## Quickselect tìm phần tử thứ k với chi phí trung bình bao nhiêu?
- [x] O(n)
- [ ] O(n log n)
- [ ] O(log n)
- [ ] O(k²)
> Mỗi bước chỉ đi vào một phần: n + n/2 + n/4 + …

## Trong Trie, cờ IsWord để làm gì?
- [x] Phân biệt một từ đã thêm với phần đầu của từ khác
- [ ] Đếm số nút
- [ ] Sắp xếp các từ
- [ ] Nén bộ nhớ
> "ca" là tiền tố của "cat" nhưng chưa chắc là một từ đã thêm.

## LRU cache O(1) thường ghép những cấu trúc nào?
- [x] Bảng băm và danh sách liên kết đôi
- [ ] Hai ngăn xếp
- [ ] Heap và mảng
- [ ] Trie và hàng đợi
> Bảng băm trỏ thẳng tới nút, nên gỡ và đưa lên đầu là O(1).

## Vì sao nút trong danh sách của LRU phải chứa cả khóa?
- [x] Khi bỏ mục cuối, cần khóa để xóa khỏi bảng băm
- [ ] Để sắp xếp theo khóa
- [ ] Để danh sách ngắn hơn
- [ ] Để tăng tốc GetHashCode
> Từ nút cuối phải lần ngược được về khóa trong Dictionary.

## Muốn xóa phần tử bất kỳ khỏi mảng trong O(1) khi không cần giữ thứ tự thì làm gì?
- [x] Chép phần tử cuối vào chỗ cần xóa rồi bỏ phần tử cuối
- [ ] Dồn các phần tử phía sau lên
- [ ] Sắp xếp lại mảng
- [ ] Gán null và để đó
> Kỹ thuật này dùng trong RandomizedSet.

## Trong phỏng vấn, nên làm gì ngay sau khi nghe đề?
- [x] Hỏi làm rõ giới hạn, ca biên và nêu ví dụ
- [ ] Viết mã ngay để kịp giờ
- [ ] Im lặng nghĩ tới lời giải tối ưu
- [ ] Nói mình đã làm bài này rồi
> Hiểu sai đề là lỗi tốn thời gian nhất.
