---
title: Test tuần 5: Quay lui, quy hoạch động và tham lam
---

## Trong quay lui, vì sao phải thêm bản sao của current vào kết quả?
- [x] Vì current còn bị sửa tiếp, thêm thẳng thì mọi kết quả trỏ tới cùng một danh sách
- [ ] Vì `current` được cấp trên ngăn xếp nên mất khi hàm trả về
- [ ] Vì kết quả cần kích thước cố định còn `current` thì đang lớn dần
- [ ] Vì `RemoveAt` làm đổi thứ tự các phần tử trong kết quả đã thêm vào
> `List` là kiểu tham chiếu: thêm thẳng thì mọi kết quả là cùng một danh sách, còn bị sửa tiếp. Danh sách nằm trên heap nên không mất.

## Hai dấu hiệu của bài dùng được quy hoạch động là gì?
- [x] Bài toán con lặp lại và lời giải tối ưu ghép từ lời giải tối ưu của bài con
- [ ] Bài toán chia được thành các phần nhỏ độc lập rồi ghép kết quả lại với nhau
- [ ] Lựa chọn tốt nhất ở từng bước luôn dẫn tới lời giải tốt nhất chung
- [ ] Số trạng thái là hữu hạn và mỗi trạng thái chỉ được xét đúng một lần
> Không lặp lại thì ghi nhớ không có tác dụng: các phần độc lập là chia để trị. Tốt nhất từng bước là tham lam.

## Với đồng xu [1, 3, 4] và số tiền 6, số đồng ít nhất là bao nhiêu?
- [x] 2
- [ ] 3
- [ ] 4
- [ ] 1
> 3 + 3. Tham lam lấy 4 + 1 + 1 cho kết quả 3 đồng, không tối ưu.

## Trong ba lô 0/1 dùng mảng một chiều, vì sao duyệt sức chứa từ lớn xuống nhỏ?
- [x] Để mỗi món chỉ được lấy tối đa một lần
- [ ] Để ô nhỏ được tính trước khi ô lớn cần tới
- [ ] Để lần ngược được các món đã chọn
- [ ] Để dừng sớm khi `w` nhỏ hơn cân nặng
> Duyệt xuôi sẽ dùng lại giá trị đã tính cả món hiện tại. Đi từ lớn xuống thì ô nhỏ vẫn còn là giá trị của các món **trước**.

## Trong LCS, khi hai ký tự cuối giống nhau thì dp[i, j] bằng gì?
- [x] dp[i-1, j-1] + 1
- [ ] `max(dp[i-1, j], dp[i, j-1]) + 1`
- [ ] `dp[i-1, j-1]`
- [ ] `max(dp[i-1, j], dp[i, j-1])`
> Ghép ký tự chung vào LCS của hai phần còn lại. Cộng 1 vào ô bên cạnh thì một ký tự có thể bị dùng hai lần.

## Muốn chọn nhiều cuộc họp nhất không chồng nhau, sắp xếp theo gì?
- [x] Thời điểm kết thúc tăng dần
- [ ] Thời điểm bắt đầu tăng dần
- [ ] Độ dài tăng dần
- [ ] Thời điểm kết thúc giảm dần
> Kết thúc sớm nhất để lại nhiều chỗ trống nhất. Sắp theo bắt đầu là của bài gộp khoảng.

## Khi gộp khoảng đã sắp theo điểm đầu, vì sao lấy Max của hai điểm cuối?
- [x] Khoảng sau có thể nằm lọt trong khoảng trước
- [ ] Khoảng sau có thể bắt đầu cùng lúc khoảng trước
- [ ] Khoảng sau có thể chỉ chạm vào đầu mút
- [ ] Khoảng trước có thể đã gộp từ nhiều khoảng
> Ví dụ (1, 10) và (2, 3): kết quả phải là (1, 10), lấy điểm cuối của khoảng sau thì sai.

## Quay lui sinh mọi hoán vị của n phần tử tốn bao nhiêu?
- [x] O(n · n!)
- [ ] O(n!)
- [ ] O(n · 2^n)
- [ ] O(n^n)
> Có n! hoán vị, chép mỗi hoán vị tốn n. O(n · 2^n) là của sinh tập con.

## Số hoán vị của n phần tử khác nhau cỡ?
- [x] n!
- [ ] 2^n
- [ ] n^n
- [ ] n · (n − 1) / 2
> Vị trí đầu có n lựa chọn, vị trí sau bớt dần một. n^n là khi được lặp lại, 2^n là số tập con.

## Cắt nhánh trong quay lui nên làm khi nào?
- [x] Ngay khi biết hết hy vọng
- [ ] Khi đã đi quá nửa độ sâu
- [ ] Khi quay lui về tầng trên
- [ ] Khi tổng số nhánh quá lớn
> Biết sớm chừng nào thì cắt sớm chừng đó, vì cây con ở gần gốc lớn nhất.

## Được chọn lại một phần tử nhiều lần trong tổ hợp. Gọi đệ quy?
- [x] `Go(i)`
- [ ] `Go(i + 1)`
- [ ] `Go(0)`
- [ ] `Go(start + 1)`
> Giữ nguyên chỉ số hiện tại. `Go(0)` cũng cho chọn lại nhưng sinh trùng tổ hợp theo thứ tự khác.

## Khi nào bài toán hợp quy hoạch động?
- [x] Bài con trùng nhau
- [ ] Bài con độc lập với nhau
- [ ] Mỗi bước có một lựa chọn tốt nhất
- [ ] Bài con giảm một nửa mỗi lần
> Bài con phải được gọi lại nhiều lần thì ghi nhớ mới có ích. Bài con độc lập là chia để trị.

## Ghi nhớ kết quả đưa Fibonacci về chi phí?
- [x] O(n)
- [ ] O(n log n)
- [ ] O(log n)
- [ ] O(n²)
> Mỗi giá trị tính một lần. O(log n) là cách lũy thừa ma trận.

## Đổi tiền không đổi được, ô `dp` nên giữ gì?
- [x] Giá trị vô cực đánh dấu
- [ ] Số 0
- [ ] `int.MaxValue`, rồi cộng 1 như thường
- [ ] −1, rồi lấy min như thường
> Số 0 hay −1 sẽ thắng khi lấy min; `int.MaxValue` cộng 1 thì tràn thành số âm. Dùng `amount + 1` là gọn.

## Bảng DP hai chiều chỉ dùng hàng trước thì nén còn?
- [x] Hai hàng hoặc một hàng
- [ ] Một biến
- [ ] Đường chéo
- [ ] Bảng nửa trên
> Mỗi hàng chỉ cần hàng ngay trước nên giữ hai hàng, hoặc một hàng nếu duyệt đúng chiều. Một biến là khi chỉ phụ thuộc một ô.

## Muốn in ra chuỗi con chung chứ không chỉ độ dài. Cần?
- [x] Giữ bảng rồi lần ngược
- [ ] Lưu ký tự mỗi khi `dp` tăng
- [ ] Giữ hai hàng cuối rồi lần ngược
- [ ] Đánh dấu mọi cặp ký tự giống nhau
> Bảng ghi lại đường đi. Lưu mỗi khi `dp` tăng sẽ lẫn các nhánh không thuộc lời giải cuối.

## Ba lô được chia nhỏ món, cách đúng?
- [x] Tham lam theo giá trên cân
- [ ] Tham lam theo giá trị lớn nhất
- [ ] Tham lam theo cân nhẹ nhất
- [ ] DP như ba lô 0/1
> Chia nhỏ được nên luôn lấp đầy bằng món đáng giá nhất trên mỗi cân, và đổi chỗ chứng minh được. DP không áp dụng thẳng vì lượng lấy là số thực.

## Lập luận "đổi chỗ" dùng để làm gì?
- [x] Chứng minh tham lam đúng
- [ ] Chứng minh hai bài toán tương đương
- [ ] Tìm phản ví dụ cho tham lam
- [ ] Chứng minh DP đủ trạng thái
> Thay từng bước của lời giải tối ưu bằng bước tham lam mà không tệ đi.

## Trạm xăng: hết xăng ở i khi xuất phát từ s thì thử tiếp từ?
- [x] i + 1
- [ ] s + 1
- [ ] i
- [ ] s − 1
> Các trạm ở giữa cũng thất bại, và chính i là chỗ không đi tiếp được. Thử từ s + 1 thì đúng nhưng chậm.

## Khoảng `[1,3]` và `[3,5]` có tính là chồng?
- [x] Tùy đề, phải hỏi rõ
- [ ] Có, vì cùng chứa điểm 3
- [ ] Không, vì độ dài phần chung là 0
- [ ] Có khi gộp, không khi đếm phòng
> Đầu mút chạm là ca biên: khoảng đóng thì có, khoảng nửa mở như lịch họp thì không. Quy ước do đề, không do loại bài.

## Quay lui sinh kết quả đúng nhưng chậm, và cùng một trạng thái `(vị trí, còn lại)` bị gọi nhiều lần. Bước tiếp?
- [x] Ghi nhớ kết quả theo trạng thái đó
- [ ] Đổi sang tham lam để chỉ thử một nhánh
- [ ] Thêm bản sao danh sách ở mỗi lần gọi
- [ ] Chuyển đệ quy thành BFS với hàng đợi
> Trạng thái lặp lại là dấu hiệu DP. Chỉ áp dụng khi cần **số lượng** hay giá trị tốt nhất; cần liệt kê hết thì vẫn phải sinh hết.

## Bài DP có trạng thái `(i, j)` với i ≤ 1.000, j ≤ 1.000, mỗi trạng thái thử 10 lựa chọn. Chi phí?
- [x] Khoảng 10 triệu phép
- [ ] Khoảng 1 triệu phép
- [ ] Khoảng 20 nghìn phép
- [ ] Khoảng 10 tỉ phép
> Số trạng thái nhân công việc mỗi trạng thái: 10⁶ × 10. Nói được phép nhân này là đã phân tích xong độ phức tạp.

## Đồng xu `[5, 10]`, cần 3. `dp` khởi tạo `int.MaxValue`, công thức `Math.Min(dp[x], dp[x-c] + 1)`. Lỗi gì chờ sẵn?
- [x] `int.MaxValue + 1` tràn thành số âm
- [ ] Vòng lặp chạy mãi khi không đổi được
- [ ] `dp[0]` phải khởi tạo bằng 1 thay vì 0
- [ ] Kết quả luôn lớn hơn đáp án đúng một đơn vị
> Số âm sẽ được chọn làm nhỏ nhất, ví dụ với số tiền 8. Dùng `amount + 1` làm vô cực.

## Bậc thang có thể bước 1, 2 hoặc 3 bậc. Số cách lên 4 bậc?
- [x] 7
- [ ] 5
- [ ] 4
- [ ] 8
> f(1)=1, f(2)=2, f(3)=4, f(4)=4+2+1=7. 5 là đáp án khi chỉ bước 1 hoặc 2.

## Chèn khoảng mới vào danh sách khoảng đã sắp, không chồng nhau. Vì sao làm được O(n) mà không sắp lại?
- [x] Chỉ cần gộp các khoảng chồng với khoảng mới
- [ ] Vì khoảng mới luôn được đặt ở cuối danh sách
- [ ] Vì khoảng mới chỉ chồng tối đa với một khoảng
- [ ] Vì danh sách đã sắp nên không khoảng nào chồng
> Ba phần: đứng hẳn trước, chồng (gộp lại), đứng hẳn sau. Khoảng mới có thể nuốt nhiều khoảng.

## Mua bán cổ phiếu, được giao dịch không giới hạn, không phí. Cách tham lam đúng?
- [x] Cộng mọi mức tăng giữa hai ngày liền nhau
- [ ] Mua ở giá thấp nhất và bán ở giá cao nhất
- [ ] Chỉ bán khi giá đã tăng ít nhất ba ngày liền
- [ ] Mua mỗi lần giá giảm, bán hết ở ngày cuối cùng
> Một đợt tăng dài bằng tổng các mức tăng từng ngày. Mua thấp nhất, bán cao nhất là bài chỉ được một giao dịch, và còn phụ thuộc thứ tự ngày.

## Người phỏng vấn hỏi: "Bài này tham lam hay quy hoạch động?". Cách kiểm tra nhanh nhất tại chỗ?
- [x] Thử tìm phản ví dụ nhỏ cho tham lam
- [ ] Chọn quy hoạch động vì nó luôn nhanh hơn
- [ ] Chọn tham lam nếu dữ liệu đã được sắp xếp
- [ ] Đếm số vòng lặp trong lời giải vét cạn
> Một phản ví dụ 3–4 phần tử đủ loại tham lam. Không tìm ra thì thử lập luận đổi chỗ, chưa được thì về DP cho chắc.

## LCS của `"abcde"` và `"ace"`. Và chuỗi con **liên tiếp** chung dài nhất là bao nhiêu?
- [x] 3 và 1
- [ ] 3 và 3
- [ ] 2 và 1
- [ ] 3 và 2
> Dãy con được phép cách quãng (`ace`), còn chuỗi liên tiếp thì chỉ có từng chữ. Khi khác ký tự, bài liên tiếp đặt `dp = 0` thay vì lấy max.
