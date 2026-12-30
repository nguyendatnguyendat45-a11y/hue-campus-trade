# Thiết kế Cơ sở dữ liệu & Supabase

Backend của **CampusTrade** chạy trên nền tảng **Supabase** (PostgreSQL + Auth + Storage + Realtime).

Toàn bộ mã nguồn SQL được gói gọn trong **2 tệp duy nhất** trong thư mục `docs/`:
- **[`docs/database_schema.sql`](./database_schema.sql)**: Định nghĩa **9 bảng**, indexes, RLS policies, triggers, RPC functions, Storage bucket `product-images` + policy, Realtime cho `messages`, dữ liệu 13 trường ĐH Huế, và 6 danh mục; không tạo tài khoản mẫu.
- **[`docs/seed_data.sql`](./seed_data.sql)**: Chỉ chạy ở dev/test. Dữ liệu mẫu gồm 1 admin demo, 8 sinh viên HUSC, 21 bài đăng (đủ 5 loại `post_type`), 6 đánh giá và tin đã lưu mẫu.

---

## 1. Sơ đồ Quan hệ Thực thể (ER Diagram)

```mermaid
erDiagram
    profiles ||--o{ products : "seller_id"
    categories ||--o{ products : "category_id"
    products ||--o{ chat_rooms : "product_id"
    profiles ||--o{ chat_rooms : "buyer_id / seller_id"
    chat_rooms ||--o{ messages : "room_id"
    profiles ||--o{ messages : "sender_id"
    products ||--o{ reports : "product_id"
    profiles ||--o{ reports : "reporter_id (reports_reporter_profile_fkey)"
    profiles ||--o{ reviews : "seller_id"
    profiles ||--o{ reviews : "reviewer_id"
    profiles ||--o{ saved_products : "user_id"
    products ||--o{ saved_products : "product_id"

    profiles {
        uuid id PK
        text full_name
        text student_id
        text university
        text avatar_url
        text phone
        numeric rating_avg
        text role "student | admin"
        boolean is_banned
        text banned_reason
        boolean is_verified
        text verification_status "none | pending | approved | rejected"
        text verification_note
        text student_card_url
        timestamptz last_seen_at
        timestamptz created_at
        timestamptz updated_at
    }

    universities {
        int id PK
        text name
        text code
        text email_domain
    }

    categories {
        int id PK
        text name
        text icon
        text icon_name
    }

    products {
        uuid id PK
        uuid seller_id FK
        int category_id FK
        text title
        text description
        numeric price
        boolean is_free
        text post_type "sell | buy | giveaway | sos | lost_found"
        text[] images
        text status "available | reserved | sold | hidden"
        float8 latitude
        float8 longitude
        text location_name
        timestamptz created_at
        timestamptz updated_at
    }

    chat_rooms {
        uuid id PK
        uuid product_id FK
        uuid buyer_id FK
        uuid seller_id FK
        timestamptz created_at
        timestamptz updated_at
    }

    messages {
        uuid id PK
        uuid room_id FK
        uuid sender_id FK
        text content
        boolean is_read
        timestamptz created_at
    }

    reports {
        uuid id PK
        uuid product_id FK
        uuid reporter_id FK
        text reason
        text details
        text status "pending | resolved | dismissed"
        timestamptz created_at
        timestamptz resolved_at
    }

    reviews {
        uuid id PK
        uuid seller_id FK
        uuid reviewer_id FK
        uuid product_id FK
        int rating "1 - 5"
        text comment
        timestamptz created_at
    }

    saved_products {
        uuid id PK
        uuid user_id FK
        uuid product_id FK
        timestamptz created_at
    }
```

---

## 2. Chi tiết 9 Bảng Dữ liệu (`public` Schema)

| Bảng | Mô tả | Chi tiết & RLS |
| :--- | :--- | :--- |
| **`universities`** | 13 trường/khoa thành viên ĐH Huế | Bảng tra cứu công khai tên miền email và mã trường (`HUSC`, `HCE`, `HUFLIS`...). |
| **`categories`** | 6 danh mục hàng hóa | ID `1` (*Tất cả*), `2` (*Giáo trình & Sách*), `3` (*Đồ điện tử*), `4` (*Đồ phòng trọ*), `5` (*Dụng cụ học tập*), `6` (*Tặng 0đ*). |
| **`profiles`** | Hồ sơ sinh viên & Admin | Lưu `student_id`, `university`, `is_verified`, `verification_status` (`none`/`pending`/`approved`/`rejected`), `verification_note`, `rating_avg`, `role`, `is_banned`, `last_seen_at`. RLS cho phép đọc công khai, chủ sở hữu tự cập nhật hồ sơ (trừ cột phân quyền, khóa và tự duyệt tích xanh). |
| **`products`** | Tin đăng trao đổi, SOS & tìm đồ | Phân loại theo `post_type` (`sell`, `buy`, `giveaway`, `sos`, `lost_found`) và `status` (`available`, `reserved`, `sold`, `hidden`). Không hiển thị tin `hidden` cho người lạ; chặn người dùng bị khóa (`is_banned = true`) đăng tin. |
| **`chat_rooms`** | Phòng trao đổi 1–1 theo sản phẩm | Ràng buộc `UNIQUE (product_id, buyer_id)`. RLS chỉ cho phép `buyer_id` hoặc `seller_id` đọc và cập nhật. |
| **`messages`** | Tin nhắn trao đổi realtime | Hỗ trợ tin văn bản, tin ảnh (`[IMAGE]:<url>`), điểm hẹn (`[LOCATION]:...`) và lịch hẹn (`[APPOINTMENT]:...`). RLS chỉ cho phép thành viên trong `chat_rooms` đọc/gửi. |
| **`reports`** | Báo cáo bài đăng vi phạm | Khóa ngoại `reports_reporter_profile_fkey` trỏ tới `profiles(id)`. Người dùng được tạo báo cáo cho chính mình; chỉ Admin được xem và xử lý (`pending`, `resolved`, `dismissed`). |
| **`reviews`** | Đánh giá & sao uy tín người bán | Ràng buộc `UNIQUE (reviewer_id, product_id)` (`unique_reviewer_product`) chống đánh giá trùng; cấm tự đánh giá chính mình (`reviewer_id != seller_id`). |
| **`saved_products`** | Tin đã lưu / yêu thích | Ràng buộc `UNIQUE (user_id, product_id)`. RLS chỉ cho phép chính chủ xem, thêm hoặc xóa tin đã lưu. |

---

## 3. Lưu trữ Tệp (`Supabase Storage`)

- **Bucket `product-images`** (chế độ **Public**):
  - Ảnh sản phẩm: `products/<user_id>_<timestamp>_<micro>.<ext>`
  - Ảnh gửi trong chat: `chat/<user_id>_<timestamp>.jpg`
  - Toàn bộ ảnh được nén trước qua `ImageCompressService` (cạnh tối đa `1200px`, chất lượng JPEG `80%`).

---

## 4. Triggers & Hàm Bảo mật / RPC

### Triggers tự động
1. **`trigger_update_seller_rating` (`handle_update_seller_rating`):** Khi có thao tác `INSERT`, `UPDATE` hoặc `DELETE` trên `reviews`, trigger tự động tính lại `AVG(rating)` (làm tròn 1 chữ số thập phân) và cập nhật cột `rating_avg` trong `profiles`.
2. **`on_auth_user_created` (`handle_new_user`):** Khi tạo tài khoản mới trong `auth.users`, tự động tạo bản ghi `profiles` với `role = 'student'` và cấp `is_verified = true` nếu email thuộc 1 trong 9 tên miền ĐH Huế.
3. **`trigger_prevent_profile_privilege_escalation` (`prevent_profile_privilege_escalation`):** Trigger `BEFORE UPDATE` trên `profiles` ngăn người dùng thường tự thay đổi các cột `role`, `is_banned`, `banned_reason`, `is_verified` hoặc tự đặt `verification_status` thành `approved`/`rejected` qua API (chỉ cho phép `postgres`, `service_role`, `supabase_admin` hoặc Admin hợp lệ).

### Hàm Helper & RPC
| Hàm | Quyền gọi | Mục đích |
| :--- | :--- | :--- |
| **`public.is_admin()`** | `authenticated`, `service_role` | Hàm `SECURITY DEFINER STABLE` kiểm tra `auth.uid()` có `role = 'admin'` hay không, giúp các RLS policy trên `profiles`, `products`, `reports` không bị lỗi đệ quy vô hạn. |
| **`public.get_admin_stats()`** | `authenticated`, `service_role` | Kiểm tra `is_admin()`, trả về JSON thống kê (`total_users`, `banned_users`, `total_products`, `active_products`, `sold_products`, `pending_reports`, `pending_verifications`, `university_stats`). |
| **`public.admin_ban_user(p_user_id, p_reason)`** | `authenticated`, `service_role` | Kiểm tra `is_admin()`, chặn tự khóa tài khoản `admin`, đặt `is_banned = TRUE` và lưu lý do. |
| **`public.admin_unban_user(p_user_id)`** | `authenticated`, `service_role` | Kiểm tra `is_admin()`, mở khóa tài khoản (`is_banned = FALSE`, xóa `banned_reason`). |
| **`public.admin_approve_student_verification(p_user_id)`** | `authenticated`, `service_role` | Kiểm tra `is_admin()`, bật `is_verified = TRUE` và đặt `verification_status = 'approved'`. |
| **`public.admin_reject_student_verification(p_user_id, p_reason)`** | `authenticated`, `service_role` | Kiểm tra `is_admin()`, đặt `is_verified = FALSE`, `verification_status = 'rejected'` và lưu `verification_note`. |

---

## 5. Hướng dẫn Khởi tạo hoặc Cập nhật Database trên Supabase

Chỉ cần chạy tối đa **2 tệp SQL** trong **Supabase Dashboard → SQL Editor → New query**:
1. Chạy toàn bộ nội dung tệp [`docs/database_schema.sql`](./database_schema.sql) (tạo bảng, RLS, triggers, RPC, Storage bucket `product-images` kèm policy, bật Realtime cho `messages` và tài khoản Admin). Có thể chạy lại trực tiếp trên DB cũ để cập nhật cấu trúc mà không mất dữ liệu.
2. *(Tùy chọn)* Chạy tiếp tệp [`docs/seed_data.sql`](./seed_data.sql) để có sẵn dữ liệu sinh viên, bài đăng, đánh giá và tin đã lưu mẫu.

Xem hướng dẫn từng bước tại **[`docs/setup_guide.md`](./setup_guide.md)**.

## Quyền riêng tư và kiểm tra trước triển khai

- Chỉ chủ hồ sơ và quản trị viên được đọc bảng profiles. Luồng tin đăng, đánh giá và chat dùng public_profiles, chỉ có tên, trường, avatar, điểm uy tín, dấu xác minh và lần hoạt động.
- Ảnh thẻ mới vào bucket riêng student-cards. Chỉ chủ hồ sơ và quản trị viên được tải ảnh bằng phiên đăng nhập; không lưu URL công khai. Ảnh từng tải vào product-images không tự chuyển sang chế độ riêng tư. Kiểm kê các ảnh cũ và xử lý qua Storage API hoặc yêu cầu người dùng gửi lại. Không sửa metadata Storage trực tiếp bằng SQL.
- Đăng nhập và đặt lại mật khẩu dùng email đã đăng ký. MSSV được lưu riêng trong hồ sơ. Nếu dữ liệu cũ trùng MSSV sau khi bỏ khoảng trắng/chuẩn hóa chữ hoa, kiểm tra và xử lý trước khi áp schema. Chỉ mục duy nhất có thể làm lần chạy dừng; không xóa hồ sơ tự động.
- Trên project Supabase dev, chạy database_schema.sql; phần kiểm tra cấu hình đã nằm trong tệp này. Chạy seed_data.sql riêng nếu cần tài khoản mẫu. Triển khai SQL tương thích trước khi mở bản Flutter mới; không dùng dữ liệu thật cho lần kiểm tra đầu tiên.
- Schema cấp quyền Data API tường minh theo từng bảng cho anon/authenticated; RLS kiểm soát dữ liệu. Không bật cơ chế cấp quyền tự động để bù cho schema.
