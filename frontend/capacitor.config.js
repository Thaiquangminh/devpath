// @ts-check
/**
 * Ứng dụng điện thoại = một "vỏ" native mở trang Miu đã deploy.
 * Đặt MIU_URL (ví dụ https://miu.onrender.com) trước khi chạy `npm run cap:sync` (tên cũ DEVPATH_URL vẫn dùng được).
 * Nhờ vậy ứng dụng dùng chung địa chỉ với bản web (cookie đăng nhập, API) và nội dung
 * cập nhật mà không phải gửi lại bản mới lên cửa hàng.
 * @type {import('@capacitor/cli').CapacitorConfig}
 */
const url = process.env.MIU_URL ?? process.env.DEVPATH_URL

export default {
  appId: 'com.miuhoc.app',
  appName: 'Miu',
  webDir: 'dist',
  server: url ? { url, cleartext: url.startsWith('http://'), allowNavigation: [new URL(url).host] } : undefined,
  ios: { contentInset: 'always', backgroundColor: '#f6f4ff' },
  android: { backgroundColor: '#f6f4ff', allowMixedContent: false },
}
