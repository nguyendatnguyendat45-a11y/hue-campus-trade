# Tài liệu Kỹ thuật — CampusTrade ĐH Huế

Bộ tài liệu đầy đủ cho dự án **CampusTrade** — nền tảng trao đổi giáo trình, đồ dùng sinh viên và hỗ trợ khẩn cấp dành riêng cho Đại học Huế.

---

## Danh mục tài liệu

| Tài liệu | Nội dung chính |
| :--- | :--- |
| **[1. Hướng dẫn Cài đặt cho Người mới (`setup_guide.md`)](./setup_guide.md)** | Hướng dẫn từng bước cài Flutter SDK, tạo dự án Supabase, chạy SQL schema & dữ liệu mẫu, tạo bucket `product-images`, bật Realtime, cấu hình `.env` và xử lý lỗi thường gặp. |
| **[2. Kiến trúc & Giao diện (`architecture.md`)](./architecture.md)** | Kiến trúc *Feature-first*, quản lý state bằng Riverpod 3 (`currentUserIdProvider`), luồng điều hướng `AuthGate`, Design Tokens (*Light Hairline Flat* & *Dark Deep Navy*), hệ thống *Responsive* cho Mobile / Tablet / Web. |
| **[3. Đặc tả Tính năng (`features.md`)](./features.md)** | Chi tiết từng phân hệ: Xác thực (MSSV, OTP, tích xanh), 5 loại tin đăng, Trang chủ & Lọc vị trí GPS, Lưu tin 1-chạm, Chat Realtime + Hẹn giờ/điểm giao dịch, Đánh giá, Dark Mode & Admin Portal. |
| **[4. Cơ sở dữ liệu & Supabase (`database.md`)](./database.md)** | Sơ đồ ER, mô tả chi tiết **9 bảng** PostgreSQL, chính sách RLS chống đệ quy, trigger bảo vệ phân quyền, Storage bucket `product-images` và các hàm RPC `SECURITY DEFINER`. |
| **[5. Kiểm thử & Triển khai (`deployment.md`)](./deployment.md)** | Quy trình kiểm tra chất lượng (`flutter analyze`, 31 tests trong `flutter test`), cấu hình deploy Vercel (`vercel.json`, `scripts/vercel_build.sh`) và build Mobile. |

---

## Liên kết nhanh trong mã nguồn

- Khởi chạy ứng dụng: [`lib/main.dart`](../lib/main.dart)
- Cổng phân luồng xác thực & phân quyền: [`lib/features/auth/views/auth_gate.dart`](../lib/features/auth/views/auth_gate.dart)
- Quản lý phiên đăng nhập & hồ sơ: [`lib/features/auth/controllers/auth_controller.dart`](../lib/features/auth/controllers/auth_controller.dart)
- Bộ chuyển đổi lỗi tiếng Việt: [`lib/core/utils/error_formatter.dart`](../lib/core/utils/error_formatter.dart)
- Hệ thống Responsive Layout: [`lib/core/utils/responsive_layout.dart`](../lib/core/utils/responsive_layout.dart)
- Danh sách 13 trường ĐH Huế: [`lib/core/constants/hue_universities.dart`](../lib/core/constants/hue_universities.dart)
- Toàn bộ SQL Schema, RLS, Triggers & RPC: [`docs/database_schema.sql`](./database_schema.sql)
- Dữ liệu mẫu phát triển & demo: [`docs/seed_data.sql`](./seed_data.sql)
