---
title: Test tuần 3: Đệ quy, cây và heap
---

## Trong Power(x, n), vì sao phải lưu kết quả Power(x, n / 2) vào biến thay vì gọi hai lần?
- [x] Gọi hai lần làm chi phí từ O(log n) thành O(n)
- [ ] Gọi hai lần làm ngăn xếp sâu gấp đôi nên dễ tràn
- [ ] Gọi hai lần làm chi phí từ O(log n) thành O(2ⁿ)
- [ ] Gọi hai lần cho kết quả sai khi n là số lẻ
> Hai lời gọi mỗi tầng làm cây lời gọi có khoảng n nút. Độ sâu vẫn là log n vì hai lời gọi chạy lần lượt.

## Merge sort có độ phức tạp thời gian và bộ nhớ phụ thế nào (bản dùng mảng)?
- [x] O(n log n) thời gian, O(n) bộ nhớ
- [ ] O(n log n) thời gian, O(1) bộ nhớ
- [ ] O(n log n) thời gian, O(log n) bộ nhớ
- [ ] O(n) thời gian, O(n) bộ nhớ
> log n tầng, mỗi tầng trộn n phần tử, cần mảng phụ để trộn. O(log n) bộ nhớ là của quick sort, chỉ gồm ngăn xếp.

## Duyệt cây BST theo thứ tự nào cho ra dãy tăng dần?
- [x] Giữa: trái, nút, phải
- [ ] Trước: nút, trái, phải
- [ ] Sau: trái, phải, nút
- [ ] Theo tầng: từ gốc xuống
> Mọi giá trị bên trái nhỏ hơn nút, bên phải lớn hơn, nên nút phải đứng giữa.

## Để kiểm tra một cây có phải BST không, cách nào đúng?
- [x] Truyền khoảng giá trị cho phép (min, max) xuống từng nút
- [ ] So mỗi nút với hai con trực tiếp của nó
- [ ] So nút lớn nhất bên trái với con phải
- [ ] Duyệt trước rồi kiểm tra dãy tăng dần
> Nút cháu có thể vi phạm với ông dù hợp lệ với cha. Duyệt **giữa** rồi kiểm tra dãy tăng dần cũng đúng, còn duyệt trước thì không.

## Chèn dãy tăng dần vào BST không tự cân bằng thì sao?
- [x] Cây thành một đường thẳng, tìm kiếm O(n)
- [ ] Cây lệch nhưng vẫn cao O(log n), tìm chậm hơn chút
- [ ] Cây phải xoay lại liên tục, mỗi lần chèn O(n)
- [ ] Cây lệch phải, chèn O(1) còn tìm O(log n)
> Vì thế thư viện dùng cây đỏ đen và database dùng B-tree. Cây thường không xoay; chèn cũng thành O(n) vì phải đi hết đường.

## Để giữ k phần tử lớn nhất của một luồng dữ liệu, nên dùng gì?
- [x] Min-heap cỡ k
- [ ] Max-heap cỡ k
- [ ] Hàng đợi cỡ k
- [ ] Max-heap chứa tất cả
> Đỉnh min-heap là phần tử yếu nhất trong nhóm, tiện để thay. Max-heap chứa tất cả cũng ra kết quả nhưng tốn O(n) bộ nhớ.

## PriorityQueue<TElement, TPriority> của .NET lấy ra phần tử nào trước?
- [x] Phần tử có độ ưu tiên nhỏ nhất
- [ ] Phần tử có độ ưu tiên lớn nhất
- [ ] Phần tử nhỏ nhất theo `TElement`
- [ ] Phần tử vào sớm nhất
> Nó là min-heap theo `TPriority`; muốn ngược lại thì truyền comparer.

## DFS trên cây dùng bộ nhớ bao nhiêu cho ngăn xếp?
- [x] O(h) với h là chiều cao cây
- [ ] O(w) với w là bề rộng lớn nhất
- [ ] O(log n) với mọi cây
- [ ] O(1) nếu không tạo mảng
> Cây cân bằng thì h là log n, cây lệch thì tới n. O(w) là của BFS.

## Thiếu điểm dừng trong đệ quy dẫn tới?
- [x] Tràn ngăn xếp
- [ ] Lặp vô hạn, CPU 100%
- [ ] Hết bộ nhớ heap
- [ ] Trả về giá trị mặc định
> Mỗi lời gọi thêm một khung nên ngăn xếp cạn rất nhanh, khác với `while (true)` chạy mãi.

## Merge sort tốn thời gian và bộ nhớ?
- [x] O(n log n) và O(n)
- [ ] O(n log n) và O(1)
- [ ] O(n log n) và O(log n)
- [ ] O(n²) và O(n)
> Cần mảng phụ khi trộn. O(1) là của heap sort, O(log n) là của quick sort.

## Hai lời gọi con mỗi cái giảm 1, chi phí cỡ?
- [x] O(2^n)
- [ ] O(n²)
- [ ] O(2n)
- [ ] O(n · 2)
> Số lời gọi nhân đôi mỗi tầng, mà có n tầng. O(2n) là khi mỗi tầng chỉ **cộng** thêm hai lời gọi.

## Muốn xóa cả cây, cần thăm con trước cha. Thứ tự?
- [x] Sau (post-order)
- [ ] Trước (pre-order)
- [ ] Giữa (in-order)
- [ ] Theo tầng từ gốc
> Cha phải chờ hai con xử lý xong. Duyệt giữa mới xong con trái đã tới cha.

## DFS trên cây n nút cao h tốn bộ nhớ?
- [x] O(h)
- [ ] O(log n)
- [ ] O(n), kể cả cây cân bằng
- [ ] O(số lá)
> Độ sâu ngăn xếp bằng chiều cao. O(log n) chỉ đúng khi cây cân bằng.

## Dựng lại cây duy nhất cần hai cách duyệt nào khi không có dấu rỗng?
- [x] Có một dãy duyệt giữa
- [ ] Có một dãy duyệt trước
- [ ] Có một dãy duyệt sau
- [ ] Có một dãy theo tầng
> Duyệt giữa tách được hai nhánh khi đã biết gốc. Trước và sau cùng nhau vẫn thiếu thông tin này.

## Database chọn B-tree thay cây nhị phân vì?
- [x] Mỗi trang chứa nhiều khóa, cây thấp
- [ ] Cây nhị phân phải khóa cả cây khi ghi
- [ ] Tìm trong B-tree là O(1) nhờ đánh số trang
- [ ] B-tree không cần cân bằng lại khi xóa
> Cả hai đều O(log n) phép so, nhưng cây thấp thì ít lần đọc đĩa, mà đọc đĩa mới là phần đắt.

## Tìm mọi khóa trong khoảng ở BST, tối ưu bằng gì?
- [x] Cắt nhánh ngoài khoảng
- [ ] Dừng ở nút đầu tiên trong khoảng
- [ ] Đi từ gốc tới hai đầu khoảng
- [ ] Duyệt giữa rồi tìm nhị phân
> Thứ tự cho biết nhánh nào vô ích, còn mọi nút trong khoảng thì vẫn phải thăm.

## Đỉnh min-heap là gì?
- [x] Phần tử nhỏ nhất
- [ ] Trung vị
- [ ] Phần tử vào sớm nhất
- [ ] Phần tử lớn nhất
> Cha không lớn hơn con. Ngoài đỉnh ra thì các phần tử khác không theo thứ tự hoàn toàn.

## Top k từ n phần tử bằng heap cỡ k tốn?
- [x] O(n log k)
- [ ] O(k log n)
- [ ] O(n + k log n)
- [ ] O(n · k)
> Mỗi phần tử tốn tối đa log k. O(n + k log n) là cách khác: dựng heap từ cả n phần tử rồi lấy ra k lần.

## Trộn k danh sách đã sắp, tổng n phần tử. Chi phí với heap?
- [x] O(n log k)
- [ ] O(n log n)
- [ ] O(n · k)
- [ ] O(k log n)
> Heap giữ một đầu mỗi danh sách nên mỗi lần lấy tốn log k. O(n log n) là khi gộp hết rồi sắp lại, bỏ phí phần đã sắp.

## Con của nút ở chỉ số i trong mảng heap nằm ở đâu?
- [x] 2i+1 và 2i+2
- [ ] 2i và 2i+1
- [ ] 2i-1 và 2i
- [ ] i+1 và i+2
> Ở đây chỉ số bắt đầu từ 0. 2i và 2i+1 là công thức khi đánh số từ 1.

## Merge sort trên danh sách liên kết hợp hơn quicksort vì sao?
- [x] Chỉ đọc tuần tự và trộn bằng cách nối lại nút
- [ ] Danh sách liên kết cho phép truy cập giữa trong O(1)
- [ ] Quicksort không chạy được nếu dữ liệu không là mảng
- [ ] Merge sort chỉ cần O(n) phép so trên danh sách này
> Trộn không cần mảng phụ. Quicksort vẫn viết được, nhưng mất lợi thế truy cập ngẫu nhiên và chọn mốc tốt khó hơn.

## Cây nhị phân hoàn chỉnh có 1.023 nút. Chiều cao tính theo số tầng là?
- [x] 10 tầng
- [ ] 9 tầng
- [ ] 11 tầng
- [ ] 512 tầng
> 2¹⁰ − 1 = 1.023. 512 là số lá của cây đó.

## Hàm kiểm tra cân bằng trả về chiều cao, và trả -1 khi thấy lệch. Lợi ích so với gọi `Height` riêng ở mỗi nút?
- [x] Mỗi nút chỉ được thăm một lần nên còn O(n)
- [ ] Không cần đệ quy nữa nên không tốn ngăn xếp
- [ ] Kết quả chính xác hơn với cây có giá trị âm
- [ ] Có thể dừng ở gốc mà không cần xuống các lá
> Một lượt đi lên mang cả hai thông tin, và -1 truyền thẳng lên để bỏ qua phần còn lại.

## Hệ thống cần liên tục lấy việc gấp nhất và thêm việc mới. Mảng luôn giữ sắp xếp kém heap ở đâu?
- [x] Thêm việc mới tốn O(n) vì phải dời phần tử
- [ ] Lấy việc gấp nhất tốn O(n) vì phải tìm lại
- [ ] Không cho phép hai việc có cùng độ ưu tiên
- [ ] Cần gấp đôi bộ nhớ so với heap cùng số việc
> Mảng sắp với việc gấp ở cuối thì lấy O(1), tìm chỗ chèn O(log n), nhưng dời thì O(n). Heap cả hai là O(log n).

## Dãy duyệt trước của một BST là `[5,3,2,4,8]`. Con phải của gốc là nút nào?
- [x] 8
- [ ] 3
- [ ] 4
- [ ] 2
> Duyệt trước cho gốc 5 đứng đầu, các số nhỏ hơn 5 thuộc nhánh trái, số đầu tiên lớn hơn 5 là gốc nhánh phải.

## Đệ quy đếm số nút: `return Count(l) + Count(r);` với null trả 0. Kết quả luôn là gì?
- [x] 0, vì không ai cộng chính nút hiện tại
- [ ] Số lá, vì chỉ có lá mới được tính là 1
- [ ] Số nút trừ 1, vì gốc bị bỏ sót lại
- [ ] Đúng số nút, vì mỗi nút được gọi một lần
> Mọi giá trị đều cộng từ các số 0. Phải là `1 + Count(l) + Count(r)`.

## Dữ liệu 100 GB, RAM 4 GB, cần sắp xếp. Ý tưởng nào của tuần này dùng được?
- [x] Sắp từng phần rồi trộn k file bằng heap
- [ ] Đưa hết vào BST vì cây không cần nhiều bộ nhớ
- [ ] Quickselect nhiều lần cho từng vị trí một
- [ ] Dựng một heap chứa toàn bộ dữ liệu trên RAM
> Sắp xếp ngoài: mỗi phần vừa RAM được sắp và ghi ra đĩa, lúc trộn chỉ giữ một khối nhỏ của mỗi file.

## Tìm số lớn thứ k: heap cỡ k tốn O(n log k), quickselect trung bình O(n). Khi nào vẫn chọn heap?
- [x] Dữ liệu tới dần dần và không giữ được hết
- [ ] Khi k gần bằng n nên heap sẽ nhỏ gọn hơn nhiều
- [ ] Khi mảng đã sắp sẵn nên heap chạy trong O(1)
- [ ] Khi cần giữ nguyên thứ tự của các phần tử nhỏ
> Quickselect cần cả mảng trong bộ nhớ và làm đổi thứ tự. Heap chỉ giữ k phần tử và luôn có đáp án tới thời điểm hiện tại.
