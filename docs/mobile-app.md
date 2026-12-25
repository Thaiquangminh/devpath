# Ứng dụng điện thoại (iOS và Android)

Có ba mức, từ dễ đến khó. Với việc tự học cá nhân, mức 1 hoặc 2 là đủ.

## Mức 1: Cài web như app (PWA), không tốn gì
Mở trang Miu đã deploy bằng điện thoại.
- iPhone (Safari): Chia sẻ > Thêm vào MH chính.
- Android (Chrome): menu ⋮ > Cài đặt ứng dụng.

App mở toàn màn hình, có icon riêng, dùng thanh điều hướng đáy. Cần web đã deploy qua HTTPS.

## Mức 2: App thật bằng Capacitor, tự cài lên máy mình
Capacitor bọc trang web đã deploy trong một vỏ native. Code React giữ nguyên, nên sửa web là app cập nhật theo, không phải gửi lại bản mới. Cấu hình ở `frontend/capacitor.config.js`.

Cần: web đã deploy qua HTTPS (ví dụ `https://devpath.example.com`), Node 20 trở lên. iOS cần máy Mac có Xcode; Android cần Android Studio.

    cd frontend
    npm install
    export MIU_URL=https://miu.example.com      # tên cũ DEVPATH_URL vẫn dùng được
    npx cap add ios        # chỉ làm một lần, cần Mac, Xcode và CocoaPods
    npx cap add android    # chỉ làm một lần
    npm run cap:assets     # tạo icon và màn hình chờ từ frontend/resources
    npm run cap:sync       # mỗi khi đổi MIU_URL hoặc cập nhật plugin
    npm run cap:ios        # mở Xcode: chọn máy, bấm Run
    npm run cap:android    # mở Android Studio: bấm Run

Thử trên máy thật:
- **iPhone**: Xcode > Signing & Capabilities, chọn Team (Apple ID miễn phí cũng được, nhưng bản cài hết hạn sau 7 ngày). Cắm cáp, chọn máy, Run.
- **Android**: bật Tùy chọn nhà phát triển > Gỡ lỗi USB, cắm cáp, Run. Hoặc Build > Build APK rồi chép file .apk sang máy để cài.

Thử với server trên máy tính trong cùng Wi-Fi: đặt `MIU_URL=http://<IP máy tính>:5173` (cần chạy `npm run dev -- --host`). Cấu hình tự bật cleartext cho địa chỉ http. Chỉ để thử, đừng dùng khi deploy thật vì mật khẩu đi qua mạng không mã hóa.

## Mức 3: Đưa lên App Store / Google Play
Phần code không khó. Phần tốn công là tài khoản, ký, và chờ duyệt.

| | iOS (App Store) | Android (Google Play) |
|---|---|---|
| Tài khoản | Apple Developer Program, **99 USD/năm** | Google Play Console, **25 USD một lần** |
| Ký app | Xcode tự quản lý chứng chỉ (Automatic signing) | Tạo keystore, **giữ file này cẩn thận**: mất thì không cập nhật được app |
| Build | Xcode > Product > Archive > Distribute App | Android Studio > Build > Generate Signed Bundle (.aab) |
| Thử nghiệm kín | **TestFlight**: mời tối đa 100 người bằng email, không cần duyệt đầy đủ | **Internal testing**: mời bằng email, có sau vài phút |
| Duyệt | Thường 1–2 ngày, có thể bị từ chối | Vài ngày với tài khoản mới; tài khoản cá nhân mới phải thử nghiệm kín với ít nhất 12 người trong 14 ngày trước khi phát hành công khai |
| Cần chuẩn bị | Ảnh chụp màn hình, mô tả, chính sách quyền riêng tư (URL), icon 1024×1024 | Tương tự, thêm form khai báo dữ liệu và độ tuổi |

Lưu ý:
- **Apple có thể từ chối app chỉ là trang web đóng gói** (điều khoản 4.2: chức năng tối thiểu). Dùng TestFlight cho bạn bè hoặc nhóm nhỏ thì thường ổn. Nếu muốn công khai, nên bổ sung chức năng native (thông báo nhắc học hằng ngày, lưu offline) hoặc giải thích rõ giá trị của app khi nộp.
- Có đăng ký tài khoản và dữ liệu người dùng, nên cần **chính sách quyền riêng tư** công khai và nút **xóa tài khoản** trong app (đã có ở Cài đặt; cả hai store đều yêu cầu).
- Đổi `appId` (`com.miuhoc.app`) thành id của bạn (ví dụ `com.tenban.miu`) **trước** khi `cap add`: sau khi lên store thì không đổi được.
- Tăng số phiên bản (`versionCode` Android, `CFBundleVersion` iOS) cho mỗi lần gửi bản mới.

## Việc server phải làm trước
App chỉ là cái vỏ, nên server phải chạy được trên internet:
1. Backend C# (có `Dockerfile`) lên Render, Railway hoặc Fly.io; PostgreSQL lên Neon hoặc Supabase. Đặt `ConnectionStrings__Default` và (nếu muốn trợ lý Claude) `Anthropic__ApiKey`.
2. Backend đã phục vụ luôn giao diện React (thư mục `wwwroot`), nên **chỉ cần một địa chỉ** cho cả web và API. Đó cũng là `MIU_URL`, và cookie đăng nhập hoạt động bình thường vì cùng một địa chỉ.
3. Bắt buộc HTTPS.

Chạy app trên Netlify (chỉ phần giao diện) thì cần thêm cấu hình CORS và cookie chéo trang; cách đơn giản hơn là deploy cả khối lên một nơi như trên.

## Tên và biểu tượng

Tên app là **Miu**, mã ứng dụng `com.miuhoc.app` (đặt trong `frontend/capacitor.config.js`). Nếu đã chạy `npx cap add ios/android` với mã cũ `com.devpath.app`, xóa thư mục `ios/` hoặc `android/` rồi chạy lại `npx cap add` để nhận mã mới (khi đã lên cửa hàng thì không được đổi mã nữa). Icon và màn chờ (hình Miu) ở `frontend/resources/`; chạy `npm run cap:assets` để sinh đủ kích thước cho iOS và Android.

Luyện nói: nhận giọng nói không chạy trong WebView của iOS. Trên iPhone, mở bản web bằng Safari (hoặc thêm vào màn hình chính) khi muốn dùng Đọc to, Nói theo và Nói chuyện với AI bằng micro.
