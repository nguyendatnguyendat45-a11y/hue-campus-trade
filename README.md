<div align="center">

# CampusTrade — Chợ Sinh viên Đại học Huế

**Nền tảng trao đổi giáo trình, đồ dùng sinh viên & hỗ trợ khẩn cấp nội bộ dành cho 13 trường/khoa thành viên thuộc Đại học Huế.**

[![Flutter](https://img.shields.io/badge/Flutter-Web%20%7C%20Android%20%7C%20iOS%20%7C%20Desktop-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.13.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![Riverpod](https://img.shields.io/badge/State-Riverpod%203.x-2D9CDB)](https://riverpod.dev)
[![Vercel](https://img.shields.io/badge/Deploy-Vercel%20Ready-000000?logo=vercel&logoColor=white)](./vercel.json)

[Hướng dẫn cài đặt cho người mới](./docs/setup_guide.md) · [Mục lục tài liệu](./docs/README.md) · [Kiến trúc](./docs/architecture.md) · [Đặc tả tính năng](./docs/features.md) · [Cơ sở dữ liệu](./docs/database.md) · [Triển khai](./docs/deployment.md)

</div>

---

## Tổng quan

**CampusTrade** kết nối sinh viên thuộc 13 trường và khoa thành viên Đại học Huế (HUSC, HCE, HUFLIS, HUAF, DHSP, HUL, HueUMP, HUHT, HUA, HSET, HUEIS, HUE-FPE, HUE-QT) để trao đổi giáo trình, đồ phòng trọ, thiết bị học tập, đồ tặng 0đ và tin cầu cứu/tìm đồ thất lạc trong khuôn viên trường.

Ứng dụng hỗ trợ giao diện **Light Mode (Hairline Flat)** và **Dark Mode (Deep Navy)**, tự động thích ứng bố cục từ điện thoại (`NavigationBar`, lưới 2 cột) đến máy tính bảng/Web (Sidebar điều hướng, lưới 3–5 cột và trang chi tiết 2 cột).

---

## Tính năng chính

- **Xác thực & Phân quyền đa vai trò:** Đăng nhập bằng **email đăng ký**, khôi phục mật khẩu qua OTP, cấp tích xanh tự động cho email đuôi ĐH Huế hoặc qua tải ảnh thẻ sinh viên; phân luồng `AuthGate` tách biệt **Sinh viên**, **Tài khoản bị khóa** và **Quản trị viên (Admin)**.
- **5 loại tin đăng & Định vị Campus:** Hỗ trợ Bán (`sell`), Cần mua (`buy`), Tặng 0đ (`giveaway`), Cầu cứu (`sos`) và Tìm đồ thất lạc (`lost_found`); tích hợp GPS (`geolocator`), 12 tọa độ cơ sở/KTX ĐH Huế, lọc theo khoảng giá/trường/gần nhất và mở chỉ đường Google Maps.
- **Lưu tin 1-chạm (`saved_products`):** Lưu và bỏ lưu nhanh ngay trên thẻ sản phẩm (`ProductCard`) với phản hồi tức thì và đồng bộ PostgreSQL.
- **Tối ưu ảnh (`ImageCompressService`):** Tự động nén ảnh lên tới 15MB về cạnh tối đa `1200px` (JPEG 80%) trước khi tải lên Supabase Storage.
- **Quản lý tin đăng & Đánh giá uy tín:** Chuyển trạng thái 1-chạm (`available`, `reserved`, `sold`, `hidden`), đánh giá 1–5 sao (tự động tính `rating_avg` qua database trigger).
- **Chat 1-1 Realtime & Trạng thái hoạt động:** Nhắn tin tức thì, gửi ảnh, emoji nhanh, đặt lịch hẹn giờ + điểm hẹn an toàn trong khuôn viên ĐH Huế và hiển thị trạng thái trực tuyến (`last_seen_at`).
- **Cổng Quản trị viên (`AdminPortalScreen`):** Dashboard thống kê thời gian thực theo từng trường, xử lý báo cáo vi phạm (`pending`/`resolved`/`dismissed`), xóa bài vi phạm và khóa/mở khóa tài khoản sinh viên qua RPC bảo mật.

---

## Công nghệ sử dụng

| Thành phần | Thư viện / Nền tảng | Mục đích |
| :--- | :--- | :--- |
| **Framework** | Flutter (`Dart ^3.13.0`) | Ứng dụng đa nền tảng Web, Mobile, Desktop |
| **State Management** | `flutter_riverpod ^3.5.0` | Quản lý trạng thái theo phiên đăng nhập (`currentUserIdProvider`) |
| **Backend** | `supabase_flutter ^2.18.3` | Auth OTP, PostgreSQL + RLS, RPC, Realtime, Storage |
| **Nén & Hiển thị ảnh** | `flutter_image_compress ^2.5.1`, `image_picker ^1.2.4`, `cached_network_image ^4.0.7` | Chọn ảnh, nén client trước upload và cache ảnh mạng |
| **UI & Định vị** | `flutter_staggered_grid_view ^0.7.0`, `geolocator ^14.1.2`, `url_launcher ^6.3.3` | Lưới Masonry đa cột, lấy GPS và mở chỉ đường Google Maps |
| **Cấu hình & Lưu trữ** | `flutter_dotenv ^5.2.1`, `shared_preferences ^2.5.2`, `intl ^0.20.3` | Đọc `.env`, lưu giao diện Sáng/Tối, định dạng tiền tệ/thời gian |
| **Triển khai Web** | Vercel ([`vercel.json`](./vercel.json)) | Build & host Flutter Web SPA tự động |

---

## Cấu trúc thư mục

```text
hue_campus_trade/
├── docs/
│   ├── README.md                  # Mục lục tài liệu kỹ thuật
│   ├── setup_guide.md             # Hướng dẫn cài đặt từng bước cho người mới
│   ├── architecture.md            # Kiến trúc Feature-first, Riverpod, Theme & Responsive
│   ├── features.md                # Đặc tả chi tiết các phân hệ tính năng
│   ├── database.md                # Thiết kế 9 bảng PostgreSQL, RLS, Triggers & RPC
│   ├── deployment.md              # Kiểm thử và triển khai Web (Vercel) / Mobile
│   ├── database_schema.sql        # Script khởi tạo toàn bộ schema, RLS, triggers, RPC & Admin
│   └── seed_data.sql              # Dữ liệu mẫu (8 sinh viên HUSC, 21 bài đăng, đánh giá)
├── lib/
│   ├── main.dart                  # Điểm khởi chạy ứng dụng & nạp .env / Supabase
│   ├── core/
│   │   ├── constants/             # app_colors.dart, hue_universities.dart, supabase_constants.dart
│   │   ├── services/              # image_compress_service.dart, location_service.dart
│   │   ├── theme/                 # app_theme.dart (Light & Dark), theme_controller.dart
│   │   └── utils/                 # error_formatter.dart, formatters.dart, responsive_layout.dart
│   └── features/
│       ├── admin/                 # AdminController, ReportModel, AdminPortalScreen
│       ├── auth/                  # AuthController, AuthGate, Welcome, Login, Register, ForgotPassword
│       ├── chat/                  # ChatController, ChatRoomModel, MessageModel, ChatList & Detail
│       ├── home/                  # HomeScreen (Feed, Filter, Notifications, Profile)
│       ├── info/                  # TermsOfServiceScreen, UserGuideScreen
│       ├── product/               # ProductController, Product/Review models, Post/Detail/Filter/Card
│       └── profile/               # UserProfile, MyProductsScreen, SavedProductsScreen, AccountSettings
├── scripts/
│   └── vercel_build.sh            # Script cài Flutter SDK và build web trên Vercel
├── test/                          # 4 tệp kiểm thử (31 unit & widget test cases)
├── .env.example                   # Mẫu biến môi trường Supabase
└── vercel.json                    # Cấu hình rewrite SPA và cache headers trên Vercel
```

---

## Cài đặt nhanh (Quick Start)

> [!NOTE]
> Nếu bạn mới làm quen với Flutter hoặc chưa từng cấu hình Supabase, hãy làm theo hướng dẫn từng bước tại **[Hướng dẫn cài đặt cho người mới (`docs/setup_guide.md`)](./docs/setup_guide.md)**.

```bash
# 1. Cài đặt thư viện
flutter pub get

# 2. Tạo file .env từ mẫu (Windows PowerShell: Copy-Item .env.example .env)
cp .env.example .env
# Mở .env và điền SUPABASE_URL cùng SUPABASE_PUBLISHABLE_KEY của bạn

# 3. Khởi tạo database trên Supabase SQL Editor
# Chạy docs/database_schema.sql (bắt buộc) và docs/seed_data.sql (tùy chọn dữ liệu mẫu),
# tạo Storage bucket public tên "product-images" và bật Realtime cho bảng "messages".

# 4. Kiểm tra mã nguồn & chạy test
flutter analyze
flutter test

# 5. Khởi chạy ứng dụng
flutter run -d chrome   # Chạy Web trên Chrome
flutter run             # Chạy trên thiết bị di động / giả lập
```

> [!IMPORTANT]
> Trong trường hợp sử dụng dữ liệu mẫu từ [`docs/seed_data.sql`](./docs/seed_data.sql), bạn có thể đăng nhập nhanh với mật khẩu chung `MatKhau@123`:
> - **Admin:** `admin@hueuni.edu.vn`
> - **Sinh viên mẫu:** `23t1080051@husc.edu.vn`
