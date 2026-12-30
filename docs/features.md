# 📋 Đặc tả Chi tiết Các Phân hệ Tính năng

Tài liệu này mô tả đầy đủ hành vi, luồng xử lý và tệp mã nguồn của 8 phân hệ chính trong **CampusTrade**.

---

## 1. Xác thực & Huy hiệu Sinh viên ĐH Huế (`features/auth`, `features/profile`)

### Danh sách trường trực thuộc ĐH Huế (`HueUniversity`)
Hỗ trợ đầy đủ **13 trường/khoa/phân hiệu** thuộc Đại học Huế và kiểm tra tên miền email hợp lệ qua `HueUniversity.isValidHueEmail(email)`:
- `husc.edu.vn` (ĐH Khoa học), `hce.edu.vn` (ĐH Kinh tế), `huflis.edu.vn` (ĐH Ngoại ngữ), `huaf.edu.vn` (ĐH Nông Lâm), `dhsphue.edu.vn` (ĐH Sư phạm), `hul.edu.vn` (ĐH Luật), `huemed-univ.edu.vn` (ĐH Y - Dược), `huht.edu.vn` (Trường Du lịch), `hueuni.edu.vn` (ĐH Nghệ thuật, Khoa KT&CN, Khoa Quốc tế, Khoa GDTC, Phân hiệu Quảng Trị).

### Huy hiệu Tích xanh "Đã xác thực SV Đại học Huế"
- **Tự động cấp tích xanh:** Nếu sinh viên đăng ký bằng email có tên miền thuộc 13 trường ĐH Huế (`@*.edu.vn` hoặc `@hueuni.edu.vn`), hệ thống tự động kích hoạt cờ `is_verified = true` và `verification_status = 'approved'`.
- **Xác thực qua Thẻ sinh viên (Chờ Admin duyệt):** Sinh viên chưa có tích xanh (ví dụ tài khoản dùng Gmail) vào **Cài đặt tài khoản** tải ảnh thẻ sinh viên; hệ thống lưu đường dẫn nội bộ trong `student_card_url` (bucket riêng `student-cards`) với trạng thái `verification_status = 'pending'`. Quản trị viên kiểm tra ảnh thẻ trong tab **Duyệt thẻ SV** của `AdminPortalScreen` để **Duyệt tích xanh** hoặc **Từ chối** kèm lý do.
- **Hiển thị trực quan:** Huy hiệu tích xanh `[✓ Đã xác thực SV Huế]` xuất hiện trên danh thiếp người bán (`ProductCard`), chi tiết bài đăng (`ProductDetailScreen`), đầu khung chat (`ChatDetailScreen`) và trang cá nhân (`_ProfileView`).

---

## 2. Trang chủ & Bộ lọc Nâng cao (`features/home`, `features/product`)

- **Thanh tìm kiếm:** Sử dụng `ValueListenableBuilder<TextEditingValue>` với nút xóa nhanh và tìm kiếm tức thì.
- **Nút "Bộ lọc nâng cao" (`ProductFilterSheet`):**
  - **Lọc theo Trường thành viên:** Chọn bất kỳ trường nào trong 13 trường ĐH Huế (ưu tiên tìm giáo trình ngay tại campus của mình).
  - **Lọc theo Khoảng giá:** *Tất cả*, *Tặng 0đ*, *Dưới 50k*, *50k - 200k*, *Trên 200k*.
  - **Sắp xếp:** *Mới nhất*, *Giá tăng dần*, *Giá giảm dần*.
- **Hàng chip bộ lọc đang bật:** Cho phép xem nhanh các điều kiện lọc và bấm xóa nhanh từng bộ lọc hoặc nút *Xóa tất cả*.
- **5 loại tin đăng (`post_type`):**
  - `sell`: Cần bán / Thanh lý
  - `buy`: Cần mua / Cần tìm gấp
  - `giveaway`: Tặng 0đ / Cho miễn phí
  - `sos`: Cầu cứu / SOS Campus (mượn máy tính thi, bơm xe, hỗ trợ khẩn cấp)
  - `lost_found`: Tìm đồ thất lạc / Nhặt được đồ
- **Lưới sản phẩm thích ứng:** Hiển thị số cột tùy theo kích thước màn hình (Mobile: 2 cột, Tablet: 3 cột, Web Desktop: 4–5 cột).

---

## 3. Tối ưu Nén ảnh trước khi Tải lên (`ImageCompressService`)

- **Vấn đề giải quyết:** Sinh viên chụp ảnh sách/phụ kiện từ camera điện thoại hiện đại thường có kích thước 4MB - 10MB/ảnh, gây nghẽn mạng 4G/Wifi KTX và cạn kiệt gói miễn phí của Supabase Storage.
- **Cơ chế nén tự động:**
  - Tự động nén về kích thước cạnh tối đa **1200px**, chất lượng JPEG **80%**.
  - Dung lượng giảm từ **5-10MB xuống chỉ còn ~200KB - 300KB** (tiết kiệm 85-90% dung lượng lưu trữ và băng thông).
  - Áp dụng xuyên suốt khi Đăng bài mới (`PostProductScreen`), gửi ảnh trong Chat (`ChatDetailScreen`) và tải ảnh thẻ SV (`AccountSettingsScreen`).
  - Tích hợp cơ chế fallback an toàn: nếu môi trường không hỗ trợ native plugin, hệ thống trả về bytes gốc mà không gây gián đoạn ứng dụng.

---

## 4. Quản lý Trạng thái Bài đăng 1-chạm (`MyProductsScreen`)

Chuyển đổi trạng thái linh hoạt 1-chạm qua menu tiện lợi:
1. 🟢 **Còn hàng (`available`):** Tin đăng hiển thị bình thường trên Chợ sinh viên.
2. 🟡 **Đang giữ chỗ (`reserved`):** Gắn nhãn màu vàng cam khi đã có bạn học hẹn đến xem/lấy đồ.
3. 🔴 **Đã bán (`sold`):** Gắn nhãn màu xám/đen khi giao dịch thành công.
4. ⚪ **Tạm ẩn (`hidden`):** Ẩn tin khỏi trang chủ khi sinh viên bận thi cử hoặc về quê nghỉ lễ.

Giao diện chia 3 tab rõ ràng: *Đang bán & Giữ chỗ*, *Đã bán*, *Tạm ẩn*.

---

## 5. Đánh giá & Uy tín Người bán (`ReviewModel`, `reviews`)

- Khi người mua giao dịch với người bán, họ có thể bấm **Viết đánh giá** ngay tại trang `ProductDetailScreen`.
- Biểu mẫu trực quan cho phép chọn **1 - 5 sao** và để lại nhận xét về thái độ, thời gian giao hẹn, độ trung thực của sản phẩm.
- Ràng buộc `UNIQUE (reviewer_id, product_id)` (`unique_reviewer_product`) đảm bảo mỗi người dùng đánh giá 1 lần trên mỗi sản phẩm; nếu đánh giá lại hoặc lỗi kết nối, `ProductController.submitReview` sẽ báo lỗi tiếng Việt rõ ràng thay vì bỏ qua.
- Điểm uy tín `rating_avg` được trigger `trigger_update_seller_rating` trong PostgreSQL tự động tính lại và cập nhật vào `profiles` của người bán.
- Hiển thị danh sách nhận xét gần nhất để các sinh viên khác tham khảo trước khi giao dịch.

---

## 6. Nâng cấp Trải nghiệm Chat 1-1 (`features/chat`)

- **Gửi ảnh trực tiếp:** Cho phép chụp hoặc chọn ảnh tình trạng thực tế của món đồ (sách bị rách trang, quần áo bị sờn, tem máy tính...) gửi thẳng vào cuộc trò chuyện.
- **Thanh Icon / Emoji nhanh:** Hỗ trợ 8 biểu tượng cảm xúc thông dụng `[👍, ❤️, 😊, 🙏, 📦, 🤝, ❓, 📍]` giúp phản hồi nhanh không cần gõ phím.
- **Nút "Hẹn địa điểm giao dịch":** Gợi ý sẵn 8 điểm hẹn quen thuộc, an toàn và an ninh tốt trong khuôn viên Đại học Huế:
  1. *Căn tin ĐH Khoa học (HUSC) - 77 Nguyễn Huệ*
  2. *Thư viện ĐH Sư phạm - 34 Lê Lợi*
  3. *Cổng trường ĐH Ngoại ngữ - 57 Nguyễn Khoa Chiêm*
  4. *Giảng đường ĐH Kinh tế (HCE) - 99 Hồ Đắc Di*
  5. *Cổng Bệnh viện ĐH Y - Dược Huế - 41 & 51 Ngô Quyền*
  6. *Khu ký túc xá ĐH Nông Lâm - 102 Phùng Hưng*
  7. *Nhà thi đấu Khoa GDTC ĐH Huế*
  8. *Cầu Tràng Tiền (Bờ Nam - Đường Lê Lợi)*
  Bấm chọn một địa điểm sẽ tự động tạo một thẻ hẹn giao dịch nổi bật trong bong bóng chat.

---

## 7. Cổng Quản trị viên (`AdminPortalScreen`)

Dành riêng cho tài khoản có `role == 'admin'`:
- **Tab 1 — Thống kê:** Tổng người dùng, tài khoản bị khóa, tổng bài đăng, bài đang bán/đã bán, báo cáo chờ xử lý và bảng thống kê sinh viên theo từng trường.
- **Tab 2 — Duyệt thẻ SV:** Danh sách sinh viên đã gửi ảnh thẻ chờ xác minh (`verification_status = 'pending'`), hỗ trợ phóng to ảnh thẻ (`InteractiveViewer`), đối chiếu MSSV/Trường và bấm **Duyệt tích xanh** hoặc **Từ chối** kèm lý do.
- **Tab 3 — Báo cáo vi phạm:** Xem danh sách báo cáo gian lận thi cử, bán hàng cấm hoặc quấy rối; cho phép *Bỏ qua*, *Gỡ bài* hoặc *Khóa SV* trực tiếp.
- **Tab 4 — Quản lý SV:** Lọc người dùng theo từ khóa và trạng thái khóa; thực hiện *Khóa / Mở khóa* tài khoản tức thì qua RPC.

---

## 8. Chuẩn hóa Thông báo Lỗi Tiếng Việt (`ErrorFormatter`)

Lớp [`error_formatter.dart`](../lib/core/utils/error_formatter.dart) bắt toàn bộ `AuthException`, `PostgrestException`, `StorageException`, `SocketException` và thông báo ngoại ngữ:
- Chuyển đổi các lỗi phổ biến (sai tài khoản/mật khẩu, mất mạng, trùng email/MSSV, rate limit, OTP hết hạn/sai, mật khẩu yếu, vi phạm RLS/khóa ngoại, lỗi upload ảnh) sang thông điệp tiếng Việt thân thiện.
- Giữ nguyên các thông báo tiếng Việt sạch do ứng dụng tự định nghĩa.
- Với các lỗi kỹ thuật lạ, luôn hiển thị thông điệp an toàn: *"Hệ thống đang gặp sự cố tạm thời, vui lòng thử lại sau ít phút!"*.

---

## 9. Hệ thống Vị trí Campus & Đặt lịch hẹn Giờ Giao dịch (`LocationService`, `features/chat`, `features/product`)

- **Định vị & Cấp quyền vị trí thân thiện:**
  - `LocationService` bọc gói `geolocator`: kiểm tra GPS bật/tắt và hỏi xin quyền định vị với thông báo giải thích rõ ràng.
  - Tích hợp Riverpod `userLocationProvider` (`NotifierProvider<UserLocationNotifier, Position?>`) lưu trữ tọa độ người dùng tức thì.
- **Tính khoảng cách thực tế:**
  - Tự động đo khoảng cách từ vị trí người dùng đến vị trí người bán (hoặc campus bài đăng) và hiển thị định dạng chuẩn: *"Gần bạn (< 100m)"*, *"Cách 450m"*, *"Cách 2.3 km"* ngay trên `ProductCard` và `ProductDetailScreen`.
- **Bộ lọc & Sắp xếp "Gần tôi nhất":**
  - Trong bộ lọc sản phẩm (`ProductFilterSheet`), sinh viên bấm chọn "Gần tôi nhất" để tự động kích hoạt cấp quyền vị trí và sắp xếp danh sách theo cự ly gần nhất.
- **Tọa độ 12 Cơ sở & KTX ĐH Huế tích hợp sẵn:**
  - Khi đăng bài mới (`PostProductScreen`), sinh viên có thể bấm chọn nhanh 1 trong 12 cơ sở ĐH Huế (ĐH Khoa học, ĐH Sư phạm, ĐH Ngoại ngữ, KTX Trường Bia, KTX Đống Đa...) để hệ thống tự điền tọa độ GPS chuẩn xác mà không cần bắt buộc phải bật GPS tại chỗ.
- **Chỉ đường bằng Google Maps:**
  - Sử dụng `url_launcher` mở trực tiếp app Google Maps hoặc bản đồ trình duyệt dẫn đường bằng tọa độ/địa chỉ chính xác với 1 chạm từ trang chi tiết sản phẩm.
- **Đặt lịch hẹn giờ & Điểm hẹn trực tiếp trong Chat:**
  - Trong khung Chat 1-1 (`ChatDetailScreen`), nút **Hẹn giờ & Điểm gặp** mở modal cho phép:
    1. Chọn giờ hẹn nhanh (*Sau 15 phút*, *Sau 30 phút*, *11:30 trưa nay*, *17:00 chiều nay* hoặc tùy chọn giờ linh hoạt).
    2. Chọn điểm hẹn (12 cơ sở ĐH Huế quen thuộc hoặc vị trí GPS hiện tại).
  - Tin nhắn gửi đi hiển thị dạng thẻ **"LỊCH HẸN GIAO DỊCH"** với icon lịch, giờ hẹn, điểm hẹn và nút **Mở chỉ đường trên Google Maps** dẫn thẳng đến tọa độ hẹn.

---

## 10. Quản lý Tin đã lưu & Nút Lưu nhanh 1-chạm (`saved_products`, `SavedProductIdsNotifier`, `ProductCard`)

- **Bảng Cơ sở dữ liệu chuẩn `saved_products`:**
  - Khóa ngoại `user_id REFERENCES profiles(id) ON DELETE CASCADE` và `product_id REFERENCES products(id) ON DELETE CASCADE`.
  - Tự động dọn sạch danh sách quan tâm khi sản phẩm bị xóa mà không để lại dữ liệu mồ côi.
  - Bảo vệ đa tầng bằng RLS (Row Level Security), chỉ chủ sở hữu tài khoản mới có quyền xem, thêm hoặc xóa tin lưu của mình.
- **Nút Lưu nhanh 1-chạm (Bookmark) ngay trên ảnh thẻ bài đăng (`ProductCard`):**
  - Đặt nút icon tròn nổi ở góc dưới ảnh sản phẩm với nền trắng mờ và đổ bóng tinh tế.
  - Sinh viên lướt tin ngoài Trang chủ có thể bấm lưu/bỏ lưu ngay lập tức chỉ với 1 chạm mà không cần phải mở từng bài vào xem chi tiết.
- **Phản hồi tức thì (Optimistic UI Update) & Đồng bộ chuẩn DB:**
  - `SavedProductIdsNotifier` (`NotifierProvider<SavedProductIdsNotifier, List<String>>`) lấy bảng `saved_products` làm nguồn dữ liệu chuẩn khi khởi tạo phiên đăng nhập.
  - Khi người dùng bấm lưu/bỏ lưu, `state` cập nhật tức thì trong giao diện rồi đồng bộ xuống `saved_products`; nếu thao tác thất bại (lỗi mạng/RLS), `state` tự động hoàn nguyên (`rollback`) và thông báo lỗi cho người dùng.
- **Màn hình "Tin đã lưu" (`SavedProductsScreen`):**
  - Tự động phản ứng với các thay đổi của `savedProductIdsProvider`, khi bỏ lưu bài nào thì bài đó lập tức biến mất khỏi danh sách quan tâm.
  - Có nút kéo xuống để làm mới (`RefreshIndicator`) và giao diện trạng thái trống thân thiện.

---

## 11. Chế độ Tối Deep Navy Chuẩn UI/UX (`.agents/skills/ui-ux`, `AppColorsDark`, `ThemeController`, `AppTheme`)

- **Gu màu Dark Mode Deep Navy (Luật M21, M23 & `tokens.css`):**
  - **Nền trang tối nhất (`#070913`):** Sâu thẳm, dịu mắt cho sinh viên lướt chợ ban đêm trong KTX, không bị gắt như màu đen tuyền `#000000`.
  - **Bề mặt Card sáng dần (`#111625`):** Tuân thủ luật M21, card sáng hơn nền trang một bậc (~1.08:1) kết hợp viền mờ `rgba(160, 180, 220, 0.12)`.
  - **Lớp nổi Overlay / Dialog (`#192033`):** Sáng hơn card theo thứ bậc bề mặt.
  - **Độ tương phản chữ:** Chữ chính trắng ánh xanh `#E9EDF5` (> 12:1), chữ phụ `#A2ACC3` (6.6:1 đạt chuẩn WCAG AA).
  - **Màu trạng thái theo luật M7:**
    - Cảnh báo / Hổ phách: `#FF8904` (Orange-400, không bị trôi sang vàng như Amber khi sáng lên).
    - Thành công / Ổn: `#00D492` (Emerald-400, 7.8:1).
    - Lỗi / Nguy hiểm: `#FF6467` (Red-400, 6.5:1).
- **Hỗ trợ 3 Chế độ Giao diện:**
  - ☀️ **Sáng (Light Mode):** Hairline Flat thanh lịch, hiện đại.
  - 🌙 **Tối (Dark Mode):** Deep Navy sang trọng, tiết kiệm pin màn hình OLED/AMOLED.
  - ⚙️ **Theo hệ thống (System):** Tự động chuyển đổi theo cài đặt của điện thoại hoặc máy tính.
- **Lưu trữ Cài đặt Bền bỉ (`ThemeController` + `SharedPreferences`):**
  - Chế độ giao diện được lưu vào bộ nhớ máy, khởi động lại app không bị mất.
- **Tiện ích Chuyển đổi 1-Chạm:**
  - Nút icon Mặt trời / Mặt trăng trên thanh AppBar của Trang chủ và Hồ sơ cá nhân.
  - Hộp thoại chọn chế độ trong tab Hồ sơ cá nhân.

---

## 12. Trạng thái Trực tuyến (`last_seen_at` & Heartbeat)

- **Cập nhật tự động:** Khi mở ứng dụng (`HomeScreen.initState`), quay lại ứng dụng (`AppLifecycleState.resumed`) hoặc tải hồ sơ (`currentProfileProvider`), hệ thống cập nhật cột `profiles.last_seen_at`.
- **Hiển thị trực quan (`Formatters.isOnline`, `Formatters.formatOnlineStatus`):**
  - Hoạt động trong vòng **5 phút** gần nhất hiển thị chấm xanh và nhãn *"Đang hoạt động"*.
  - Sau 5 phút hiển thị thời gian tương đối (*"Hoạt động X phút/giờ/ngày trước"*) tại danh sách chat, màn hình chat chi tiết và chi tiết sản phẩm.



