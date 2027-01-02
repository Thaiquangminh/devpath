---
title: Bài test cuối khóa: Kiểm thử phần mềm cho .NET
---

<!-- exercise -->
Trả lời trong 75 phút, không mở tài liệu. Mỗi câu 5 đến 10 dòng, nêu lý do và đánh đổi.

1. Bạn nhận một dịch vụ đặt phòng chưa có test. Liệt kê bốn rủi ro lớn nhất và mức test rẻ nhất phát hiện được từng rủi ro.
2. Một đội dùng mock cho mọi phụ thuộc, refactor nào cũng làm đỏ hàng chục test. Chẩn đoán và đề xuất cách sửa.
3. Mã đọc `DateTime.UtcNow` và `Random.Shared` giữa luật nghiệp vụ. Bạn thay đổi thiết kế thế nào để test được, và không đổi hành vi bằng cách nào?
4. Đề bài: phí = 0 khi đơn từ 500.000, ngược lại 30.000; hạng Gold luôn miễn phí. Chọn bộ ca test và giải thích kỹ thuật đã dùng.
5. Nêu hai property hợp lệ và một property nghe hợp lý nhưng sai cho phép chia một số tiền thành N phần.
6. Độ phủ 90% nhưng mutation score 40%. Điều gì đang xảy ra, và bạn làm gì trong một tuần?
7. Khi nào snapshot test có ích, khi nào gây hại? Cho một ví dụ mỗi loại.
8. Vì sao EF InMemory hoặc SQLite không thay được PostgreSQL trong integration test? Nêu ba khác biệt có thể lọt lỗi.
9. Người dùng bấm đúp và bị trừ tiền hai lần. Viết kế hoạch: test tái hiện, cách sửa, và phần mà cách sửa chưa che.
10. Đối tác thanh toán trả lời chậm. Mô tả các ca test cho timeout và thử lại, gồm điều phải khẳng định ở mỗi ca.
11. Đội Payment muốn đổi tên trường `amount`. Quy trình nào để không làm vỡ Shop, và contract test nằm ở đâu?
12. Bài load test 50 người dùng ảo cho p95 150 ms, production sập ở 100 yêu cầu mỗi giây. Giải thích và thiết kế lại bài đo.
13. Endpoint p95 1,5 giây, CPU 10%. Trình bày thứ tự điều tra và công cụ ở mỗi bước.
14. Pipeline mất 40 phút và đỏ giả một phần ba số lần. Kế hoạch hai tuần của bạn là gì, đo thành công bằng số nào?

<!-- answer -->
Tự chấm 14 câu, mỗi câu 2 điểm, tổng 28, đạt từ 20. Được 2 điểm khi nêu đủ ý chính và lý do; 1 điểm khi đúng hướng nhưng thiếu lý do hoặc đánh đổi.

1. Ví dụ: đặt trùng phòng (integration đồng thời trên database thật); tính giá sai (unit, property); đổi hợp đồng làm vỡ app (contract); nâng cấp lược đồ hỏng (test nâng cấp trên dữ liệu mẫu). Cần gắn rủi ro với mức thiệt hại.
2. Test khẳng định cách gọi thay vì kết quả. Dùng fake cho phụ thuộc do mình sở hữu, chỉ khẳng định tương tác khi tương tác chính là kết quả, kiểm fake bằng contract test chung.
3. Đưa thời gian và ngẫu nhiên thành đầu vào (`TimeProvider`, tham số hoặc interface), tách lõi thuần. Giữ hành vi bằng characterization test trước, thay đổi từng bước nhỏ.
4. Biên 499.999 / 500.000 / 500.001; lớp tương đương theo hạng; bảng quyết định cho Gold dưới và trên ngưỡng; giá trị không hợp lệ (âm, 0) phải có quy định.
5. Đúng: tổng các phần bằng số ban đầu; chênh giữa phần lớn nhất và nhỏ nhất không quá 1. Sai: mọi phần đều bằng nhau (không đúng khi không chia hết).
6. Mã được chạy nhưng khẳng định yếu. Đọc mutant sống theo rủi ro, thêm khẳng định và ca biên, loại mutant tương đương, không đặt mục tiêu 100%.
7. Có ích: theo dõi thay đổi hợp đồng công khai hoặc nội dung email. Hại: đầu ra lớn chứa giá trị hay đổi, người ta chấp nhận mà không đọc.
8. Khác ràng buộc và unique, khác kiểu dữ liệu và độ chính xác thời gian, khác khóa và mức cô lập, khác SQL riêng của PostgreSQL.
9. Test năm request song song với cổng giả trả chậm, thấy đỏ; giành quyền xử lý bằng `UPDATE` có điều kiện, nhả trong `finally`, có hạn; khóa idempotency. Còn lại: cổng đã thu nhưng ta chưa lưu, cần đối soát.
10. Chậm quá timeout: trả lỗi đúng hạn, đơn chưa trả, thử lại được. 503 rồi 201: hai lần gọi cùng khóa. 402: không thử lại. 500: không coi là bị từ chối. Tổng thời gian không vượt hạn của client.
11. Thêm trường mới song song, cổng chấp nhận cả hai, Shop chuyển, xác nhận không còn ai dùng rồi xóa. Provider xác minh hợp đồng của phiên bản Shop đang chạy trong pipeline của Payment.
12. Mô hình closed che hàng đợi (coordinated omission). Dùng tốc độ đến, đặt ngưỡng p95 và lỗi, dữ liệu cỡ thật, theo dõi phía server, kiểm `dropped_iterations`.
13. Định lượng, trace chia thời gian, database (`EXPLAIN (ANALYZE, BUFFERS)`, đếm truy vấn), pool kết nối và thread pool (`dotnet-counters`), dịch vụ ngoài; sửa một thứ rồi đo lại.
14. Đo thời gian và tỉ lệ đỏ giả theo test; cách ly có chủ và hạn; sửa nhóm nguyên nhân lớn nhất; chuyển ca xuống mức thấp; song song hóa. Đo bằng thời gian trung vị tới kết quả và tỉ lệ đỏ rồi xanh trên cùng commit.
