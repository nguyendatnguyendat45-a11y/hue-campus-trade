# Hướng dẫn Cài đặt & Chạy Dự án cho Người mới (`Setup Guide`)

Tài liệu này hướng dẫn từng bước từ lúc máy chưa có gì cho đến khi chạy được **CampusTrade ĐH Huế** trên máy tính (Web / Windows / Android / iOS), phù hợp cho người mới bắt đầu với Flutter và Supabase.

---

## Bước 1: Chuẩn bị công cụ trên máy tính

Bạn cần cài đặt các công cụ sau:

1. **Git**: Tải tại [git-scm.com](https://git-scm.com/downloads) để tải mã nguồn.
2. **Flutter SDK (nhánh `stable`, kèm Dart `^3.13.0`)**:
   - Xem hướng dẫn cài chính thức cho Windows / macOS / Linux tại [docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install).
   - Sau khi giải nén và thêm thư mục `flutter/bin` vào `PATH`, mở Terminal (PowerShell hoặc bash) và kiểm tra:
     ```bash
     flutter --version
     flutter doctor
     ```
3. **Trình soạn thảo mã nguồn (IDE)**:
   - Khuyến nghị **Visual Studio Code** (cài thêm extension **Flutter** và **Dart**) hoặc **Android Studio**.
4. **Môi trường chạy ứng dụng** (chọn ít nhất 1):
   - **Web (nhanh nhất để test):** Cài trình duyệt **Google Chrome** hoặc **Microsoft Edge**.
   - **Android:** Cài **Android Studio** + **Android SDK** + tạo 1 máy ảo (Emulator) hoặc cắm điện thoại bật *USB Debugging*.
   - **Windows Desktop:** Cần cài Visual Studio với workload *Desktop development with C++* (chỉ cần nếu muốn build/chạy native Windows app).
   - **iOS (chỉ trên macOS):** Cần cài **Xcode** và **CocoaPods**.

> [!TIP]
> Nếu bạn chỉ muốn chạy thử nhanh trên trình duyệt Web (`Chrome`), bạn chỉ cần **Git**, **Flutter SDK** và **Chrome** — chưa cần cài Android Studio ngay.

---

## Bước 2: Tải mã nguồn & cài đặt thư viện

Mở Terminal tại thư mục bạn muốn lưu dự án và chạy lần lượt:

```bash
# 1. Tải mã nguồn về máy (nếu chưa có sẵn thư mục dự án)
git clone <repository-url>
cd hue_campus_trade

# 2. Tải toàn bộ thư viện Flutter được khai báo trong pubspec.yaml
flutter pub get
```

---

## Bước 3: Tạo và cấu hình Backend trên Supabase

CampusTrade sử dụng **Supabase** (PostgreSQL + Auth + Storage + Realtime) làm toàn bộ backend.

### 3.1. Tạo dự án Supabase mới
1. Đăng nhập vào [supabase.com/dashboard](https://supabase.com/dashboard).
2. Chọn **New project** → đặt tên dự án (ví dụ `campus-trade-hue`), chọn mật khẩu Database và khu vực gần Việt Nam (ví dụ **Singapore**).
3. Chờ 1–2 phút để Supabase khởi tạo xong.

### 3.2. Tạo cấu trúc Database, Policies, Triggers & Admin
1. Trong Supabase Dashboard, mở mục **SQL Editor** ở thanh bên trái → bấm **New query**.
2. Mở tệp [`docs/database_schema.sql`](./database_schema.sql) trong dự án, **sao chép toàn bộ nội dung** và dán vào SQL Editor.
3. Bấm **Run** (hoặc `Ctrl + Enter` / `Cmd + Enter`).

Script này hoàn toàn **idempotent** (chạy mới hay chạy lại đều an toàn) và sẽ tự động thiết lập:
- Đủ **9 bảng** (`universities`, `categories`, `profiles`, `products`, `chat_rooms`, `messages`, `reports`, `reviews`, `saved_products`).
- **Row-Level Security (RLS)**, hàm `is_admin()`, trigger chống tự nâng quyền/tự duyệt tích xanh `prevent_profile_privilege_escalation`, trigger tự cập nhật `rating_avg`, trigger tự tạo `profiles` khi đăng ký.
- Các hàm RPC (`get_email_by_student_id`, `get_admin_stats`, `admin_ban_user`, `admin_unban_user`, `admin_approve_student_verification`, `admin_reject_student_verification`).
- **Storage Bucket `product-images`** (chế độ Public kèm policy đọc/ghi) và kích hoạt **Realtime** cho bảng `messages`.
- Dữ liệu khởi tạo gồm **13 trường/khoa ĐH Huế**, **6 danh mục**. Tài khoản quản trị mẫu chỉ được tạo bởi `docs/seed_data.sql` (dev/test).

### 3.3. *(Tùy chọn)* Nạp dữ liệu mẫu để trải nghiệm ngay
Nếu muốn có sẵn bài đăng, đánh giá và tài khoản sinh viên mẫu:
1. Mở một tab **New query** khác trong **SQL Editor**.
2. Sao chép toàn bộ nội dung tệp [`docs/seed_data.sql`](./seed_data.sql) dán vào và bấm **Run**.
3. Dữ liệu mẫu gồm **8 tài khoản sinh viên HUSC**, **21 bài đăng** (đủ 5 loại: bán, cần mua, tặng 0đ, SOS, tìm đồ thất lạc), **6 đánh giá** và **tin đã lưu mẫu**.

### 3.4. Kiểm tra Storage Bucket `product-images` & Realtime (đã tự tạo trong Bước 3.2)
File [`docs/database_schema.sql`](./database_schema.sql) đã tự động tạo sẵn bucket Public `product-images` và thêm bảng `messages` vào `supabase_realtime`. Bạn chỉ cần kiểm tra nhanh lại trên Dashboard nếu gặp lỗi:
- **Storage → Buckets:** Đảm bảo có bucket `product-images` ở chế độ **Public** cùng policy đọc/ghi trong **Storage → Policies**.
- **Database → Publications (`supabase_realtime`):** Đảm bảo công tắc của bảng **`messages`** đang bật để Chat 1-1 cập nhật tức thì.

### 3.5. Lấy khóa kết nối API
1. Vào **Project Settings** (biểu tượng bánh răng) → **API** (hoặc **API Keys**).
2. Sao chép 2 giá trị sau để dùng ở Bước 4:
   - **Project URL** (dạng `https://xxxxxxxxxxxx.supabase.co`)
   - **Publishable key** (hoặc **anon public key** trên giao diện cũ)

> [!TIP]
> Nếu muốn test đăng ký/đăng nhập nhanh mà không cần xác nhận email qua hộp thư, bạn có thể vào **Authentication → Providers → Email** và tắt tạm **Confirm email** trong môi trường phát triển.

---

## Bước 4: Tạo tệp cấu hình `.env`

Trong thư mục gốc của dự án đã có mẫu [`.env.example`](../.env.example). Hãy tạo bản sao tên `.env` và điền thông tin từ Bước 3.5.

- **Trên Windows (PowerShell):**
  ```powershell
  Copy-Item .env.example .env
  ```
- **Trên macOS / Linux / Git Bash:**
  ```bash
  cp .env.example .env
  ```

Mở tệp `.env` và điền giá trị thực tế của bạn:

```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_PUBLISHABLE_KEY=your-supabase-publishable-key-here
```

*(Ứng dụng cũng hỗ trợ fallback tên biến `SUPABASE_ANON_KEY` nếu bạn dùng anon key kiểu cũ.)*

> [!CAUTION]
> Tệp `.env` đã được khai báo trong `.gitignore`. Không bao giờ commit khóa bí mật hoặc service role key lên kho lưu trữ công khai. Lưu ý chỉ dùng **Publishable key / anon key** ở phía ứng dụng Flutter, tuyệt đối không đưa `service_role` key vào `.env`.

---

## Bước 5: Kiểm tra & Khởi chạy ứng dụng

Chạy các lệnh sau tại thư mục gốc `hue_campus_trade`:

```bash
# 1. Kiểm tra phân tích tĩnh (phải báo "No issues found!")
flutter analyze

# 2. Chạy toàn bộ bộ test tự động
flutter test

# 3. Xem danh sách thiết bị đang khả dụng
flutter devices
```

Sau đó chọn một trong các lệnh khởi chạy bên dưới:

```bash
# Chạy trên trình duyệt Web (Chrome) — khuyến nghị khi mới làm quen
flutter run -d chrome

# Chạy trên Android Emulator hoặc điện thoại đang kết nối
flutter run

# Chạy ứng dụng Windows Desktop (nếu đã cài Visual Studio C++)
flutter run -d windows
```

---

## Bước 6: Tài khoản thử nghiệm (khi đã chạy `seed_data.sql`)

| Vai trò | Email đăng nhập | Mã trong hồ sơ | Mật khẩu | Ghi chú |
| :--- | :--- | :--- | :--- | :--- |
| **Quản trị viên (Admin)** | `admin@hueuni.edu.vn` | `ADMIN01` | `MatKhau@123` | Vào thẳng `AdminPortalScreen`, có nút xem trước Chợ SV |
| **Sinh viên (Có tích xanh)** | `23t1080051@husc.edu.vn` | `23T1080051` | `MatKhau@123` | Có sẵn bài đăng, đánh giá và tin đã lưu mẫu |
| **Sinh viên (Có tích xanh)** | `23t1080004@husc.edu.vn` | `23T1080004` | `MatKhau@123` | Có bài đăng SOS & giáo trình |
| **Sinh viên (Chưa tích xanh)** | `anhtuan.23t1080089@gmail.com` | `23T1080089` | `MatKhau@123` | Dùng để test chức năng xác thực thẻ sinh viên |

> [!NOTE]
> Đăng nhập và đặt lại mật khẩu bằng email đăng ký. MSSV chỉ dùng trong hồ sơ, không dùng để tra cứu email.

---

## Bước 7: Xử lý các lỗi thường gặp cho người mới

| Hiện tượng / Lỗi | Nguyên nhân | Cách khắc phục |
| :--- | :--- | :--- |
| `THIẾU CẤU HÌNH BIẾN MÔI TRƯỜNG: SUPABASE_URL` | Chưa tạo tệp `.env` hoặc quên điền giá trị | Kiểm tra lại Bước 4, đảm bảo tệp `.env` nằm ngay cạnh `pubspec.yaml` và có đủ 2 dòng `SUPABASE_URL` và `SUPABASE_PUBLISHABLE_KEY`. |
| Lệnh `cp` báo lỗi trên Windows PowerShell | Một số phiên bản/shell không alias `cp` hoặc khác cú pháp | Dùng `Copy-Item .env.example .env` trong PowerShell. |
| Đăng bài có ảnh hoặc gửi ảnh chat báo lỗi upload | Chưa tạo Storage bucket `product-images` hoặc thiếu Storage policy | Thực hiện lại Bước 3.4: tạo bucket tên đúng là `product-images`, bật **Public**, thêm policy `SELECT` cho `public` và `INSERT`/`UPDATE` cho `authenticated`. |
| Nhắn tin nhưng đối phương không thấy nhảy tin mới ngay | Bảng `messages` chưa bật Realtime | Kiểm tra lại Bước 3.4: bật `messages` trong **Database → Publications (`supabase_realtime`)**. |
| `flutter pub get` báo lỗi phiên bản Dart SDK | Flutter trên máy đang ở bản cũ hơn Dart `^3.13.0` | Chạy `flutter upgrade` để cập nhật lên bản `stable` mới nhất. |
| Trang Web hiển thị trắng hoặc báo lỗi CORS/mạng | URL trong `.env` bị dư dấu `/` cuối hoặc sai project URL | Đảm bảo `SUPABASE_URL` có dạng `https://<project-id>.supabase.co` (không có dấu `/` ở cuối) và chạy lại `flutter run -d chrome`. |
