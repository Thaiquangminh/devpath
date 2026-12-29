---
title: Test tuần 1: Độ phức tạp, mảng và bảng băm
---

## Một vòng lặp n lần, bên trong có vòng for (j = 1; j < n; j *= 2). Độ phức tạp là gì?
- [x] O(n log n)
- [ ] O(n²)
- [ ] O(n)
- [ ] O(log² n)
> j nhân đôi mỗi lần nên vòng trong chạy khoảng log n bước, và ở đây lần nào cũng chạy tới n.

## Vì sao List<T>.Add được xem là O(1) amortized?
- [x] Thỉnh thoảng phải chép sang mảng gấp đôi, nhưng chia đều cho mọi lần Add thì mỗi lần vẫn là hằng số
- [ ] Mỗi lần đầy chỉ cấp thêm một khối nhớ rồi nối vào, không phải chép các phần tử cũ sang
- [ ] Sức chứa được ước lượng trước nên trong thực tế gần như không có lần nào phải cấp lại
- [ ] Trường hợp xấu nhất của mỗi lần `Add` vẫn là hằng số, vì chép mảng là thao tác của phần cứng
> Tổng chi phí chép cho n lần `Add` là O(n). Riêng lần phải nới thì vẫn tốn O(n); "amortized" nghĩa là chia đều.

## Với quy ước p[0] = 0 và p[i] là tổng i phần tử đầu, tổng đoạn từ l đến r (tính cả hai đầu) là gì?
- [x] p[r + 1] - p[l]
- [ ] `p[r] - p[l]`
- [ ] `p[r] - p[l - 1]`
- [ ] `p[r + 1] - p[l + 1]`
> `p[r + 1]` gồm các phần tử 0..r, trừ đi các phần tử 0..l-1. `p[r] - p[l - 1]` đúng với quy ước khác, khi `p[i]` tính cả phần tử i.

## Đề cho n ≤ 200.000. Mức nào là mục tiêu hợp lý?
- [x] O(n log n)
- [ ] O(n²)
- [ ] O(n√n · log n)
- [ ] O(log n)
> n² là 4·10^10 phép tính, quá chậm; n log n chỉ khoảng 3,5 triệu. O(log n) thì chưa kịp đọc hết đầu vào.

## Điều gì bắt buộc với hai khóa bằng nhau theo Equals trong Dictionary?
- [x] Phải có cùng GetHashCode
- [ ] Phải là cùng một tham chiếu
- [ ] Phải cài `IComparable`
- [ ] Phải là kiểu bất biến
> Khác hash code thì bảng tìm ở ngăn khác và không thấy khóa. Bất biến là điều nên có, không phải bắt buộc; `IComparable` là của bảng sắp xếp.

## Khi đếm đoạn con có tổng k bằng prefix sum và Dictionary, vì sao phải khởi tạo số lần xuất hiện của prefix 0 là 1?
- [x] Để đếm được các đoạn bắt đầu từ đầu mảng
- [ ] Để không đếm nhầm đoạn rỗng khi k = 0
- [ ] Để tra được prefix đầu tiên mà không báo thiếu khóa
- [ ] Để đếm được các đoạn kết thúc ở cuối mảng
> Đoạn từ đầu mảng có tổng k cần một prefix rỗng bằng 0. Đoạn kết thúc ở cuối thì không cần gì đặc biệt.

## Vì sao cửa sổ trượt tìm đoạn có tổng ≥ target bị sai khi mảng có số âm?
- [x] Giãn cửa sổ chưa chắc làm tổng tăng nên quy tắc co, giãn không còn đúng
- [ ] Tổng có thể bằng target ở nhiều chỗ nên không biết chọn đoạn nào
- [ ] Tổng có thể âm nên phép so sánh với target không còn ý nghĩa
- [ ] Con trỏ trái có thể vượt qua con trỏ phải khi phải co nhiều lần
> Kỹ thuật này cần tính đơn điệu: giãn thì tổng tăng, co thì tổng giảm. So sánh với số âm vẫn hoàn toàn bình thường.

## Cửa sổ trượt có vòng while bên trong vòng for. Vì sao vẫn là O(n)?
- [x] Con trỏ trái chỉ tiến, tổng số bước tối đa là n
- [ ] Vòng `while` chạy tối đa log n bước mỗi lần
- [ ] Vòng `while` dừng ngay khi cửa sổ hợp lệ
- [ ] Con trỏ trái quay về đầu rất ít lần
> Mỗi phần tử vào cửa sổ một lần và ra tối đa một lần. Con trỏ trái không bao giờ quay lại.

## Hai vòng lồng: ngoài chạy n lần, trong chạy `j` nhân đôi từ 1 tới n. Chi phí?
- [x] O(n log n)
- [ ] O(n²)
- [ ] O(n)
- [ ] O(n + log n)
> Vòng trong chạy log n lần, lồng nhau thì nhân. Cộng chỉ đúng khi hai vòng đứng nối tiếp.

## Nối 50.000 ký tự bằng `s += c` chậm vì sao?
- [x] Mỗi lần chép lại cả chuỗi
- [ ] Mỗi lần phải kiểm tra bảng chuỗi intern
- [ ] Mỗi lần dịch các ký tự cũ sang phải
- [ ] Bộ đệm nới rộng quá ít mỗi lần
> `string` bất biến nên không có bộ đệm để nới: lần nào cũng cấp chuỗi mới và chép lại, tổng thành O(n²). Dùng `StringBuilder`.

## Duyệt ma trận n×m một lần thì độ phức tạp?
- [x] O(n · m)
- [ ] O(n + m)
- [ ] O(n²)
- [ ] O(max(n, m))
> Mỗi ô một lần, có n · m ô. Hai đầu vào thì giữ hai biến; O(n²) chỉ đúng khi ma trận vuông.

## Tổng đoạn `[l, r]` từ tiền tố `p` với `p[0] = 0`?
- [x] `p[r+1] - p[l]`
- [ ] `p[r] - p[l]`
- [ ] `p[r] - p[l-1]`
- [ ] `p[r+1] - p[l+1]`
> Lệch một ô là lỗi hay gặp. Thử với đoạn một phần tử `[0, 0]`: phải ra `p[1] - p[0]`.

## Mảng thay đổi liên tục giữa các câu hỏi tổng đoạn thì tiền tố thế nào?
- [x] Phải dựng lại, không còn lợi
- [ ] Chỉ cần sửa một ô tiền tố
- [ ] Vẫn O(1) nếu dùng `long`
- [ ] Đổi sang mảng hiệu là đủ
> Sửa một ô làm đổi mọi tiền tố phía sau. Mảng hiệu sửa nhanh nhưng hỏi tổng lại chậm; cần Fenwick tree.

## Chèn phần tử vào đầu mảng dài n tốn?
- [x] O(n)
- [ ] O(1)
- [ ] O(1) amortized
- [ ] O(log n)
> Phải dịch mọi phần tử. O(1) amortized là chèn vào **cuối** `List`.

## Tra cứu trong `Dictionary` trung bình và xấu nhất?
- [x] O(1) và O(n)
- [ ] O(1) và O(log n)
- [ ] O(log n) và O(n)
- [ ] O(1) và O(1)
> Xấu nhất khi mọi khóa chung ngăn. O(log n) xấu nhất là của cây cân bằng như `SortedDictionary`.

## Sửa trường dùng tính hash của khóa đang nằm trong `HashSet` gây?
- [x] Không tìm lại được khóa đó
- [ ] Bảng tính lại hash ở lần tra sau
- [ ] Vẫn tìm thấy nhờ so tham chiếu
- [ ] Hai khóa bị gộp thành một
> Ngăn cũ không còn khớp hash mới. Chưa tới bước so sánh thì đã tìm nhầm ngăn.

## Tìm đoạn dài nhất có tổng k bằng prefix và bảng băm, lưu gì?
- [x] Vị trí đầu tiên của mỗi tổng
- [ ] Vị trí gần nhất của mỗi tổng
- [ ] Số lần gặp của mỗi tổng
- [ ] Độ dài đoạn ứng với mỗi tổng
> Đầu càng sớm đoạn càng dài, nên gặp lại tổng cũ thì không ghi đè.

## Đoạn dài nhất không lặp ký tự dùng kỹ thuật gì?
- [x] Cửa sổ trượt
- [ ] Tổng tiền tố
- [ ] Quy hoạch động hai chiều
- [ ] Stack đơn điệu
> Giãn phải, co trái khi gặp ký tự lặp. Mỗi ký tự vào và ra cửa sổ tối đa một lần.

## Ba số tổng 0: chi phí của cách sắp xếp và hai con trỏ?
- [x] O(n²)
- [ ] O(n log n)
- [ ] O(n² log n)
- [ ] O(n³)
> n lần, mỗi lần quét O(n). O(n log n) chỉ là phần sắp xếp; O(n² log n) là khi tìm nhị phân số thứ ba.

## Cửa sổ trượt theo tổng hỏng khi mảng có gì?
- [x] Số âm
- [ ] Số trùng nhau
- [ ] Số 0
- [ ] Số lẻ xen số chẵn
> Có số âm thì giãn cửa sổ chưa chắc làm tổng tăng. Số 0 hay số trùng vẫn giữ được tính không giảm.

## Đề cho n ≤ 20. Độ phức tạp nào vẫn chạy tốt trong một giây?
- [x] O(2ⁿ · n)
- [ ] O(n!)
- [ ] O(nⁿ)
- [ ] O(n! · n)
> 2²⁰ · 20 ≈ 21 triệu phép. 20! ≈ 2,4 · 10¹⁸ thì không máy nào chạy nổi. Giới hạn nhỏ thường gợi ý duyệt tập con.

## Chuỗi 1 triệu ký tự, cần kiểm tra đối xứng. Cách nào O(n) thời gian và O(1) bộ nhớ thêm?
- [x] Hai con trỏ từ hai đầu đi vào giữa
- [ ] Đảo chuỗi thành chuỗi mới rồi so sánh
- [ ] Đếm số lần xuất hiện của từng ký tự
- [ ] Đẩy cả chuỗi vào ngăn xếp rồi lấy ra
> Đảo chuỗi và ngăn xếp đúng nhưng tốn O(n) bộ nhớ. Đếm ký tự chỉ cho biết có thể xếp lại thành đối xứng hay không.

## Đếm đoạn con có tổng **chia hết** cho k bằng tiền tố. Bảng đếm nên lưu gì?
- [x] Số lần gặp của mỗi phần dư
- [ ] Số lần gặp của mỗi tổng tiền tố
- [ ] Vị trí đầu tiên của mỗi tổng tiền tố
- [ ] Số lần gặp của mỗi phần tử trong mảng
> Hai tiền tố cùng dư khi chia k thì đoạn ở giữa chia hết cho k. Trong C# nhớ đưa phần dư âm về dương.

## Gộp hai mảng đã sắp vào mảng đầu (có chỗ trống ở cuối), O(1) bộ nhớ. Nên điền từ đâu?
- [x] Từ cuối, lấy số lớn hơn mỗi lần
- [ ] Từ đầu, lấy số nhỏ hơn mỗi lần
- [ ] Từ giữa ra hai phía cho cân bằng
- [ ] Chép nối vào cuối, không cần sắp lại
> Điền từ cuối thì chỗ ghi luôn đã trống hoặc đã đọc xong. Điền từ đầu sẽ ghi đè lên số chưa đọc.

## Tìm số thiếu trong dãy 0..n (n số khác nhau), O(1) bộ nhớ và không lo tràn số. Cách nào?
- [x] XOR mọi chỉ số với mọi phần tử
- [ ] Tính tổng bằng `int` rồi trừ đi tổng mảng
- [ ] Đưa hết vào `HashSet` rồi dò từng số một
- [ ] Sắp xếp mảng rồi tìm chỗ bị nhảy số đầu tiên
> Số có mặt ở cả hai bên triệt tiêu nhau. Cách cộng cũng đúng nếu dùng `long`; `HashSet` tốn O(n) bộ nhớ.

## Phỏng vấn viên hỏi "tối ưu bộ nhớ hơn được không?" với lời giải dùng `HashSet` để tìm số trùng. Đánh đổi hợp lý để nêu?
- [x] Sắp tại chỗ: O(1) bộ nhớ thêm nhưng chậm thành O(n log n)
- [ ] Dùng `Dictionary`: ít bộ nhớ hơn vì chỉ lưu khóa một lần
- [ ] Dùng hai vòng lặp: bộ nhớ O(1) và thời gian vẫn giữ O(n)
- [ ] Không có, vì O(n) thời gian thì luôn phải kèm O(n) bộ nhớ
> Nói được cả cái được lẫn cái mất, kèm việc mảng gốc bị đổi thứ tự. Hai vòng lặp là O(n²).

## Cửa sổ trượt cần biết "đã đủ mọi ký tự của `t` chưa" trong O(1) mỗi bước. Giữ thêm biến gì?
- [x] Số loại ký tự đã đạt đủ số lượng cần
- [ ] Tổng độ dài của cửa sổ đang xét hiện tại
- [ ] Bản sao đã sắp xếp của cửa sổ hiện tại
- [ ] Vị trí xuất hiện cuối của từng ký tự trong `t`
> Chỉ đổi biến này khi số đếm của một ký tự vừa chạm hoặc vừa tụt khỏi mức cần. So cả bảng đếm mỗi bước thì tốn thêm theo cỡ bảng chữ.

## Hàm chạy O(n) nhưng gọi `s.Substring(i, k)` trong vòng lặp. Thực ra chi phí là?
- [x] O(n · k), vì mỗi lần cắt chép k ký tự
- [ ] O(n), vì `Substring` chỉ trỏ vào chuỗi gốc
- [ ] O(n²), vì mỗi lần cắt phải chép cả chuỗi
- [ ] O(n log k), vì chuỗi được chia đôi khi cắt
> Chuỗi .NET là bất biến và `Substring` tạo bản sao. Dùng `AsSpan(i, k)` thì không chép.
