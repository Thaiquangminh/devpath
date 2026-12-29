---
title: Test tuần 2: CI/CD và phát hành
---

## Test lúc đỏ lúc xanh nên xử lý thế nào?
- [x] Tách khỏi cổng chặn, giao người sửa có hạn
- [ ] Cho tự chạy lại tới khi xanh và giữ làm cổng
- [ ] Xóa test đó khỏi kho mã
- [ ] Tăng timeout của cả pipeline
> Để lâu thì đội mất niềm tin vào CI.

## Vì sao ghim action theo SHA thay vì tag?
- [x] Tag có thể bị trỏ sang code khác
- [ ] SHA giúp tải action nhanh hơn
- [ ] Tag không cập nhật được qua Dependabot
- [ ] SHA cho action quyền ít hơn
> Vụ tj-actions/changed-files năm 2025 xảy ra theo cách đó.

## Tiêu đề PR đưa thẳng vào lệnh run bằng ${{ }} có nguy cơ gì?
- [x] Chèn lệnh vào shell
- [ ] Làm hỏng định dạng YAML
- [ ] Lộ mã nguồn của PR
- [ ] Làm job chạy lặp vô hạn
> Đưa qua biến môi trường để shell coi là dữ liệu.

## OIDC trong CI thay thế cho điều gì?
- [x] Khóa cloud dài hạn lưu trong secrets
- [ ] Phê duyệt tay của người quản lý
- [ ] Token `GITHUB_TOKEN` của kho
- [ ] Chữ ký image
> Mỗi job nhận quyền tạm, hết hạn là vô dụng.

## 'Build một lần' nghĩa là gì?
- [x] Cùng một artifact đi qua mọi môi trường
- [ ] Mỗi môi trường build một lần từ cùng commit
- [ ] Chỉ chạy CI một lần cho mỗi PR
- [ ] Không bao giờ build lại cache
> Thứ đã test chính là thứ lên production.

## Test khói sau triển khai nên kiểm tra cả gì ngoài mã 200?
- [x] Phiên bản đang chạy
- [ ] Mức dùng CPU của máy
- [ ] Dung lượng image đã tải
- [ ] Số test đã chạy trong CI
> Bản cũ vẫn trả 200 khi triển khai hỏng âm thầm.

## Điểm mạnh nhất của xanh/lam là gì?
- [x] Quay lại gần như tức thì
- [ ] Tốn ít máy hơn rolling
- [ ] Chỉ một phần nhỏ người dùng thấy bản mới
- [ ] Không cần schema tương thích
> Bộ cũ vẫn còn đó, chỉ cần chuyển luồng.

## Đổi tên cột an toàn khi hệ thống đang chạy thì làm thế nào?
- [x] Thêm cột mới, ghi cả hai, chuyển đọc, rồi mới xóa cột cũ
- [ ] Chạy `ALTER TABLE RENAME COLUMN` lúc ít khách
- [ ] Thêm cột mới, xóa cột cũ ngay, rồi chép dữ liệu
- [ ] Tạo view cùng tên cột sau khi đã đổi tên
> Bản cũ và mới luôn có lúc chạy cùng nhau.

## ALTER TABLE ở PostgreSQL đang chờ khóa thì các SELECT đến sau ra sao?
- [x] Cũng phải xếp hàng chờ
- [ ] Vẫn chạy vì đọc không cần khóa
- [ ] Đọc được bản cũ nhờ MVCC
- [ ] Bị lỗi ngay lập tức
> Vì vậy cần đặt lock_timeout.

## Canary nên so sánh bản mới với gì?
- [x] Bản cũ chạy cùng lúc
- [ ] Số liệu tuần trước của bản cũ
- [ ] Môi trường staging
- [ ] Ngưỡng cố định đặt từ đầu dự án
> So cùng lúc mới loại được khác biệt theo giờ.

## Tính năng làm mất ba tuần, muốn vẫn gộp vào nhánh chính mỗi ngày. Cách?
- [x] Giấu phần chưa xong sau cờ tính năng
- [ ] Nhánh riêng và gộp khi xong hẳn
- [ ] Gộp mỗi ngày vào một nhánh `develop` riêng
- [ ] Comment phần chưa xong

> Trunk-based đi cùng cờ tính năng.

## Cache thư viện bị hỏng làm build ra kết quả sai. Nguyên tắc nào bị vi phạm?
- [x] Xóa cache thì kết quả vẫn phải như cũ
- [ ] Build một lần dùng cho mọi môi trường
- [ ] Khóa cache phải gắn với tên nhánh
- [ ] Job phải chạy song song

> Cache chỉ để nhanh hơn. Khóa theo mã băm file khóa.

## `pull_request_target` cộng checkout code của fork rồi chạy `npm install`. Hậu quả?
- [x] Code người lạ chạy với bí mật của kho
- [ ] Chỉ PR đó bị đánh dấu lỗi
- [ ] Fork nhận được quyền đọc kho và không gì hơn
- [ ] `npm install` bị GitHub chặn

> Script lúc cài đủ để đọc bí mật.

## Lỗ hổng mới công bố cho thư viện trong image build từ tháng trước. Làm sao biết?
- [x] Quét định kỳ cả image đang chạy
- [ ] Chờ lần build kế tiếp báo
- [ ] Đọc lại log quét lúc build tháng trước
- [ ] Image đã ký thì không cần biết

> Image không đổi nhưng danh sách lỗ hổng thì đổi.

## Cụm muốn từ chối image không do pipeline của mình tạo. Cần gì?
- [x] Ký hoặc chứng thực nguồn gốc và kiểm khi nhận
- [ ] Tag image theo SemVer
- [ ] Kho image riêng tư
- [ ] Quét lỗ hổng mọi image trước khi đẩy lên kho

> Chữ ký chứng minh được, tên thì ai cũng đặt được.

## Muốn biết ngay production đang chạy commit nào. Làm gì?
- [x] Gắn commit vào image và cho ứng dụng trả ra
- [ ] Xem commit mới nhất trên nhánh chính
- [ ] Xem tag `latest` trong kho image
- [ ] Hỏi người triển khai gần nhất

> Phiên bản truy vấn được giúp điều tra và quay lại đúng.

## Bản mới lỗi nhưng đã chạy migration xóa cột. Vì sao khó quay lại?
- [x] Bản cũ cần cột đã bị xóa
- [ ] Pipeline không build lại được bản cũ
- [ ] Image cũ đã bị xóa khỏi kho
- [ ] Migration khóa bảng nên không kết nối được

> Chỉ xóa ở lần phát hành sau, khi không còn ai dùng.

## Chép 50 triệu dòng sang cột mới bằng một câu `UPDATE`. Rủi ro?
- [x] Giao dịch dài, khóa nhiều dòng và phình WAL
- [ ] Câu lệnh không chạy được quá 1 triệu dòng
- [ ] Cột mới bị khóa không đọc được sau đó
- [ ] Chỉ chậm, không ảnh hưởng tới ai

> Chép theo lô vài nghìn dòng, mỗi lô một giao dịch.

## `CREATE INDEX CONCURRENTLY` trong file migration bọc transaction. Kết quả?
- [x] Lỗi, vì lệnh này không chạy trong transaction
- [ ] Index được tạo nhưng khóa ghi cả bảng
- [ ] Tự chuyển thành `CREATE INDEX` thường
- [ ] Chạy được nhưng index bị đánh dấu `INVALID`

> Đặt riêng migration đó ngoài transaction. `INVALID` là khi tạo dở ngoài transaction bị lỗi.

## Đội đặt tiêu chí canary sau khi đã xem số liệu. Vì sao không ổn?
- [x] Dễ tự thuyết phục rằng số đó là ổn
- [ ] Vì số liệu cũ đã bị xóa khỏi hệ thống
- [ ] Vì canary phải kết thúc trong 5 phút
- [ ] Vì tiêu chí chỉ được đặt bởi quản lý

> Định ngưỡng trước khi phát hành.

## Xanh/lam với database chung: điều gì vẫn phải lo?
- [x] Schema phải hợp cả bản cũ lẫn bản mới
- [ ] Chi phí chuyển người dùng quá cao
- [ ] Hai môi trường phải dùng hai image nền khác nhau
- [ ] Không thể quay lại được

> Chuyển lại chỉ tức thì khi bản cũ vẫn đọc được database.

## Test khói chỉ kiểm trang chủ trả 200. Bỏ sót gì quan trọng?
- [x] Đúng phiên bản và đường đi chính có chạy
- [ ] Thời gian trang chủ tải xong lần đầu
- [ ] Chứng chỉ TLS của máy
- [ ] Số bản sao đang chạy

> Trang chủ có thể 200 khi database hay đăng nhập đã hỏng.

## PR sửa workflow để in một secret ra log. GitHub che được khi nào?
- [x] Khi in ra đúng y chuỗi đã lưu
- [ ] Luôn luôn, kể cả khi đã mã hóa base64
- [ ] Chỉ khi kho được đặt ở chế độ riêng tư
- [ ] Chỉ khi secret được khai ở mức tổ chức
> Việc che dựa trên so khớp chuỗi. In dạng base64 hay tách từng ký tự là lọt, nên che log không phải lớp bảo vệ thật.

## CI đỏ trên `main` từ sáng, mọi người vẫn tiếp tục gộp PR. Vì sao tệ?
- [x] Lỗi mới bị che khuất dưới lỗi đang có sẵn
- [ ] GitHub sẽ khóa kho sau một số lần CI đỏ liên tiếp
- [ ] Các PR gộp sau sẽ tự động bị gỡ khi CI xanh lại
- [ ] Cache của CI bị xóa nên những lần chạy sau chậm hơn
> Không còn phân biệt được "đỏ vì chuyện cũ" và "đỏ vì tôi". Quy tắc: đỏ thì sửa hoặc gỡ thay đổi gây đỏ trước, rồi mới gộp tiếp.

## Dịch vụ thử nghiệm PostgreSQL khởi động kèm job, nhưng bước test chạy trước khi database sẵn sàng. Cách sửa chắc nhất?
- [x] Khai báo healthcheck cho dịch vụ đó
- [ ] Thêm `sleep 30` vào ngay trước bước chạy test
- [ ] Đặt bước test ở một job khác chạy song song
- [ ] Tự chạy lại test ba lần cho tới khi nó xanh
> Có healthcheck thì runner đợi dịch vụ khỏe rồi mới chạy các bước. `sleep` lúc thừa lúc thiếu, và là nguồn test chập chờn.

## Phát hành đẩy image, triển khai rồi mới chạy migration thêm cột mà code mới cần. Lỗi gì?
- [x] Code mới nhận khách trước khi có cột mà nó cần
- [ ] Migration bị từ chối vì đang có khách
- [ ] Image phải build lại sau khi đổi schema
- [ ] Bản cũ sẽ hỏng vì gặp phải cột lạ
> Thêm cột tương thích ngược thì chạy trước khi triển khai. Bản cũ gặp cột lạ thường vẫn chạy bình thường nếu không dùng `SELECT *` theo thứ tự cột.

## Đổi bí mật bị lộ trên GitHub xong, có cần xóa nó khỏi lịch sử git không?
- [x] Nên, nhưng đó là việc phụ sau khi đã đổi
- [ ] Bắt buộc làm trước, nếu không thì đổi vô ích
- [ ] Không được, vì xóa lịch sử làm hỏng mọi nhánh
- [ ] Không cần đổi nếu xóa lịch sử đủ nhanh trong giờ đầu
> Giá trị cũ đã vô hiệu thì lịch sử không còn gì nguy hiểm. Ngược lại, xóa lịch sử không thu hồi được bản người khác hoặc bot đã sao.

## Xanh/lam: vừa chuyển luồng sang "lam" thì tắt "xanh" ngay. Mất điều gì?
- [x] Khả năng quay lại bản cũ gần như tức thì
- [ ] Khả năng chạy migration tương thích ngược
- [ ] Dữ liệu mà bản xanh đã ghi vào database chung
- [ ] Các phiên đăng nhập đang lưu ở kho Redis chung
> Lợi thế chính của cách này là bộ cũ vẫn nóng. Nên giữ tới khi qua khoảng theo dõi, và để request dở ở bản cũ kết thúc.

## Thêm `CHECK (gia > 0) NOT VALID` cho bảng lớn. Ngay sau lệnh này, điều gì đúng?
- [x] Dòng ghi mới bị kiểm, dòng cũ thì chưa
- [ ] Chưa dòng nào bị kiểm cho tới khi `VALIDATE`
- [ ] Dòng cũ vi phạm bị xóa, dòng mới được kiểm
- [ ] Mọi dòng đã được kiểm nhưng lỗi chỉ ghi vào log
> `NOT VALID` bỏ qua việc quét dữ liệu có sẵn nên khóa rất ngắn, nhưng ràng buộc có hiệu lực ngay với ghi mới. `VALIDATE` quét sau với khóa nhẹ hơn.

## Thời gian phát hành là 12 phút, trong đó 9 phút chờ người bấm duyệt. Lần nào cũng duyệt. Nên xem lại gì?
- [x] Cổng duyệt đó có từng chặn được lỗi nào không
- [ ] Thời gian build vì đó là phần máy thực hiện
- [ ] Thêm hai người duyệt để nhanh hơn
- [ ] Cách đặt phiên bản cho dễ nhận ra
> Cổng luôn cho qua thì không lọc được gì, chỉ thêm chờ. Thay bằng tiêu chí tự động; giữ người duyệt cho thay đổi không đảo ngược được.
