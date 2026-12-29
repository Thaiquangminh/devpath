---
title: Test tuần 6: Sắp xếp, chuỗi, thiết kế cấu trúc và phỏng vấn
---

## List<T>.Sort trong .NET có tính chất nào?
- [x] Không ổn định, xấu nhất O(n log n)
- [ ] Ổn định, xấu nhất O(n log n)
- [ ] Không ổn định, xấu nhất O(n²)
- [ ] Ổn định khi dưới 16 phần tử, theo tài liệu
> Introsort chuyển sang heapsort khi đệ quy quá sâu nên không rơi vào O(n²). `OrderBy` thì ổn định. Mảng ngắn giữ thứ tự chỉ là chi tiết cài đặt.

## Vì sao không nên viết comparer bằng a - b?
- [x] Phép trừ có thể tràn số và cho dấu sai
- [ ] Phép trừ không trả về 0 khi hai số bằng nhau
- [ ] Comparer chỉ được phép trả về -1, 0 hoặc 1
- [ ] Phép trừ không hoạt động khi cả hai số đều âm
> Ví dụ `int.MinValue - 1` ra số dương nên dấu sai. Comparer trả về số nào cũng được, chỉ xét dấu.

## Quickselect tìm phần tử thứ k với chi phí trung bình bao nhiêu?
- [x] O(n)
- [ ] O(n log k)
- [ ] O(n log n)
- [ ] O(k log n)
> Mỗi bước chỉ đi vào một phần: n + n/2 + n/4 + … O(n log k) là của heap cỡ k.

## Trong Trie, cờ IsWord để làm gì?
- [x] Phân biệt một từ đã thêm với phần đầu của từ khác
- [ ] Đánh dấu nút không còn nút con nào ở phía dưới
- [ ] Đánh dấu tiền tố được nhiều từ dùng chung
- [ ] Cho biết nút nào có thể gỡ khi xóa một từ
> "ca" là tiền tố của "cat" nhưng chưa chắc là một từ đã thêm. Nút là một từ vẫn có thể còn nút con.

## LRU cache O(1) thường ghép những cấu trúc nào?
- [x] Bảng băm và danh sách liên kết đôi
- [ ] Bảng băm và danh sách liên kết đơn
- [ ] Bảng băm và min-heap
- [ ] Bảng băm và mảng vòng
> Bảng băm trỏ thẳng tới nút, nên gỡ và đưa lên đầu là O(1). Danh sách đơn không biết nút đứng trước, heap tốn O(log n).

## Vì sao nút trong danh sách của LRU phải chứa cả khóa?
- [x] Khi bỏ mục cuối, cần khóa để xóa khỏi bảng băm
- [ ] Khi đọc một mục, cần khóa để kiểm tra lại giá trị
- [ ] Khi thêm mục trùng, cần khóa để tìm nút cũ
- [ ] Khi đưa nút lên đầu, cần khóa để trỏ lại bảng băm
> Từ nút cuối phải lần ngược được về khóa trong `Dictionary`. Các thao tác khác đều bắt đầu từ khóa nên đã biết nó.

## Muốn xóa phần tử bất kỳ khỏi mảng trong O(1) khi không cần giữ thứ tự thì làm gì?
- [x] Chép phần tử cuối vào chỗ cần xóa rồi bỏ phần tử cuối
- [ ] Đánh dấu ô đó là trống rồi dùng lại cho lần thêm kế tiếp
- [ ] Dồn các phần tử phía sau lên bằng `Array.Copy`
- [ ] Đổi chỗ với phần tử đầu rồi tăng chỉ số bắt đầu
> Kỹ thuật này dùng trong `RandomizedSet`. `Array.Copy` nhanh nhưng vẫn O(n); để ô trống thì mảng có lỗ, không chọn ngẫu nhiên được.

## Trong phỏng vấn, nên làm gì ngay sau khi nghe đề?
- [x] Hỏi làm rõ giới hạn, ca biên và nêu ví dụ
- [ ] Nêu ngay cách vét cạn để có điểm khởi đầu
- [ ] Viết chữ ký hàm và các ca kiểm thử
- [ ] Xin vài phút yên lặng để nghĩ trước
> Hiểu sai đề là lỗi tốn thời gian nhất. Vét cạn là bước tiếp theo, sau khi đã chắc đề.

## `OrderBy(a).ThenBy(b)` giữ tính chất gì với phần tử bằng cả hai khóa?
- [x] Giữ thứ tự ban đầu
- [ ] Xếp theo khóa `a` lần nữa
- [ ] Không bảo đảm thứ tự
- [ ] Xếp theo mã băm
> LINQ sắp xếp ổn định nên giữ thứ tự ban đầu. Không bảo đảm là chuyện của `Array.Sort`.

## `Array.Sort` dùng thuật toán gì?
- [x] Introsort
- [ ] Timsort
- [ ] Merge sort
- [ ] Quicksort thuần
> Quicksort chuyển sang heapsort khi sâu quá. Timsort là của Python và Java (với đối tượng).

## So khóa kỹ thuật như mã đơn nên dùng so sánh nào?
- [x] `Ordinal`
- [ ] `InvariantCulture`
- [ ] `CurrentCulture`
- [ ] `InvariantCultureIgnoreCase`
> `Ordinal` so từng mã ký tự, không phụ thuộc ngôn ngữ. `InvariantCulture` vẫn áp dụng quy tắc ngôn ngữ, chỉ là cố định một bộ.

## Tìm từ độ dài L trong Trie tốn?
- [x] O(L)
- [ ] O(log số từ)
- [ ] O(L · số từ)
- [ ] O(26^L)
> Mỗi ký tự một bước, không phụ thuộc có bao nhiêu từ. O(L · log số từ) là tìm nhị phân trên mảng đã sắp.

## KMP đạt O(n + m) nhờ đâu?
- [x] Không lùi con trỏ trên văn bản
- [ ] So mẫu từ phải sang trái
- [ ] Băm trượt các đoạn dài m
- [ ] Bỏ qua m ký tự khi lệch
> Bảng tiền tố của mẫu cho biết đã khớp sẵn bao nhiêu nên không phải đọc lại văn bản. Bỏ qua m ký tự thì có thể sót chỗ khớp.

## Đếm đúng "trong 60 giây gần nhất" lưu từng mốc thì nhược điểm?
- [x] Bộ nhớ tăng theo lượt gọi
- [ ] Đếm lệch ở biên giữa hai phút
- [ ] Mỗi lần hỏi phải duyệt lại hết
- [ ] Không biết mốc nào đã hết hạn
> Mỗi lượt giữ một mốc nên bộ nhớ theo số lượt. Đếm lệch ở biên là nhược điểm của cửa sổ cố định, vốn tiết kiệm hơn.

## LFU khác LRU ở tiêu chí bỏ nào?
- [x] Ít được dùng nhất
- [ ] Lâu chưa dùng nhất
- [ ] Được thêm sớm nhất
- [ ] Sắp hết hạn nhất
> LFU đếm **số lần** dùng, LRU nhìn **lần gần nhất** dùng. Thêm sớm nhất là FIFO.

## Thiết kế cấu trúc dữ liệu theo đề, bắt đầu từ đâu?
- [x] Liệt kê thao tác và độ phức tạp
- [ ] Chọn cấu trúc quen rồi chỉnh dần
- [ ] Vẽ các lớp và quan hệ
- [ ] Viết ca kiểm thử cho từng hàm
> Mỗi yêu cầu độ phức tạp gợi một cấu trúc, ghép lại là ra thiết kế. Chọn trước rồi chỉnh thì dễ kẹt ở thao tác khó nhất.

## Lấy phần tử ngẫu nhiên, thêm, xóa đều O(1). Ghép gì?
- [x] Mảng và bảng băm vị trí
- [ ] `HashSet` và `ElementAt`
- [ ] Danh sách liên kết và bảng băm
- [ ] `SortedSet` và chỉ số
> Chọn ngẫu nhiên cần truy cập theo chỉ số O(1), chỉ mảng có. Xóa bằng cách đổi chỗ với cuối; `ElementAt` trên `HashSet` là O(n).

## Người phỏng vấn coding chấm chủ yếu điều gì?
- [x] Cách nghĩ và trao đổi
- [ ] Ra được lời giải tối ưu
- [ ] Mã chạy đúng ngay lần đầu
- [ ] Biết nhiều thuật toán
> Không chỉ đáp án: họ xem bạn làm rõ đề, lập luận và sửa lỗi thế nào.

## Một bài luyện nên giới hạn bao lâu rồi đọc lời giải?
- [x] 30 đến 40 phút
- [ ] 10 đến 15 phút
- [ ] 2 đến 3 giờ
- [ ] Tới khi tự giải được
> Đủ lâu để thật sự nghĩ, không quá lâu để nản. Sau đó tự viết lại.

## Ôn lại bài cũ theo nhịp nào được gợi ý?
- [x] Sau 1, 3, 7 ngày
- [ ] Mỗi ngày, trong 7 ngày
- [ ] Sau 7, 14, 30 ngày
- [ ] Khi gặp lại dạng đó
> Lặp lại ngắt quãng, giãn dần. Đợi tận 7 ngày mới ôn lần đầu thì đã quên gần hết.

## Cần 100 từ xuất hiện nhiều nhất trong 1 tỉ dòng log, số từ khác nhau khoảng 1 triệu. Cách hợp lý?
- [x] Đếm bằng bảng băm rồi giữ min-heap cỡ 100
- [ ] Sắp xếp cả 1 tỉ dòng rồi đếm các từ liền nhau
- [ ] Dựng Trie chứa toàn bộ dòng log rồi duyệt lại
- [ ] Giữ max-heap chứa mọi dòng log theo số lần gặp
> Bộ nhớ theo số từ **khác nhau**, không theo số dòng. Heap nhỏ tránh phải sắp cả triệu từ.

## `list.Sort((a, b) => a.Score.CompareTo(b.Score))` rồi hiện bảng xếp hạng, người bằng điểm đổi chỗ sau mỗi lần tải. Sửa?
- [x] Thêm khóa phụ duy nhất, như mã người dùng
- [ ] Sắp hai lần liên tiếp để thứ tự ổn định lại
- [ ] Đổi `CompareTo` thành phép trừ hai điểm số
- [ ] Đảo ngược danh sách trước khi gọi hàm sắp xếp
> `List.Sort` không ổn định và đầu vào có thể đến theo thứ tự khác nhau. Có khóa phụ thì kết quả chỉ còn một khả năng.

## Bộ nhớ đệm có mục hết hạn sau 5 phút **và** giới hạn số mục. Một mục hết hạn nhưng chưa bị loại. `Get` nên làm gì?
- [x] Kiểm hạn khi đọc, hết hạn thì gỡ và báo không có
- [ ] Trả giá trị cũ vì mục vẫn còn nằm trong bộ nhớ đệm
- [ ] Gia hạn thêm 5 phút vì mục này vừa được dùng tới
- [ ] Đợi việc dọn dẹp nền chạy xong rồi mới trả kết quả
> Dọn nền chỉ để thu bộ nhớ, tính đúng phải bảo đảm ngay lúc đọc.

## Gộp hàng triệu số điện thoại có cùng độ dài 10 chữ số để sắp xếp. Radix sort hợp vì sao?
- [x] Số chữ số cố định và nhỏ nên tốn khoảng 10 lượt O(n)
- [ ] Radix sort không cần thêm bộ nhớ so với quicksort
- [ ] Radix sort so sánh ít hơn mọi thuật toán so sánh khác
- [ ] Số điện thoại gần như đã sắp sẵn nên chỉ cần một lượt
> Nó không so sánh mà rải theo từng chữ số, mỗi lượt phải ổn định. Đổi lại cần mảng phụ O(n).

## Hai chuỗi là hoán vị của nhau, có thể chứa tiếng Việt và emoji. Mảng `int[26]` hỏng ở đâu?
- [x] Ký tự ngoài a–z cho chỉ số vượt mảng
- [ ] Mảng 26 ô không đếm được quá 26 lần
- [ ] Mảng không phân biệt được hai chuỗi dài bằng nhau
- [ ] Không hỏng, chỉ chậm hơn so với `Dictionary`
> `'ế' - 'a'` lớn hơn 25 rất nhiều. Dùng `Dictionary`, chuẩn hóa Unicode trước, và nói rõ đang đếm theo đơn vị nào.

## Quickselect tìm trung vị, người phỏng vấn hỏi trường hợp xấu nhất. Trả lời đầy đủ?
- [x] O(n²), chọn mốc ngẫu nhiên thì rất khó xảy ra
- [ ] O(n), vì mỗi lần luôn bỏ được đúng một nửa mảng
- [ ] O(n log n), vì giống với quicksort trung bình
- [ ] O(n²), và không có cách nào giảm được rủi ro này
> Trung vị của trung vị còn cho O(n) xấu nhất, nhưng hằng số lớn nên ít dùng thực tế.

## Thiết kế "gõ tới đâu gợi ý 3 sản phẩm bán chạy tới đó". Để trả lời nhanh, mỗi nút Trie nên lưu thêm gì?
- [x] Sẵn 3 sản phẩm tốt nhất của nhánh đó
- [ ] Tổng số sản phẩm nằm trong nhánh đó
- [ ] Toàn bộ danh sách sản phẩm của nhánh đó
- [ ] Thời điểm cuối cùng nhánh đó được tra
> Tra chỉ còn tốn theo độ dài tiền tố. Đổi lại, khi số bán thay đổi phải cập nhật dọc đường từ từ đó lên gốc.

## Bạn giải xong bài trung bình trong 12 phút, còn nhiều thời gian. Điều gì nên chủ động nêu?
- [x] Độ phức tạp, ca biên đã thử và giới hạn của lời giải
- [ ] Những bài khó khác mà bạn đã từng giải được trước đây
- [ ] Yêu cầu được sang câu tiếp theo ngay để tiết kiệm giờ
- [ ] Cách viết lại lời giải ngắn nhất có thể trên một dòng
> Người chấm cần bằng chứng về cách nghĩ. Viết ngắn một dòng thường làm mã khó đọc hơn.
