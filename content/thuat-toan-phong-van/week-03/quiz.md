---
title: Test tuần 3: Đệ quy, cây và heap
---

## Trong Power(x, n), vì sao phải lưu kết quả Power(x, n / 2) vào biến thay vì gọi hai lần?
- [x] Gọi hai lần làm chi phí từ O(log n) thành O(n)
- [ ] Gọi hai lần cho kết quả sai
- [ ] C# không cho gọi đệ quy hai lần
- [ ] Để tránh số âm
> Hai lời gọi mỗi tầng làm cây lời gọi có khoảng n nút.

## Merge sort có độ phức tạp thời gian và bộ nhớ phụ thế nào (bản dùng mảng)?
- [x] O(n log n) thời gian, O(n) bộ nhớ
- [ ] O(n²) thời gian, O(1) bộ nhớ
- [ ] O(n) thời gian, O(n) bộ nhớ
- [ ] O(log n) thời gian, O(log n) bộ nhớ
> log n tầng, mỗi tầng trộn n phần tử, cần mảng phụ để trộn.

## Duyệt cây BST theo thứ tự nào cho ra dãy tăng dần?
- [x] Giữa: trái, nút, phải
- [ ] Trước: nút, trái, phải
- [ ] Sau: trái, phải, nút
- [ ] Theo tầng
> Mọi giá trị bên trái nhỏ hơn nút, bên phải lớn hơn.

## Để kiểm tra một cây có phải BST không, cách nào đúng?
- [x] Truyền khoảng giá trị cho phép (min, max) xuống từng nút
- [ ] Chỉ so mỗi nút với hai con trực tiếp
- [ ] Kiểm tra gốc nằm giữa hai con
- [ ] Đếm số nút hai bên
> Nút cháu có thể vi phạm với ông dù hợp lệ với cha.

## Chèn dãy tăng dần vào BST không tự cân bằng thì sao?
- [x] Cây thành một đường thẳng, tìm kiếm O(n)
- [ ] Cây tự cân bằng, tìm kiếm O(log n)
- [ ] Chương trình báo lỗi
- [ ] Tìm kiếm thành O(1)
> Vì thế thư viện dùng cây đỏ đen và database dùng B-tree.

## Để giữ k phần tử lớn nhất của một luồng dữ liệu, nên dùng gì?
- [x] Min-heap cỡ k
- [ ] Max-heap chứa toàn bộ dữ liệu
- [ ] Ngăn xếp cỡ k
- [ ] Danh sách liên kết
> Đỉnh min-heap là phần tử yếu nhất trong nhóm, tiện để thay.

## PriorityQueue<TElement, TPriority> của .NET lấy ra phần tử nào trước?
- [x] Phần tử có độ ưu tiên nhỏ nhất
- [ ] Phần tử có độ ưu tiên lớn nhất
- [ ] Phần tử vào trước
- [ ] Phần tử ngẫu nhiên
> Nó là min-heap; muốn ngược lại thì truyền comparer.

## DFS trên cây dùng bộ nhớ bao nhiêu cho ngăn xếp?
- [x] O(h) với h là chiều cao cây
- [ ] Luôn O(1)
- [ ] Luôn O(n²)
- [ ] O(số lá)
> Cây cân bằng thì log n, cây lệch thì tới n.
