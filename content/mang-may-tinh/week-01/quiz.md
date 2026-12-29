---
title: Test tuần 1: Nền tảng: từ khung Ethernet tới gói IP
---

## Gói tin đi qua một router thông thường, không NAT. Trường nào thay đổi?
- [x] MAC nguồn, MAC đích và TTL
- [ ] IP nguồn, IP đích và TTL
- [ ] Chỉ TTL, còn MAC và IP giữ nguyên
- [ ] Cổng nguồn, cổng đích và MAC
> MAC chỉ có ý nghĩa trong một chặng, TTL giảm 1 ở mỗi router.

## Máy muốn gửi tới một IP khác mạng thì ARP hỏi MAC của ai?
- [x] Gateway
- [ ] Máy đích
- [ ] DNS resolver
- [ ] Switch
> Khung chỉ cần tới được thiết bị kế tiếp là router.

## Subnet /26 có bao nhiêu địa chỉ?
- [x] 64
- [ ] 62
- [ ] 32
- [ ] 128
> 2^(32 − 26) = 64.

## Địa chỉ mạng của 10.20.77.130/20 là gì?
- [x] 10.20.64.0
- [ ] 10.20.77.0
- [ ] 10.20.0.0
- [ ] 10.20.76.0
> Bước nhảy của byte thứ ba là 16, 77 nằm giữa mốc 64 và 80.

## Ứng dụng trong container nghe ở 127.0.0.1 thì điều gì xảy ra?
- [x] Bên ngoài container không gọi vào được dù đã mở cổng
- [ ] Docker tự chuyển lưu lượng ngoài vào loopback
- [ ] Chỉ máy chủ gọi được qua cổng đã mở
- [ ] Ứng dụng không khởi động được vì thiếu IP
> Loopback của container là riêng của nó, cần nghe 0.0.0.0.

## Bảng định tuyến có /0, /16 và /24 cùng khớp với đích. Chọn dòng nào?
- [x] /24
- [ ] /16
- [ ] /0
- [ ] Dòng được thêm vào bảng trước
> Luôn chọn tiền tố dài nhất, tức cụ thể nhất.

## Bắt tay và request nhỏ thì được, dữ liệu lớn thì treo. Nghi ngờ gì đầu tiên?
- [x] Lỗi MTU và ICMP báo quá cỡ bị chặn
- [ ] Lỗi DNS phân giải chậm
- [ ] Tường lửa chặn cổng đích
- [ ] Bảng ARP sai MAC của gateway
> Gói lớn bị vứt mà phía gửi không được báo.

## Vì sao kết nối im lặng lâu qua NAT hay bị đứt ngầm?
- [x] Mục trong bảng NAT hết hạn và bị xóa
- [ ] NAT đổi IP công khai sau mỗi phút
- [ ] TTL của gói giảm về 0 khi im lặng
- [ ] DNS hết hạn làm mất kết nối
> Dùng keepalive ngắn hơn thời hạn của NAT.

## Máy hỏi DNS xong, IP đích khác mạng. Bước tiếp theo?
- [x] ARP tìm MAC của gateway
- [ ] Gửi khung thẳng tới MAC của đích
- [ ] Bắt tay TCP trước khi cần MAC nào
- [ ] Hỏi DHCP đường đi tới đích

> Khung chỉ đi tới thiết bị kế bên.

## Tầng nào trả lời "chương trình nào trong máy nhận dữ liệu"?
- [x] Giao vận
- [ ] Mạng
- [ ] Liên kết
- [ ] Phiên

> Bằng số cổng.

## Kẻ xấu cùng Wi-Fi trả lời ARP "gateway là tôi". Lớp nào vẫn bảo vệ nội dung?
- [x] TLS
- [ ] NAT
- [ ] VLAN
- [ ] STP

> Kẻ đứng giữa chuyển được gói nhưng không đọc được. Lưu lượng đã bị dẫn qua kẻ xấu, chỉ mã hóa đầu cuối giữ được nội dung.

## Trên AWS, subnet /28 còn dùng được bao nhiêu địa chỉ?
- [x] 11
- [ ] 14
- [ ] 16
- [ ] 13

> AWS giữ 5 địa chỉ mỗi subnet.

## Máy không nhận được cấu hình từ DHCP thường có địa chỉ nào?
- [x] Dải `169.254.0.0/16`
- [ ] Dải `192.168.1.0/24`
- [ ] Địa chỉ `0.0.0.0/32` cố định
- [ ] Dải `127.0.0.0/8`

> Link-local tự gán.

## Vì sao `10.1.0.0/16` và `10.1.5.0/24` không nên cấp cho hai mạng cần nối nhau?
- [x] Dải sau nằm trọn trong dải trước
- [ ] Hai dải khác độ dài tiền tố nên router từ chối
- [ ] Dải trước không phải địa chỉ riêng
- [ ] `/24` quá nhỏ để quảng bá giữa hai mạng

> Trùng dải thì định tuyến không phân biệt được.

## Thêm route từ A sang B rồi mà vẫn không nhận được phản hồi. Kiểm?
- [x] B có đường về mạng của A không
- [ ] A đã mở cổng chiều ra cho giao thức đó chưa
- [ ] A có bản ghi DNS của B chưa
- [ ] B có cùng mặt nạ mạng với A không

> Đường về quan trọng như đường đi.

## Bảng có `default`, `10.0.0.0/8 via R1`, `10.2.0.0/16 via R2`. Gói tới `10.2.9.9` đi đâu?
- [x] R2
- [ ] R1
- [ ] `default`
- [ ] Chia đều qua R1 và R2

> Khớp dài nhất.

## TTL dùng để làm gì?
- [x] Để gói đi lạc không chạy mãi
- [ ] Để giới hạn thời gian giữ kết nối TCP
- [ ] Để đo độ trễ tới đích
- [ ] Để đặt thời hạn cache DNS

> Mỗi router trừ 1, về 0 thì vứt.

## Server ở nhà sau router muốn người ngoài gọi vào được. Cần?
- [x] Mở cổng (DNAT) trên router
- [ ] Luật SNAT cho chiều ra
- [ ] Địa chỉ MAC cố định cho server
- [ ] DHCP cấp dải khác cho server

> Sau NAT, bên ngoài không tự gọi vào được.

## Một máy chỉ cấu hình tường lửa cho IPv4. Lỗ hổng dễ quên?
- [x] Dịch vụ vẫn hở qua IPv6
- [ ] Tường lửa IPv4 chặn nhầm gói IPv6
- [ ] Máy không lấy được địa chỉ IPv4
- [ ] Bảng ARP bị đầu độc qua IPv6

> Phải có luật cho cả hai.

## Nối hai switch bằng hai dây khi không có STP gây ra gì?
- [x] Broadcast nhân lên làm tê liệt mạng
- [ ] Băng thông giữa hai switch tăng gấp đôi
- [ ] Một dây được tự động giữ làm dự phòng
- [ ] Bảng MAC đầy rồi ngừng chuyển khung

> Broadcast storm.

## Đổi Wi-Fi sang cáp mạng, ứng dụng web không cần sửa gì. Nguyên tắc nào cho phép?
- [x] Mỗi tầng chỉ dựa vào giao diện của tầng kề nó
- [ ] Ứng dụng tự phát hiện loại card và đổi giao thức
- [ ] Hai loại mạng dùng chung một định dạng địa chỉ IP
- [ ] Trình duyệt lưu lại cấu hình của từng loại mạng
> Phân tầng cho phép thay tầng liên kết. Ứng dụng không hề biết loại card đang dùng.

## Máy A gửi cho máy B ở mạng khác. Trong khung rời A, IP đích và MAC đích thuộc về ai?
- [x] IP của B, MAC của gateway
- [ ] IP của gateway, MAC của B
- [ ] IP và MAC đều của máy B
- [ ] IP và MAC đều của gateway
> IP giữ địa chỉ cuối, MAC chỉ chỉ chặng kế. A không thể biết MAC của máy ở mạng khác.

## Sau khi thêm máy mới, một máy cũ lúc vào được lúc không theo từng phút. Kiểm gì?
- [x] Hai máy trùng IP làm bảng ARP nhảy qua lại
- [ ] Máy mới đã chiếm hết cổng trống của switch
- [ ] TTL của gói tin giảm dần theo số máy trong mạng
- [ ] Máy chủ DNS đổi bản ghi theo từng phút một
> Trùng IP khiến MAC ghi trong bảng đổi theo ai trả lời sau cùng. TTL chỉ giảm qua router.

## `10.0.3.200/22` và `10.0.1.20/22` có cùng mạng không?
- [x] Có, cả hai nằm trong dải 10.0.0.0 tới 10.0.3.255
- [ ] Không, vì số thứ ba là 3 và 1 nên khác mạng
- [ ] Không, vì mặt nạ /22 chỉ chứa được tối đa 254 máy mỗi dải
- [ ] Có, vì mọi địa chỉ 10.x.x.x đều chung một mạng
> /22 gom 4 giá trị của byte thứ ba và chứa 1.024 địa chỉ. Dải 10/8 là dải riêng chứ không phải một mạng.

## Ứng dụng trong container gọi `http://localhost:5432` để tới database trên máy chủ. Vì sao hỏng?
- [x] localhost là chính container đó, không phải máy chủ
- [ ] Container không được phép dùng cổng lớn hơn 1024
- [ ] Máy chủ chặn mọi gói đến từ các dải địa chỉ riêng của container
- [ ] Database chỉ nhận kết nối đi qua giao thức UDP
> Mỗi container có loopback riêng. Muốn tới máy chủ phải dùng địa chỉ hoặc tên máy chủ thật.

## Gỡ đường `default` trên một máy. Điều gì vẫn hoạt động?
- [x] Gọi tới các máy trong cùng mạng nối trực tiếp
- [ ] Gọi mọi địa chỉ đã từng truy cập trước đó
- [ ] Truy cập Internet bình thường nếu dùng tên miền thay cho IP
- [ ] Không gì cả, vì card mạng bị tắt theo đường
> Dòng nối trực tiếp vẫn còn trong bảng. Tên miền cũng phải đổi ra IP rồi mới tra bảng.

## Lỗi `Connection refused` và `Connection timed out` khác nhau ở điểm nào về đường đi?
- [x] Refused nghĩa là có trả lời, timeout là im lặng
- [ ] Refused do DNS, còn timeout do card mạng hỏng
- [ ] Refused xảy ra ở UDP, timeout xảy ra ở TCP
- [ ] Cả hai đều do tường lửa, chỉ khác thời gian chờ
> RST quay về chứng tỏ đường đi thông. Im lặng gợi ý bị vứt gói, sai IP hoặc thiếu đường về.

## NAT đổi địa chỉ nguồn. Server phía sau nhìn thấy gì khi muốn chặn một người phá?
- [x] IP công khai dùng chung của cả nhóm người
- [ ] IP riêng của đúng máy người đang gửi request
- [ ] Địa chỉ MAC của máy người gửi request đó
- [ ] Không thấy địa chỉ nguồn nào trong gói nhận
> Chặn theo IP có thể chặn cả văn phòng. IP riêng và MAC đã bị mất trên đường đi.

## `ping` IP được, `ping` tên báo không phân giải được. Tầng hỏng?
- [x] Phân giải tên
- [ ] Định tuyến IP
- [ ] Liên kết dữ liệu
- [ ] Giao vận TCP
> IP đi được nên đường mạng ổn.

## Máy có IP `10.0.0.5/24`, gateway đặt `10.0.1.1`. Hậu quả?
- [x] Không tới được gateway nên không ra ngoài
- [ ] Mọi gói trong mạng nội bộ cũng bị chặn
- [ ] Gateway tự đổi về đúng dải
- [ ] DNS ngừng phân giải tên trong mạng
> Gateway phải nằm cùng mạng với máy.

## Gói rời mạng nhà qua NAT, địa chỉ nào bị viết lại?
- [x] IP và cổng nguồn
- [ ] MAC đích của máy chủ
- [ ] IP đích của máy chủ
- [ ] Nội dung request
> NAT nhớ ánh xạ để trả về đúng máy.

## Switch và router quyết định chuyển tiếp dựa vào gì?
- [x] MAC đích và IP đích
- [ ] IP đích và cổng đích
- [ ] Cổng đích và MAC đích
- [ ] Tên miền và MAC
> Switch ở tầng 2, router ở tầng 3.

## Vì sao phản hồi đi được cần route ở cả hai phía?
- [x] Mỗi chiều được định tuyến độc lập
- [ ] TCP gửi phản hồi qua đường broadcast
- [ ] Router không nhớ địa chỉ của chính nó
- [ ] ARP chỉ hoạt động theo một chiều
> Có đường đi không bảo đảm có đường về.

## Container trong mạng bridge ra Internet bằng địa chỉ nào?
- [x] Địa chỉ của máy chủ sau NAT
- [ ] Địa chỉ riêng của container
- [ ] Địa chỉ của DNS resolver
- [ ] Địa chỉ broadcast của bridge
> Docker đặt luật masquerade cho dải bridge.

## `df` cờ DF đặt và gói lớn hơn MTU ở chặng giữa. Router làm gì?
- [x] Bỏ gói và báo ICMP
- [ ] Chia nhỏ rồi gửi tiếp
- [ ] Giữ gói chờ MTU tăng
- [ ] Cắt bớt phần thừa của gói
> Cờ cấm chia mảnh nên chỉ có thể báo lại cho bên gửi.

## Hai công ty sáp nhập đều dùng `10.0.0.0/16`. Vấn đề khi nối VPN?
- [x] Không biết gói thuộc bên nào
- [ ] Băng thông giảm đi đúng một nửa
- [ ] ARP chạy xuyên qua cả hai mạng
- [ ] Mọi máy phải đổi địa chỉ MAC
> Dải chồng nhau thì định tuyến mơ hồ; phải đánh số lại hoặc NAT.
