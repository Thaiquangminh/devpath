---
title: Test tuần 4: Đồ thị
---

## Đồ thị thưa với hàng triệu đỉnh nên biểu diễn bằng gì?
- [x] Danh sách kề
- [ ] Ma trận kề
- [ ] Mảng hai chiều kiểu string
- [ ] Một heap
> Danh sách kề tốn O(V + E), ma trận tốn O(V²).

## Vì sao khi đếm thành phần liên thông phải lặp qua mọi đỉnh làm điểm bắt đầu?
- [x] Đồ thị có thể không liên thông nên một lần duyệt chưa chắc tới hết
- [ ] Để sắp xếp đỉnh
- [ ] Vì DFS chỉ thăm được một đỉnh
- [ ] Để tránh dùng mảng seen
> Mỗi lần bắt đầu từ đỉnh chưa thăm là thêm một thành phần.

## Trong thuật toán Kahn, dấu hiệu nào cho biết đồ thị có vòng?
- [x] Kết quả có ít đỉnh hơn tổng số đỉnh
- [ ] Hàng đợi rỗng ngay sau khi xong
- [ ] Có đỉnh không có cạnh nào
- [ ] Có hai đỉnh cùng bậc vào 0
> Các đỉnh trong vòng không bao giờ có bậc vào bằng 0.

## Phát hiện vòng trong đồ thị có hướng bằng DFS cần mấy trạng thái cho mỗi đỉnh?
- [x] Ba: chưa thăm, đang xử lý, đã xong
- [ ] Một
- [ ] Hai: đã thăm, chưa thăm
- [ ] Không cần
> Chỉ gặp lại đỉnh đang xử lý mới là vòng.

## Dijkstra có thể sai khi nào?
- [x] Khi có cạnh trọng số âm
- [ ] Khi đồ thị có vòng
- [ ] Khi đồ thị có hướng
- [ ] Khi có nhiều hơn 1000 đỉnh
> Giả định "lấy ra khỏi heap là chốt" chỉ đúng với trọng số không âm.

## Trong Dijkstra dùng PriorityQueue, dòng if (d > dist[u]) continue; để làm gì?
- [x] Bỏ qua bản cũ của đỉnh đã có đường tốt hơn
- [ ] Tránh trọng số âm
- [ ] Dừng khi tới đích
- [ ] Phát hiện vòng
> PriorityQueue không giảm được độ ưu tiên nên trong heap có bản trùng.

## Hai tối ưu chuẩn của Union-Find là gì?
- [x] Nén đường và gộp theo kích thước (hoặc hạng)
- [ ] Sắp xếp và tìm nhị phân
- [ ] Dùng heap và bảng băm
- [ ] Đệ quy và quay lui
> Có cả hai thì mỗi lệnh gần như O(1).

## Kruskal chọn cạnh thế nào?
- [x] Theo chi phí tăng dần, bỏ cạnh nào tạo vòng
- [ ] Theo chi phí giảm dần, bỏ cạnh nào tạo vòng
- [ ] Chọn mọi cạnh của đỉnh đầu tiên
- [ ] Chọn ngẫu nhiên n cạnh
> Union-Find kiểm tra nhanh cạnh có tạo vòng không.
