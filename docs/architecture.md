# Kiến trúc Hệ thống & Thiết kế Giao diện

Tài liệu này mô tả cách tổ chức mã nguồn, luồng trạng thái Riverpod, hệ thống màu sắc (Light & Dark Mode) và cơ chế đáp ứng đa màn hình (Responsive) của **CampusTrade**.

---

## 1. Tổ chức mã nguồn (Feature-First Architecture)

Dự án chia thành 2 lớp chính trong `lib/`:
- **`lib/core/`**: Chứa các thành phần dùng chung toàn ứng dụng:
  - `constants/`: Bảng màu Light/Dark (`app_colors.dart`), cấu hình biến môi trường Supabase (`supabase_constants.dart`), danh sách 13 trường thành viên ĐH Huế (`hue_universities.dart`).
  - `services/`: `ImageCompressService` (`image_compress_service.dart` — nén ảnh trước khi upload) và `LocationService` (`location_service.dart` — định vị GPS, tính khoảng cách, danh sách 12 cơ sở ĐH Huế, mở Google Maps).
  - `theme/`: Cấu hình `AppTheme.lightTheme` & `AppTheme.darkTheme` (`app_theme.dart`) và `ThemeController` (`theme_controller.dart` — lưu chế độ giao diện bằng `SharedPreferences`).
  - `utils/`: `ErrorFormatter` (chuẩn hóa thông báo lỗi tiếng Việt), `Formatters` (tiền tệ VNĐ, thời gian tương đối, trạng thái Online/Offline), `ResponsiveLayout` (breakpoints & `ResponsiveCenterBox`).
- **`lib/features/`**: Mỗi phân hệ nghiệp vụ độc lập gồm `models/`, `controllers/`, `views/`, `widgets/`:
  - `auth/`: Đăng nhập (email), Đăng ký, Quên mật khẩu OTP, `AuthController`, `currentUserIdProvider`, `AuthGate`.
  - `home/`: `HomeScreen` tích hợp điều hướng thích ứng (Mobile `NavigationBar` / Wide Sidebar), bảng tin, thông báo và hồ sơ cá nhân.
  - `product/`: Danh sách tin, 5 loại tin (`sell`, `buy`, `giveaway`, `sos`, `lost_found`), bộ lọc trường/giá/khoảng cách, đăng tin + upload ảnh + GPS, chi tiết sản phẩm & đánh giá.
  - `chat/`: Danh sách phòng chat (`chatRoomsProvider`) và nhắn tin Realtime (`messagesStreamProvider`), gửi ảnh, hẹn giờ & địa điểm gặp.
  - `profile/`: Mô hình `UserProfile`, Tin đăng của tôi (`MyProductsScreen`), Tin đã lưu (`SavedProductsScreen`), Cài đặt tài khoản (`AccountSettingsScreen`).
  - `admin/`: Cổng quản trị viên 3 tab (`AdminPortalScreen`: Thống kê, Báo cáo vi phạm, Quản lý sinh viên).
  - `info/`: Hướng dẫn sử dụng (`UserGuideScreen`) và Điều khoản & Quy chế ĐH Huế (`TermsOfServiceScreen`).

---

## 2. Luồng điều hướng & Xác thực (`AuthGate`)

`AuthGate` ([`lib/features/auth/views/auth_gate.dart`](../lib/features/auth/views/auth_gate.dart)) lắng nghe `authStateProvider` (luồng `onAuthStateChange` của Supabase Auth) và `currentProfileProvider`:

```mermaid
flowchart TD
    AppStart["CampusTradeApp (main.dart)"] --> AuthGate["AuthGate (ConsumerWidget)"]
    AuthGate -->|"session == null"| Welcome["WelcomeScreen (Login / Register)"]
    AuthGate -->|"session != null"| LoadProfile["currentProfileProvider"]
    LoadProfile -->|"Đang tải hoặc profile.id != session.user.id"| Loading["CircularProgressIndicator"]
    LoadProfile -->|"profile.id == session.user.id & isBanned"| Banned["_BannedAccountScreen (Hiện lý do + Đăng xuất)"]
    LoadProfile -->|"profile.id == session.user.id & isAdmin"| Admin["AdminPortalScreen (3 Tab Quản trị)"]
    LoadProfile -->|"role == 'student' (hoặc chưa có profile)"| Home["HomeScreen (Chợ Sinh viên)"]
    Admin -->|"Nút 'Xem Chợ SV'"| HomePreview["HomeScreen (isFromAdmin = true)"]
    HomePreview -->|"Banner 'Về Quản trị'"| Admin
```

### Bảo đảm đồng bộ State khi đổi tài khoản
- **`currentUserIdProvider`** ([`lib/features/auth/controllers/auth_controller.dart`](../lib/features/auth/controllers/auth_controller.dart)) theo dõi `authStateProvider` và chuẩn hóa đầu ra thành `String? userId`. Nhờ `Provider` so sánh giá trị bằng `==`, các provider phụ thuộc chỉ rebuild khi **ID người dùng thực sự thay đổi** (đăng nhập, đăng xuất, đổi tài khoản), tránh reload thừa khi Supabase phát sự kiện `tokenRefreshed` hoặc `userUpdated`.
- Toàn bộ provider theo phiên người dùng (`currentProfileProvider`, `savedProductIdsProvider`, `myProductsProvider`, `chatRoomsProvider`, `adminStatsProvider`, `adminReportsProvider`, `adminUsersProvider`) đều `ref.watch(currentUserIdProvider)` ngay đầu hàm build, đảm bảo không bao giờ bị mất subscription khi đang ở trạng thái đăng xuất (`userId == null`).
- Tại `AuthGate`, trước khi phân luồng theo `isBanned` hoặc `isAdmin`, widget kiểm tra `profile != null && profile.id == session.user.id` để tránh dùng nhầm `value` cũ của tài khoản trước trong lúc hồ sơ của phiên mới đang được tải.

---

## 3. Hệ thống Design System (*Light Hairline Flat* & *Dark Deep Navy*)

Được định nghĩa tập trung trong [`app_colors.dart`](../lib/core/constants/app_colors.dart), [`app_theme.dart`](../lib/core/theme/app_theme.dart) và [`theme_controller.dart`](../lib/core/theme/theme_controller.dart):

- **Light Mode (Hairline Flat UI):**
  - Nền dịu mắt (`#F9FAFB`), bề mặt thẻ trắng (`#FFFFFF`), không đổ bóng nặng (`elevation: 0`), dùng viền mảnh 1px (`#E5E7EB`).
  - Màu thương hiệu chính: `primary` `#0F766E` (Teal-700), `primaryDark` `#115E59`, `primaryLight` `#CCFBF1`, `primaryTint` `#F0FDFA`.
  - Trạng thái ngữ nghĩa: `success` (`#059669`), `warning` (`#D97706`), `error` (`#DC2626`).
- **Dark Mode (Deep Navy):**
  - Nền tối sâu (`#070913`), bề mặt card (`#111625`), lớp overlay/dialog (`#192033`), giữ phân cấp tương phản theo bậc bề mặt.
  - Màu trạng thái hiệu chỉnh cho nền tối: `warning` (`#FF8904`), `success` (`#00D492`), `error` (`#FF6467`).
  - Hỗ trợ 3 chế độ (`ThemeMode.light`, `ThemeMode.dark`, `ThemeMode.system`) lưu bền bỉ qua `SharedPreferences`.
- **Tương tác Material:** Các `ListTile` có nền hoặc bo góc đều được bọc bằng `Material(..., clipBehavior: Clip.antiAlias)` để giữ trọn hiệu ứng gợn sóng (`InkWell`) chuẩn Material 3.

---

## 4. Thiết kế Responsive (Mobile · Tablet · Web)

Cấu hình tại [`responsive_layout.dart`](../lib/core/utils/responsive_layout.dart):

| Thành phần / Ngưỡng | Điều kiện (`MediaQuery.sizeOf(context).width`) | Bố cục áp dụng |
| :--- | :--- | :--- |
| **Điện thoại (`isMobile`)** | `< 800px` | Thanh điều hướng `NavigationBar` ở dưới cùng; lưới sản phẩm **2 cột** (`< 600px`) hoặc **3 cột** (`600px – 899px`); trang chi tiết xếp dọc kèm `bottomSheet` cố định nút Nhắn tin. |
| **iPad / Tablet (`isTablet`)** | `650px – 949px` | Lưới sản phẩm **3 cột**; từ `>= 800px` chuyển sang bố cục `isWide`. |
| **iPad ngang & Web (`isWide`)** | `>= 800px` | Thanh **Sidebar cố định bên trái (`250px`)** kèm thông tin người dùng; lưới sản phẩm **4 cột** (`900px – 1299px`) hoặc **5 cột** (`>= 1300px`); trang chi tiết chia **2 cột**. |

Các màn hình nội dung đơn cột (Đăng nhập, Đăng ký, Quên mật khẩu, Đăng tin, Chat, Hồ sơ, Admin, Điều khoản, Hướng dẫn) đều được bọc bởi **`ResponsiveCenterBox(maxWidth: ...)`** để cân đối trên màn hình Desktop rộng.
