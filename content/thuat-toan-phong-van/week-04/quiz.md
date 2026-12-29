---
title: Test tuần 4: Đồ thị
---

## Đồ thị thưa với hàng triệu đỉnh nên biểu diễn bằng gì?
- [x] Danh sách kề
- [ ] Ma trận kề
- [ ] Ma trận bit
- [ ] Bảng băm mọi cặp đỉnh
> Danh sách kề tốn O(V + E), ma trận tốn O(V²) dù mỗi ô chỉ một bit.

## Vì sao khi đếm thành phần liên thông phải lặp qua mọi đỉnh làm điểm bắt đầu?
- [x] Đồ thị có thể không liên thông nên một lần duyệt chưa chắc tới hết
- [ ] Một lần duyệt chỉ thăm các đỉnh kề trực tiếp với điểm bắt đầu
- [ ] Điểm bắt đầu khác nhau có thể cho số thành phần khác nhau
- [ ] Đỉnh có nhiều cạnh phải được duyệt lại đủ số lần bằng bậc
> Mỗi lần bắt đầu từ đỉnh chưa thăm là thêm một thành phần. Một lần duyệt thăm hết thành phần của nó, và kết quả không phụ thuộc thứ tự.

## Trong thuật toán Kahn, dấu hiệu nào cho biết đồ thị có vòng?
- [x] Kết quả có ít đỉnh hơn tổng số đỉnh
- [ ] Hàng đợi có lúc chứa nhiều hơn một đỉnh
- [ ] Có đỉnh được đưa vào hàng đợi hai lần
- [ ] Bậc vào của một đỉnh giảm xuống dưới 0
> Các đỉnh trong vòng không bao giờ có bậc vào bằng 0. Hàng đợi có nhiều đỉnh chỉ nói rằng có nhiều thứ tự hợp lệ.

## Phát hiện vòng trong đồ thị có hướng bằng DFS cần mấy trạng thái cho mỗi đỉnh?
- [x] Ba: chưa thăm, đang xử lý, đã xong
- [ ] Hai: đã thăm và chưa thăm
- [ ] Hai, kèm đỉnh cha để không đi ngược
- [ ] Ba: chưa thăm, đã thăm, là lá
> Chỉ gặp lại đỉnh **đang xử lý** mới là vòng. Hai trạng thái kèm đỉnh cha là cách cho đồ thị vô hướng.

## Dijkstra có thể sai khi nào?
- [x] Khi có cạnh trọng số âm
- [ ] Khi có cạnh trọng số bằng 0
- [ ] Khi có hai đường cùng độ dài
- [ ] Khi đồ thị có vòng
> Giả định "lấy ra khỏi heap là chốt" chỉ đúng với trọng số không âm. Cạnh bằng 0 và vòng không âm đều không sao.

## Trong Dijkstra dùng PriorityQueue, dòng if (d > dist[u]) continue; để làm gì?
- [x] Bỏ qua bản cũ của đỉnh đã có đường tốt hơn
- [ ] Bỏ qua đỉnh không tới được từ điểm đầu
- [ ] Bỏ qua đỉnh đã được thăm qua ít cạnh hơn
- [ ] Dừng khi khoảng cách bắt đầu tăng trở lại
> `PriorityQueue` không giảm được độ ưu tiên nên trong heap có bản trùng. Đỉnh không tới được thì không bao giờ vào heap.

## Hai tối ưu chuẩn của Union-Find là gì?
- [x] Nén đường và gộp theo kích thước (hoặc hạng)
- [ ] Nén đường và sắp cạnh theo trọng số
- [ ] Gộp theo kích thước và theo hạng cùng lúc
- [ ] Đánh dấu đã thăm và gộp nhỏ vào lớn
> Có cả hai thì mỗi lệnh gần như O(1). Kích thước và hạng là hai cách làm **cùng một** tối ưu.

## Kruskal chọn cạnh thế nào?
- [x] Theo chi phí tăng dần, bỏ cạnh nào tạo vòng
- [ ] Theo chi phí tăng dần, dừng khi mọi đỉnh đã có cạnh
- [ ] Cạnh rẻ nhất nối cây đang có với đỉnh ngoài
- [ ] Cạnh rẻ nhất của từng đỉnh, bỏ cạnh trùng
> Union-Find kiểm tra nhanh cạnh có tạo vòng không. Mỗi đỉnh đều có cạnh thì vẫn có thể thành nhiều mảnh rời; nối từ cây đang có là Prim.

## Lưới ô vuông có cần dựng danh sách kề không?
- [x] Không, hàng xóm tính được tại chỗ
- [ ] Có, để BFS không ra ngoài mép lưới
- [ ] Có, nếu muốn O(R · C)
- [ ] Không, vì chỉ có một thành phần
> Đồ thị ngầm: hàng xóm là bốn ô quanh nó, chỉ cần kiểm tra chỉ số.

## Duyệt mọi đỉnh và cạnh bằng danh sách kề tốn?
- [x] O(V + E)
- [ ] O(V · E)
- [ ] O(V²)
- [ ] O(E)
> Mỗi đỉnh và mỗi cạnh xét hằng số lần. O(V²) là của ma trận kề; chỉ O(E) thì bỏ quên các đỉnh cô lập.

## Đồ thị vô hướng, đếm nhóm bạn bè. Dùng?
- [x] Đếm lần khởi động DFS
- [ ] Đếm đỉnh có bậc bằng 0
- [ ] Lấy số đỉnh trừ số cạnh
- [ ] Đếm số lớp của một BFS
> Mỗi lần khởi động là một nhóm. Số đỉnh trừ số cạnh chỉ đúng khi đồ thị không có vòng.

## Sắp xếp tô pô áp dụng cho đồ thị nào?
- [x] Có hướng, không vòng
- [ ] Vô hướng, không vòng
- [ ] Có hướng, liên thông
- [ ] Có hướng, trọng số dương
> Có vòng thì không ai đứng trước ai. Liên thông hay trọng số không liên quan.

## Dùng `seen` hai trạng thái để tìm vòng trong đồ thị có hướng gây?
- [x] Báo vòng nhầm
- [ ] Bỏ sót vòng có hai đỉnh
- [ ] Thăm một đỉnh nhiều lần
- [ ] Sai khi đồ thị không liên thông
> Hai đường cùng tới một đỉnh đã xong không phải vòng, nhưng `seen` không phân biệt được với đỉnh đang trên đường đi.

## Dijkstra dùng cấu trúc nào để chọn đỉnh kế?
- [x] Hàng đợi ưu tiên
- [ ] Deque
- [ ] Danh sách đã sắp
- [ ] Bảng băm khoảng cách
> Luôn lấy khoảng cách nhỏ nhất. Deque chỉ đủ khi trọng số là 0 hoặc 1.

## Dijkstra với heap tốn cỡ?
- [x] O(E log V)
- [ ] O(V + E)
- [ ] O(V · E)
- [ ] O(E + V²)
> Mỗi cạnh có thể đẩy một mục vào heap. O(V · E) là Bellman-Ford, O(V²) là Dijkstra tìm nhỏ nhất bằng mảng.

## Vòng âm làm đường ngắn nhất thế nào?
- [x] Không xác định, giảm mãi
- [ ] Phải tìm bằng Bellman-Ford
- [ ] Không quá V − 1 cạnh
- [ ] Bằng đường không qua vòng
> Đi thêm một vòng lại rẻ hơn, nên không có giá trị nhỏ nhất. Bellman-Ford chỉ **phát hiện** được vòng âm.

## `Find` nén đường giúp gì?
- [x] Cây thấp đi cho lần sau
- [ ] Gốc được chọn cân bằng hơn
- [ ] Gộp nhóm không cần tìm gốc
- [ ] Mọi nút luôn trỏ thẳng gốc
> Chỉ các nút trên đường vừa đi được trỏ thẳng về gốc, nên lần sau nhanh hơn. Chọn gốc nào là việc của gộp theo kích thước.

## Cây khung của đồ thị liên thông V đỉnh có mấy cạnh?
- [x] V − 1
- [ ] V
- [ ] E − V
- [ ] V / 2
> Thêm nữa sẽ tạo vòng, bớt đi thì mất liên thông.

## Đường dài nhất trên DAG tính thế nào?
- [x] Quy hoạch động theo thứ tự tô pô
- [ ] Dijkstra với heap lấy lớn nhất trước
- [ ] Bellman-Ford dừng sau vòng đầu tiên
- [ ] Kahn rồi đếm số đỉnh đã xử lý
> Theo thứ tự tô pô thì phụ thuộc đã xong trước. Dijkstra lấy lớn nhất trước sẽ chốt sai vì đường sau có thể còn dài hơn.

## Đỉnh trong bài "trạng thái" nên được đánh dấu thăm theo gì?
- [x] Toàn bộ trạng thái
- [ ] Vị trí và số bước
- [ ] Vị trí và hướng đi
- [ ] Vị trí, kèm bước nhỏ nhất
> Thiếu thông tin sẽ cắt nhầm nhánh còn có ích, thừa số bước thì không bao giờ cắt được gì.

## Bài "vùng nước chảy ra hai đại dương". Cách nào tránh DFS từ mỗi ô?
- [x] Loang ngược từ hai bờ biển rồi lấy phần giao
- [ ] Sắp các ô theo độ cao rồi xét từng ô một
- [ ] Chạy Dijkstra từ ô cao nhất tới từng bờ biển
- [ ] Dùng Union-Find gộp các ô có cùng độ cao
> Hai lượt loang O(R·C) thay cho O((R·C)²). Đổi chiều câu hỏi: từ đích đi ngược lên những ô cao hơn hoặc bằng.

## Đồ thị có trọng số, mọi cạnh đều bằng 5. Cách nhanh nhất tìm đường ngắn nhất?
- [x] BFS rồi nhân số cạnh với 5
- [ ] Dijkstra, vì đồ thị có trọng số
- [ ] Bellman-Ford để không phải lo cạnh âm
- [ ] DFS và giữ lại đường ngắn nhất tìm thấy
> Chi phí bằng nhau thì ít cạnh nhất là rẻ nhất. BFS O(V + E), không cần heap.

## Có 2 triệu lượt "hai máy này đã nối" và "hai máy này có thông nhau không" xen kẽ. Vì sao không chạy BFS cho từng câu hỏi?
- [x] Mỗi BFS có thể đi qua cả mạng, tổng quá chậm
- [ ] BFS không trả lời được câu hỏi về liên thông
- [ ] BFS cần đồ thị có hướng mới cho kết quả đúng
- [ ] BFS làm thay đổi đồ thị nên câu sau sẽ sai
> Union-Find trả lời gần như O(1) mỗi câu khi chỉ có thêm cạnh. BFS hợp khi chỉ hỏi vài lần.

## DFS từ đỉnh 0 trong đồ thị có hướng tới được mọi đỉnh. Có kết luận được từ đỉnh 5 cũng về được đỉnh 0 không?
- [x] Không, chiều ngược lại cần kiểm riêng
- [ ] Có, vì đồ thị như vậy là liên thông
- [ ] Có, vì DFS luôn quay lại nơi xuất phát
- [ ] Không, trừ khi đồ thị không có vòng nào
> Quay lui của DFS không phải là một cạnh. Kiểm liên thông mạnh: DFS thêm lần nữa trên đồ thị đảo chiều.

## Dijkstra dùng `int` cho khoảng cách, khởi tạo `int.MaxValue`. Lỗi ẩn khi tính `dist[u] + w`?
- [x] Tràn thành số âm nếu `dist[u]` là vô cực
- [ ] Phép cộng tự dừng ở mức `int.MaxValue`
- [ ] Ném `OverflowException` ở mọi trường hợp
- [ ] Không có, vì vô cực cộng gì vẫn vô cực
> C# mặc định không kiểm tràn. Chỉ nới từ đỉnh đã tới được, hoặc dùng `long`.

## Kiểm tra một đồ thị vô hướng n đỉnh có phải là cây. Hai điều kiện nào đủ?
- [x] Có n − 1 cạnh và liên thông
- [ ] Có n cạnh và không có vòng
- [ ] Mọi đỉnh có ít nhất một cạnh
- [ ] Có n − 1 cạnh và một đỉnh gốc
> n − 1 cạnh mà không liên thông thì có vòng ở đâu đó. Mọi đỉnh có cạnh vẫn có thể là hai mảnh rời.

## Đồ thị tác vụ 1.000 việc, thời gian chạy song song vô hạn là 40 phút, chạy tuần tự 600 phút. Thêm máy tối đa rút còn bao nhiêu?
- [x] 40 phút, bằng độ dài đường găng
- [ ] 0,6 phút, vì chia đều cho 1.000 việc
- [ ] 20 phút, nếu số máy được tăng gấp đôi
- [ ] Không giới hạn, cứ thêm máy là nhanh hơn
> Các việc trên đường găng phải chờ nhau. Muốn nhanh hơn thì rút ngắn hoặc cắt phụ thuộc trên chính đường đó.

## A* dùng ước lượng tới đích **lớn hơn** thực tế. Điều gì có thể xảy ra?
- [x] Tìm được đường nhưng chưa chắc ngắn nhất
- [ ] Thuật toán lặp mãi không tìm được đích
- [ ] Luôn đúng, chỉ thăm nhiều đỉnh hơn mức cần
- [ ] Trở thành BFS thông thường không có trọng số
> Ước lượng quá tay làm nó bỏ qua đường tốt. Ước lượng bằng 0 thì thành Dijkstra: đúng nhưng thăm nhiều.
