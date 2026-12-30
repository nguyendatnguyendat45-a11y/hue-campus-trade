# Kiểm thử, Vận hành & Triển khai (Deployment)

Tài liệu hướng dẫn kiểm tra chất lượng mã nguồn và triển khai **CampusTrade** lên môi trường Web (Vercel) cũng như Mobile / Desktop. Đối với cài đặt từ đầu cho người mới, xem [`docs/setup_guide.md`](./setup_guide.md).

---

## 1. Kiểm tra chất lượng mã nguồn

Trước mỗi lần commit hoặc phát hành, chạy các lệnh sau tại thư mục gốc dự án:

```bash
# 1. Cài đặt dependencies
flutter pub get

# 2. Phân tích tĩnh (Lint & Static Analysis)
flutter analyze

# 3. Chạy toàn bộ unit test & widget test (31 test cases)
flutter test
```

### Bộ kiểm thử hiện có trong `test/`

| Tệp kiểm thử | Phạm vi kiểm tra |
| :--- | :--- |
| [`test/widget_test.dart`](../test/widget_test.dart) | Khởi chạy smoke test cho `CampusTradeApp`. |
| [`test/report_model_test.dart`](../test/report_model_test.dart) | Parse dữ liệu `ReportModel` lồng `ProductModel` & `UserProfile`, xử lý an toàn khi thiếu trường tùy chọn. |
| [`test/core_and_models_test.dart`](../test/core_and_models_test.dart) | Kiểm tra `ErrorFormatter` (bao gồm lỗi trùng đánh giá), `HueUniversity.isValidHueEmail`, `Formatters`, `LocationService`, `UserProfile`, `ProductModel`, `ChatRoomModel`, `MessageModel`, `AppTheme` & `AppColorsDark`. |
| [`test/auth_provider_test.dart`](../test/auth_provider_test.dart) | Kiểm tra `currentUserIdProvider` (chuyển đổi `signedIn -> signedOut -> signedIn`, không rebuild thừa khi `tokenRefreshed`) và phân luồng `AuthGate` vào `AdminPortalScreen` / chống dùng profile cũ khi đang loading. |

---

## 2. Cấu hình Triển khai Web lên Vercel

Dự án đi kèm sẵn 2 tệp cấu hình ở thư mục gốc:
- [`vercel.json`](../vercel.json)
- [`scripts/vercel_build.sh`](../scripts/vercel_build.sh)

### Cơ chế hoạt động khi build trên Vercel
1. **Không dùng Node.js:** `installCommand` bỏ qua bước cài npm mặc định.
2. **Cài Flutter SDK tự động:** `scripts/vercel_build.sh` clone nhánh `stable` (shallow `--depth 1`) vào `$HOME/flutter` và bật `--enable-web`.
3. **Tạo `.env` từ Environment Variables:** Vì `pubspec.yaml` khai báo `.env` trong mục `assets:` nhưng `.gitignore` bỏ qua `.env`, script sẽ ghi `SUPABASE_URL` và `SUPABASE_PUBLISHABLE_KEY` (hoặc `SUPABASE_ANON_KEY`) từ **Vercel Environment Variables** vào tệp `.env` trước khi build. Lưu ý `SupabaseConstants` sẽ ném `StateError` nếu thiếu các biến này.
4. **Biên dịch & Xuất bản:** Chạy `flutter build web --release` và xuất bản thư mục `build/web`.
5. **SPA Routing & Cache Headers (`vercel.json`):**
   - Mọi đường dẫn `/(.*)` được rewrite về `/index.html`.
   - Các tệp điều phối (`index.html`, `flutter_bootstrap.js`, `flutter_service_worker.js`, `version.json`, `assets/.env`) sử dụng `Cache-Control: no-cache, no-store, must-revalidate` để người dùng luôn nhận bản cập nhật mới nhất.
   - Thư mục `/assets/(.*)` được cache dài hạn (`max-age=31536000, immutable`).

### Cách triển khai
- **Cách A — Tự động qua Git:**
  1. Đẩy code lên GitHub / GitLab / Bitbucket.
  2. Tạo Project mới trên [Vercel](https://vercel.com), trỏ vào repository.
  3. Vào **Project Settings → Environment Variables**, thêm **`SUPABASE_URL`** và **`SUPABASE_PUBLISHABLE_KEY`** (bắt buộc).
  4. Nhấn **Deploy**.
- **Cách B — Qua Vercel CLI:**
  ```bash
  vercel --prod
  ```

---

## 3. Build ứng dụng Mobile & Desktop

```bash
# Android APK / App Bundle
flutter build apk --release
flutter build appbundle --release

# iOS (trên macOS có Xcode)
flutter build ipa --release

# Windows Desktop (trên Windows có Visual Studio C++)
flutter build windows --release
```

### Checklist trước khi phát hành chính thức
- [ ] Đã kiểm tra `.env` (local) hoặc Environment Variables trên Vercel có đủ `SUPABASE_URL` và `SUPABASE_PUBLISHABLE_KEY` trỏ đúng dự án Supabase Production.
- [ ] Đã chạy [`docs/database_schema.sql`](./database_schema.sql) trong Supabase SQL Editor (đầy đủ 9 bảng, `is_admin()`, trigger `prevent_profile_privilege_escalation`, triggers rating và 4 hàm RPC).
- [ ] Đã tạo Storage bucket Public tên `product-images` kèm policy đọc/ghi phù hợp và bật Realtime cho bảng `messages` (xem [`docs/setup_guide.md`](./setup_guide.md)).
- [ ] Đã bật **Leaked Password Protection** trong Supabase Auth Dashboard (khuyến nghị bảo mật).
- [ ] `flutter analyze` báo `No issues found!` và `flutter test` đạt 100% pass.
