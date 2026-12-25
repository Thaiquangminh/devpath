---
title: Test tuần 2: Danh sách liên kết, ngăn xếp, hàng đợi, tìm nhị phân
---

## Khi đảo danh sách liên kết, vì sao phải lưu head.Next trước khi gán lại nó?
- [x] Nếu không sẽ mất đường tới phần còn lại của danh sách
- [ ] Để giảm bộ nhớ
- [ ] Để tránh vòng lặp vô hạn trong Garbage Collector
- [ ] Vì C# không cho gán Next hai lần
> Gán head.Next = previous là cắt liên kết cũ.

## Nút giả (dummy) giúp gì?
- [x] Không phải viết riêng trường hợp chèn hoặc xóa ở đầu danh sách
- [ ] Tăng tốc truy cập theo chỉ số
- [ ] Phát hiện vòng
- [ ] Giảm số nút trong danh sách
> Nút đầu thật cũng có một nút đứng trước, giống mọi nút khác.

## Bài "phần tử lớn hơn kế tiếp" trong O(n) dùng cấu trúc nào?
- [x] Ngăn xếp đơn điệu
- [ ] Hàng đợi ưu tiên
- [ ] Bảng băm
- [ ] Cây nhị phân tìm kiếm
> Stack giữ các phần tử chưa tìm được phần tử lớn hơn.

## Khi tính biểu thức hậu tố với stack, hai lần Pop liên tiếp cho gì?
- [x] Toán hạng phải trước, toán hạng trái sau
- [ ] Toán hạng trái trước, toán hạng phải sau
- [ ] Thứ tự không quan trọng với mọi phép tính
- [ ] Toán tử rồi tới toán hạng
> Toán hạng phải được đẩy vào sau nên nằm trên đỉnh.

## BFS tìm được đường ngắn nhất khi nào?
- [x] Khi mọi bước đi có chi phí bằng nhau
- [ ] Với mọi đồ thị có trọng số
- [ ] Chỉ khi đồ thị là cây
- [ ] Khi dùng ngăn xếp thay hàng đợi
> Trọng số khác nhau thì cần Dijkstra hoặc thuật toán khác.

## Trong BFS nên đánh dấu một ô đã thăm lúc nào?
- [x] Lúc đưa vào hàng đợi
- [ ] Lúc lấy ra khỏi hàng đợi
- [ ] Sau khi BFS kết thúc
- [ ] Không cần đánh dấu
> Đánh dấu muộn làm một ô bị đưa vào nhiều lần.

## Vì sao viết mid = lo + (hi - lo) / 2?
- [x] Tránh tràn số khi lo + hi vượt giới hạn int
- [ ] Nhanh hơn gấp đôi
- [ ] Để mid luôn làm tròn lên
- [ ] Để mảng không cần sắp xếp
> Hai cách bằng nhau về toán, khác nhau khi tổng bị tràn.

## Điều kiện để tìm nhị phân trên không gian đáp án là gì?
- [x] Tính khả thi đơn điệu: đã làm được với v thì làm được với mọi giá trị về một phía của v
- [ ] Mảng đầu vào phải được sắp xếp
- [ ] Đáp án phải là số nguyên tố
- [ ] Dữ liệu phải nằm trong Dictionary
> Cần đúng một ranh giới giữa vùng sai và vùng đúng.
