---
title: Test tuần 4: Hạ tầng bằng mã
---

## Trong terraform plan, ký hiệu -/+ nghĩa là gì?
- [x] Xóa rồi tạo lại
- [ ] Sửa tại chỗ không xóa
- [ ] Thêm mới rồi giữ cái cũ
- [ ] Chỉ đọc lại từ cloud
> Trên database thì có thể mất dữ liệu.

## State của Terraform dùng để làm gì?
- [x] Nối resource trong code với vật thật
- [ ] Lưu mã nguồn Terraform đã apply
- [ ] Làm bản sao lưu dữ liệu của tài nguyên
- [ ] Ghi quyền của người chạy lệnh
> Mất state thì Terraform tưởng chưa có gì.

## Vì sao không để state trong git?
- [x] Chứa bí mật dạng chữ thường và không có khóa
- [ ] File nhị phân nên git không diff được
- [ ] Quá lớn so với giới hạn của git
- [ ] Git làm hỏng JSON khi gộp nhánh và không có gì khác
> Dùng backend từ xa có mã hóa và khóa.

## Chuyển resource vào module mà không tạo lại thì dùng gì?
- [x] Khối moved
- [ ] Khối import
- [ ] Khối removed
- [ ] `ignore_changes`
> Khối này nằm trong code nên được review.

## Có người sửa tay hạ tầng trên console. Terraform phát hiện khi nào?
- [x] Ở lần plan tiếp theo
- [ ] Ngay lập tức nhờ webhook của cloud
- [ ] Khi có người chạy `terraform fmt`
- [ ] Không bao giờ, vì state giữ giá trị cũ
> Vì vậy nên chạy plan định kỳ.

## Đánh dấu sensitive = true thì giá trị trong state ra sao?
- [x] Vẫn là chữ thường
- [ ] Được mã hóa bằng khóa của provider
- [ ] Bị thay bằng dấu sao
- [ ] Không được lưu vào state
> Nó chỉ ẩn giá trị trên màn hình.

## configMapGenerator của Kustomize gắn mã băm vào tên để làm gì?
- [x] Đổi cấu hình thì Pod tự được cập nhật
- [ ] Tránh trùng tên giữa các namespace
- [ ] Để Helm biết phiên bản cần quay lại
- [ ] Nén nội dung ConfigMap cho gọn
> Tên đổi làm Deployment đổi theo.

## Cài một phần mềm có sẵn như Prometheus vào cụm thì thường dùng gì?
- [x] Helm chart
- [ ] Tự viết manifest từ đầu
- [ ] Kustomize base tự viết
- [ ] Terraform `data`
> Helm sinh ra để đóng gói và phân phối.

## Lợi ích bảo mật chính của GitOps kiểu kéo?
- [x] CI không cần quyền vào cụm
- [ ] Cụm không cần quyền đọc kho git
- [ ] Image được quét trước khi chạy
- [ ] Không cần Secret trong cụm
> Cụm tự kéo cấu hình về.

## Bật selfHeal thì thay đổi tay trên cụm sẽ thế nào?
- [x] Bị đưa về đúng như trong git
- [ ] Được tự commit ngược vào git
- [ ] Được giữ nguyên và báo lệch
- [ ] Bị chặn ngay từ API server
> Git là nguồn sự thật duy nhất.

## Muốn biết sớm có người sửa tay hạ tầng. Cách tự động?
- [x] Chạy `plan -detailed-exitcode` mỗi đêm
- [ ] Chạy `terraform fmt -check` mỗi đêm
- [ ] Chạy `apply -auto-approve` mỗi đêm
- [ ] Bật khóa state liên tục

> Mã thoát 2 là có lệch.

## File state bị mất, hạ tầng vẫn đang chạy. Chạy `apply` sẽ ra sao?
- [x] Terraform định tạo mới tất cả
- [ ] Terraform đọc cloud và nhận lại tất cả
- [ ] Không làm gì vì hạ tầng đã đúng
- [ ] Terraform xóa hạ tầng cũ trước

> Có phiên bản hóa bucket để lấy lại; hoặc `import`.

## Database đã tạo tay từ trước, muốn đưa vào code mà không tạo lại?
- [x] Khối `import` rồi xem plan
- [ ] Viết `resource` rồi `apply` luôn
- [ ] Khối `data` cho database đó
- [ ] Khối `moved` trỏ vào database

> `data` chỉ đọc, không quản.

## Kho cấu hình chung với kho ứng dụng, CI ghi tag image vào đó. Vấn đề dễ gặp?
- [x] Commit của CI lại kích hoạt CI
- [ ] Kho phình to vì lưu image
- [ ] Argo CD không đọc được kho đó
- [ ] Hai nhóm không thể cùng review

> Tách hai kho để khỏi vòng lặp và tách quyền.

## Cần lưu mật khẩu trong git theo GitOps. Cách nào chấp nhận được?
- [x] Mã hóa bằng SOPS rồi mới commit
- [ ] Đổi sang base64 rồi commit
- [ ] Để trong kho riêng tư là đủ
- [ ] Đặt trong file `.tfvars` đã commit

> Hoặc chỉ commit tham chiếu tới kho bí mật.

## Xóa nhầm thư mục manifest khi Argo CD bật `prune`. Hậu quả và phòng ngừa?
- [x] Tài nguyên bị xóa; bảo vệ bằng `Prune=false`
- [ ] Không sao vì Argo CD giữ bản cũ
- [ ] Chỉ Pod bị khởi động lại; thêm readiness
- [ ] Ứng dụng báo lệch; bật `selfHeal`

> Bật `prune` sau khi quen và đánh dấu tài nguyên quan trọng.

## Sửa gấp bằng cách tạm tắt đồng bộ rồi quên bật lại. Hậu quả?
- [x] Cụm lệch git mà không ai biết
- [ ] Argo CD tự bật lại sau một giờ
- [ ] Lần sửa gấp biến mất ngay
- [ ] Kho git tự cập nhật theo cụm

> Cần cảnh báo ứng dụng bị tắt đồng bộ quá lâu.

## Người duyệt chỉ đọc code Terraform, không xem plan. Dễ lọt gì?
- [x] Thay đổi nhỏ khiến tài nguyên bị tạo lại
- [ ] Lỗi cú pháp trong file `.tf`
- [ ] Tên biến đặt không đúng quy ước
- [ ] Phiên bản provider quá cũ

> Chỉ plan cho thấy `-/+`.

## Đội muốn một lệnh xem overlay production sẽ đổi gì so với cụm đang chạy. Dùng gì?
- [x] `kubectl diff -k`
- [ ] `kubectl get -k`
- [ ] `kustomize build`
- [ ] `kubectl apply -k --force`

> `diff` so manifest sẽ áp dụng với trạng thái trên cụm.

## Module tự viết chỉ bọc một bucket nhưng có 40 biến. Nhận xét?
- [x] Thừa lớp bọc, dùng thẳng resource còn rõ hơn
- [ ] Tốt, vì linh hoạt cho mọi trường hợp
- [ ] Nên thêm biến cho đủ mọi thuộc tính
- [ ] Ổn, miễn là module có số phiên bản

> Module tốt có ít biến và mặc định an toàn.

## Kẻ xấu chiếm được CI trong mô hình GitOps kiểu kéo nhưng CI không có quyền vào cụm. Còn đường nào?
- [x] Đẩy image độc và sửa tag trong kho cấu hình
- [ ] Gọi thẳng API server bằng token của CI
- [ ] Sửa state của Terraform trong kho ứng dụng
- [ ] Không còn đường nào ảnh hưởng tới production

> GitOps giảm quyền của CI nhưng quyền ghi vào kho cấu hình và registry vẫn là quyền triển khai.

## Chạy `apply` từ laptop của một người lên production. Vấn đề chính?
- [x] Không qua review và dùng quyền dài hạn trên máy
- [ ] Laptop chạy Terraform chậm hơn CI
- [ ] Phiên bản trên laptop chắc chắn bị cũ
- [ ] State bị chép về máy và không còn khóa

> Để pipeline apply sau khi merge, bằng quyền tạm.

## Đổi mô tả của security group trên AWS mà plan báo `forces replacement`. Vì sao đổi chữ lại phải tạo lại?
- [x] API nhà cung cấp không cho sửa trường đó tại chỗ
- [ ] Terraform luôn tạo lại khi có trường dạng chữ thay đổi
- [ ] State đã hỏng nên Terraform không nhận ra resource cũ
- [ ] Code đổi tên resource nên bị hiểu thành vật khác hẳn
> Provider đánh dấu trường nào chỉ đặt được lúc tạo. Đây là lý do phải đọc plan chứ không đoán theo mức "to nhỏ" của thay đổi trong code.

## Có `prevent_destroy = true` trên database, rồi ai đó xóa cả khối resource khỏi code. Còn được bảo vệ không?
- [x] Không, vì dòng bảo vệ bị xóa cùng với khối
- [ ] Có, vì Terraform nhớ thiết lập này trong state
- [ ] Có, vì nhà cung cấp cũng đọc được thiết lập này
- [ ] Không, vì `prevent_destroy` chỉ chặn việc sửa đổi
> Thiết lập nằm trong code nên biến mất theo code. Cần thêm cờ chống xóa của chính nhà cung cấp và người đọc plan.

## Provider được nâng phiên bản lớn trên máy một người, CI bắt đầu ra plan lạ. File nào giữ mọi người dùng cùng bản?
- [x] `.terraform.lock.hcl`, đưa vào git
- [ ] `terraform.tfstate`, lưu trên máy từng người
- [ ] `terraform.tfvars`, mỗi môi trường một file riêng
- [ ] Thư mục `.terraform`, commit cùng với mã nguồn
> File khóa ghi đúng phiên bản và mã băm provider. Thư mục `.terraform` chứa bản tải về, nặng và theo từng hệ điều hành nên không commit.

## Overlay production quên khai `resources` về base, chỉ có patch. `kubectl kustomize` sẽ thế nào?
- [x] Báo lỗi vì patch không tìm thấy đối tượng để vá
- [ ] Tự tìm thư mục `base` nằm cạnh để ghép vào
- [ ] Tạo ra một Deployment chỉ gồm phần patch
- [ ] Chạy bình thường nhưng bỏ qua phần patch thừa
> Patch chỉ sửa thứ đã được nạp. Kustomize không tự đoán quan hệ giữa các thư mục, mọi thứ phải được khai rõ.

## Đội dùng Helm chart của Prometheus và cần thêm một nhãn mà chart không cho cấu hình. Cách ít nợ nhất?
- [x] Render chart rồi vá thêm bằng Kustomize
- [ ] Sao chép cả chart về kho của mình rồi sửa trực tiếp
- [ ] Sửa bằng `kubectl edit` sau mỗi lần nâng cấp chart
- [ ] Bỏ Helm và viết lại toàn bộ manifest từ con số không
> Vá lên kết quả giữ được đường nâng cấp. Sao chép chart thì phải tự gộp mọi bản mới; sửa tay thì mất ở lần `helm upgrade` kế tiếp.

## Sealed Secrets đã mã hóa bí mật và commit vào git. Mất cụm và không sao lưu khóa giải mã. Hậu quả?
- [x] Không giải mã được, phải tạo lại các bí mật
- [ ] Vẫn giải mã được bằng khóa công khai trong git
- [ ] Cụm mới tự sinh đúng khóa cũ từ nội dung mã hóa
- [ ] Bí mật tự hết hiệu lực nên các dịch vụ đổi khóa mới
> Khóa riêng nằm trong cụm. Khóa công khai chỉ để mã hóa. Phải sao lưu khóa riêng ở nơi khác và thử khôi phục.

## Hai mươi dịch vụ giống nhau, mỗi dịch vụ một bản YAML chép tay. Dấu hiệu nào cho thấy nên gom về một chart dùng chung?
- [x] Sửa một quy định chung phải mở hai mươi PR
- [ ] Mỗi dịch vụ có tên và image khác với dịch vụ khác
- [ ] Tổng số dòng YAML nhiều hơn số dòng code ứng dụng
- [ ] Có một dịch vụ cần cấu hình khác hẳn các dịch vụ còn lại
> Gom khi thay đổi thật sự lặp lại ở mọi nơi. Khác tên và image là khác biệt bình thường, còn dịch vụ quá khác thì nên để riêng.

## `selfHeal` bật, giữa sự cố bạn `kubectl scale` lên 10 Pod nhưng vài giây sau lại về 3. Làm gì cho đúng?
- [x] Sửa số bản sao trong git hoặc tạm dừng đồng bộ
- [ ] Chạy lại lệnh `scale` liên tục cho tới khi hết sự cố
- [ ] Xóa Argo CD khỏi cụm để thay đổi tay được giữ lại
- [ ] Tạo thêm một Deployment khác trùng tên ở namespace đó
> Vòng lặp sửa theo git nên thay đổi tay luôn thua. Tạm dừng thì phải nhớ đưa vào git và bật lại sau sự cố.
