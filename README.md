# BL Reading Manager

Ứng dụng **local-first** để quản lý việc đọc truyện BL: thư viện, chapter hiện tại, giới hạn chapter mỗi ngày, hàng đợi, AI hỗ trợ (không spoiler), đồng bộ sau này giữa Android và PC.

Xem kiến trúc, giới hạn Chrome, và schema: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Chạy app (Android / web)

```bash
cd apps/mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Chrome extension (PC)

```bash
cd apps/chrome-extension
npm install
npm run build
```

Trong `chrome://extensions` bật Developer mode → Load unpacked → chọn `apps/chrome-extension/dist`.

Extension **không** đọc lịch sử trình duyệt. Chỉ lấy URL/title tab hiện tại khi bạn mở popup hoặc bấm action.

## Quyền riêng tư

- Mặc định AI chỉ dùng metadata đọc (tên truyện, chapter).  
- Không gửi HTML trang trừ khi bạn bật rõ trong Settings.  
- Không Accessibility Service để đọc Chrome.
