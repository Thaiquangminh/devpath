---
title: Test tuần 2: Danh sách liên kết, ngăn xếp, hàng đợi, tìm nhị phân
---

## Khi đảo danh sách liên kết, vì sao phải lưu head.Next trước khi gán lại nó?
- [x] Nếu không sẽ mất đường tới phần còn lại của danh sách
- [ ] Để nút đang xét không trỏ vòng về chính nó
- [ ] Để gán được `previous` ở bước kế tiếp
- [ ] Để nút đầu cũ trở thành nút cuối của danh sách mới
> Gán `head.Next = previous` là cắt liên kết cũ, không lưu thì phần sau mất. `previous` lấy từ nút đang xét chứ không từ `Next`.

## Nút giả (dummy) giúp gì?
- [x] Không phải viết riêng trường hợp chèn hoặc xóa ở đầu danh sách
- [ ] Không phải kiểm tra danh sách rỗng ở mọi hàm có duyệt danh sách
- [ ] Không phải giữ biến `previous` khi xóa một nút nằm ở giữa
- [ ] Không phải duyệt lại từ đầu khi cần chèn thêm vào cuối danh sách
> Nút đầu thật cũng có một nút đứng trước, giống mọi nút khác. Xóa ở giữa thì vẫn cần nút đứng trước.

## Bài "phần tử lớn hơn kế tiếp" trong O(n) dùng cấu trúc nào?
- [x] Ngăn xếp đơn điệu
- [ ] Heap nhỏ nhất ở đỉnh
- [ ] Deque giữ cửa sổ
- [ ] Hai con trỏ
> Stack giữ các phần tử chưa tìm được phần tử lớn hơn. Heap cũng giải được nhưng O(n log n); hai con trỏ không áp dụng vì mảng chưa sắp.

## Khi tính biểu thức hậu tố với stack, hai lần Pop liên tiếp cho gì?
- [x] Toán hạng phải trước, toán hạng trái sau
- [ ] Toán hạng trái trước, toán hạng phải sau
- [ ] Toán hạng phải trước, rồi tới toán tử
- [ ] Hai toán hạng, thứ tự tùy vào toán tử
> Toán hạng phải được đẩy vào sau nên nằm trên đỉnh. Với cộng và nhân thì nhầm không sao, với trừ và chia thì sai.

## BFS tìm được đường ngắn nhất khi nào?
- [x] Khi mọi bước đi có chi phí bằng nhau
- [ ] Khi mọi trọng số đều dương
- [ ] Khi đồ thị không có chu trình
- [ ] Khi các cạnh đã sắp theo trọng số
> Trọng số khác nhau thì cần Dijkstra hoặc thuật toán khác. "Mọi trọng số dương" là điều kiện của Dijkstra.

## Trong BFS nên đánh dấu một ô đã thăm lúc nào?
- [x] Lúc đưa vào hàng đợi
- [ ] Lúc lấy ra khỏi hàng đợi
- [ ] Lúc đã xét xong các ô kề
- [ ] Lúc bắt đầu một lớp mới
> Đánh dấu muộn làm một ô bị đưa vào nhiều lần. Dijkstra thì khác: chốt lúc lấy ra khỏi heap.

## Vì sao viết mid = lo + (hi - lo) / 2?
- [x] Tránh tràn số khi lo + hi vượt giới hạn int
- [ ] Tránh lặp vô hạn khi chỉ còn hai phần tử
- [ ] Để `mid` không bao giờ trùng với `hi`
- [ ] Tránh sai số làm tròn khi `lo + hi` lẻ
> Hai cách bằng nhau về toán, kể cả làm tròn; chỉ khác khi `lo + hi` bị tràn `int`.

## Điều kiện để tìm nhị phân trên không gian đáp án là gì?
- [x] Tính khả thi đơn điệu: đã làm được với v thì làm được với mọi giá trị về một phía của v
- [ ] Đáp án bị chặn trên và dưới bởi hai giá trị tính được, và mọi giá trị ở giữa đều kiểm tra được
- [ ] Hàm kiểm tra chạy trong O(log n) để tổng thời gian không vượt quá O(n log n)
- [ ] Mảng đầu vào phải sắp xếp được mà không làm thay đổi đáp án của bài toán
> Cần đúng một ranh giới giữa vùng sai và vùng đúng. Có cận mà không đơn điệu thì không biết bỏ nửa nào.

## Phát hiện vòng trong danh sách với O(1) bộ nhớ. Cách?
- [x] Con trỏ nhanh và chậm
- [ ] `HashSet` các nút đã qua
- [ ] Đánh dấu vào từng nút
- [ ] So độ dài với `Count`
> Hai con trỏ sẽ gặp nhau. `HashSet` cũng đúng nhưng tốn O(n); đánh dấu vào nút là sửa dữ liệu và cũng tốn O(n).

## Đảo danh sách liên kết tốn bộ nhớ thêm bao nhiêu khi dùng vòng lặp?
- [x] O(1)
- [ ] O(n)
- [ ] O(log n)
- [ ] O(n / 2)
> Chỉ cần ba biến tham chiếu. O(n) là của bản đệ quy, vì ngăn xếp gọi.

## Chèn vào giữa `LinkedList` là O(1) với điều kiện gì?
- [x] Đã đứng sẵn tại nút đó
- [ ] Biết chỉ số cần chèn
- [ ] Danh sách là loại hai chiều
- [ ] Biết giá trị của nút đứng trước
> Biết chỉ số hay giá trị thì tìm tới nút vẫn tốn O(n).

## Kiểm tra ngoặc hợp lệ, cuối chuỗi stack còn phần tử nghĩa là?
- [x] Có ngoặc mở chưa đóng
- [ ] Có ngoặc đóng thừa
- [ ] Có cặp ngoặc khác loại
- [ ] Có ngoặc đóng sai thứ tự
> Phải rỗng mới hợp lệ. Đóng thừa hay sai loại thì bị phát hiện ngay trong lúc duyệt.

## Hình chữ nhật lớn nhất trong biểu đồ cột giải tốt nhất bằng?
- [x] Stack đơn điệu, O(n)
- [ ] Hai con trỏ, O(n)
- [ ] Heap, O(n log n)
- [ ] Quy hoạch động, O(n²)
> Tìm biên nhỏ hơn hai phía. Hai con trỏ là của bài chứa nước nhiều nhất; ở đây cột thấp nằm giữa làm quy tắc dời hỏng.

## Cấu trúc nào hợp cho chức năng hoàn tác?
- [x] Ngăn xếp
- [ ] Hàng đợi
- [ ] Danh sách đã sắp
- [ ] Hàng đợi ưu tiên
> Thao tác sau cùng được hoàn tác trước. Hàng đợi sẽ hoàn tác thao tác **đầu tiên**.

## BFS trên lưới R×C tốn thời gian?
- [x] O(R · C)
- [ ] O(R + C)
- [ ] O(4^(R·C))
- [ ] O(R · C · log C)
> Mỗi ô vào hàng đợi một lần và xét 4 ô kề, nên hằng số 4 không đổi bậc.

## Muốn đường đi ngắn nhất ít bước nhất, chọn?
- [x] BFS
- [ ] DFS
- [ ] Union-Find
- [ ] Sắp xếp tô-pô
> DFS tìm được **một** đường nhưng không bảo đảm ngắn nhất; Union-Find chỉ cho biết có đường hay không.

## Cực đại cửa sổ trượt cỡ k trong O(n). Cấu trúc?
- [x] Deque đơn điệu
- [ ] Stack đơn điệu
- [ ] Max-heap
- [ ] Tổng tiền tố
> Cần bỏ phần tử ở cả hai đầu, stack chỉ bỏ được một đầu. Heap cũng giải được nhưng O(n log n).

## `lo + (hi - lo) / 2` tránh lỗi gì?
- [x] Tràn số nguyên
- [ ] Làm tròn sai
- [ ] Lặp vô hạn
- [ ] Vượt chỉ số
> `lo + hi` có thể vượt `int`. Lặp vô hạn là do cách gán `lo`, `hi`, không phải do công thức này.

## Dấu hiệu nên tìm nhị phân trên đáp án?
- [x] "Nhỏ nhất sao cho làm được"
- [ ] "Đếm số cách để làm được"
- [ ] "Lớn nhất trong mọi đoạn con"
- [ ] "Ngắn nhất giữa hai đỉnh"
> Điều kiện đơn điệu theo đáp án: làm được ở v thì làm được ở mọi giá trị lớn hơn.

## Tìm đỉnh trong mảng không sắp bằng tìm nhị phân tốn?
- [x] O(log n)
- [ ] O(n)
- [ ] O(log² n)
- [ ] O(√n)
> Đi theo phía dốc lên thì chắc chắn có đỉnh, nên mỗi bước bỏ được một nửa.

## Danh sách có vòng dài 6, đoạn trước vòng dài 4. Con trỏ nhanh và chậm có chắc gặp nhau không?
- [x] Có, vì trong vòng khoảng cách giảm 1 mỗi bước
- [ ] Không, vì 6 chẵn nên nhanh có thể nhảy qua chậm
- [ ] Có, nhưng chỉ khi đoạn trước vòng ngắn hơn vòng
- [ ] Không, trừ khi hai con trỏ xuất phát ở hai nút khác nhau
> Nhanh hơn đúng một bước mỗi lượt nên không thể nhảy qua. Độ dài vòng hay đoạn đầu không ảnh hưởng.

## Cần cả "lấy phần tử nhỏ nhất" O(1) và "lấy phần tử mới nhất" O(1). Chọn gì?
- [x] Stack kèm một stack giữ giá trị nhỏ nhất
- [ ] Min-heap, vì đỉnh luôn là phần tử nhỏ nhất
- [ ] `SortedSet`, vì có sẵn `Min` và giữ thứ tự thêm
- [ ] Hàng đợi hai đầu được sắp tăng sau mỗi lần thêm
> Heap và `SortedSet` không nhớ thứ tự thêm vào. Stack phụ ghi giá trị nhỏ nhất ứng với từng độ cao.

## Tìm nhị phân trên mảng `[1,3,5,7]` với `while (lo < hi)`, `hi = n`, tìm vị trí chèn 9. Trả về?
- [x] 4
- [ ] 3
- [ ] -1
- [ ] 5
> Mọi phần tử nhỏ hơn 9 nên `lo` chạy tới n = 4. Khởi tạo `hi = n - 1` sẽ trả 3, là lỗi hay gặp.

## Dữ liệu vào từng số một, cần trung bình của 100 số gần nhất. Cấu trúc gọn nhất?
- [x] Hàng đợi 100 số và một biến tổng
- [ ] Stack 100 số rồi cộng lại mỗi lần hỏi
- [ ] Mảng tất cả số đã nhận kèm tiền tố
- [ ] Min-heap giữ 100 số lớn nhất tới lúc đó
> Số mới vào thì cộng, số cũ nhất ra thì trừ. Giữ mọi số thì bộ nhớ tăng mãi.

## Stack đơn điệu giảm (đáp án "lớn hơn kế tiếp") xử lý `[2, 1, 2, 4]`. Khi gặp 4, stack bị lấy ra mấy phần tử nếu so bằng `<`?
- [x] 2 phần tử
- [ ] 1 phần tử
- [ ] 3 phần tử
- [ ] 0 phần tử
> Gặp số 2 thứ hai thì 1 bị lấy ra, còn hai số 2 (không nhỏ hơn hẳn nhau). Gặp 4 thì lấy cả hai.

## Cần tìm từ biến đổi ngắn nhất: mỗi bước đổi một chữ, mọi từ trung gian có trong từ điển. Mô hình hóa?
- [x] Từ là đỉnh, đổi một chữ là cạnh, chạy BFS
- [ ] Từ là đỉnh, chạy DFS rồi lấy đường đầu tiên thấy
- [ ] Sắp từ điển rồi tìm nhị phân từng từ trung gian
- [ ] Tính khoảng cách sửa giữa từ đầu và từ cuối
> Mỗi bước cùng chi phí nên BFS cho đường ngắn nhất. Khoảng cách sửa bỏ qua điều kiện từ trung gian phải có trong từ điển.

## Danh sách liên kết một triệu nút, hàm đảo viết đệ quy. Rủi ro khi chạy trong .NET?
- [x] Tràn ngăn xếp, tiến trình bị dừng
- [ ] Danh sách bị đảo hai lần nên về như cũ
- [ ] Bộ dọn rác thu hồi các nút chưa đảo tới
- [ ] Chạy đúng, chỉ chậm hơn vòng lặp vài lần
> Mỗi nút một tầng gọi. `StackOverflowException` không bắt được bằng `try/catch`; dùng vòng lặp với ba biến.

## Chia mảng thành m đoạn liên tiếp sao cho tổng lớn nhất là nhỏ nhất. Tìm nhị phân trên đại lượng nào?
- [x] Giá trị tổng lớn nhất được phép của một đoạn
- [ ] Vị trí cắt đầu tiên trong mảng cần phải chia
- [ ] Số đoạn m, từ 1 tới số phần tử của cả mảng
- [ ] Độ dài của đoạn dài nhất trong các đoạn được chia
> Với một mức trần, đếm tham lam số đoạn cần dùng. Trần càng cao thì cần càng ít đoạn, nên có tính đơn điệu.
