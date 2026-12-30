BEGIN;

DO $seed_check$
BEGIN
    IF pg_catalog.to_regclass('public.public_profiles') IS NULL OR
       pg_catalog.to_regprocedure('public.get_email_by_student_id(text)') IS NOT NULL THEN
        RAISE EXCEPTION 'Hãy chạy docs/database_schema.sql bản mới trước khi nạp dữ liệu mẫu.';
    END IF;
END;
$seed_check$;

-- ==============================================================================
-- CAMPUSTRADE - SEED DATA MẪU TOÀN DIỆN (ĐẠI HỌC KHOA HỌC HUẾ - HUSC)
-- Hệ thống Chợ Sinh viên, Trao đổi Giáo trình & Hỗ trợ Cứu trợ Campus - Đại học Huế
-- ==============================================================================
-- Mật khẩu chung cho tất cả các tài khoản thử nghiệm: MatKhau@123
-- Sinh viên đăng nhập bằng email đăng ký (chỉ dùng trên dev/test):
--   Email (VD: 23t1080051@husc.edu.vn)
--
-- Các loại bài viết (post_type):
--   - 'sell': Cần bán / Thanh lý
--   - 'buy': Cần mua / Cần tìm gấp
--   - 'giveaway': Tặng 0đ / Cho miễn phí
--   - 'sos': Cầu cứu / SOS Campus (Cứu trợ, mượn đồ thi, xe cộ khẩn cấp)
--   - 'lost_found': Tìm đồ thất lạc / Nhặt được đồ
-- ==============================================================================

-- 1. BẬT EXTENSION PGCRYPTO (HỖ TRỢ MÃ HÓA MẬT KHẨU AUTH)
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. TỰ ĐỘNG BỔ SUNG CỘT POST_TYPE & LAST_SEEN_AT NẾU CHƯA CÓ
ALTER TABLE public.products 
ADD COLUMN IF NOT EXISTS post_type TEXT NOT NULL DEFAULT 'sell' 
CHECK (post_type IN ('sell', 'buy', 'giveaway', 'sos', 'lost_found'));

CREATE INDEX IF NOT EXISTS idx_products_post_type ON public.products(post_type);

ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS last_seen_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW());

CREATE INDEX IF NOT EXISTS idx_profiles_last_seen ON public.profiles(last_seen_at);


-- ==============================================================================
-- 4. TẠO 8 TÀI KHOẢN SINH VIÊN HUSC TRONG AUTH.USERS
-- (Lưu ý: Dữ liệu Universities và Categories đã được nạp trong database_schema.sql; admin demo nằm ở cuối tệp này)
-- ==============================================================================
-- 1. 23T1080004 - Nguyễn Quốc Đạt (Có tích xanh)
-- 2. 23T1080051 - Nguyễn Đình Khánh Nguyên (Có tích xanh - Tài khoản chính "Tôi")
-- 3. 23T1080045 - Phùng Đặng Anh Minh (Có tích xanh)
-- 4. 23T1080089 - Nguyễn Anh Tuấn (Chưa tích xanh)
-- 5. 23T1080015 - Nguyễn Ngọc Huy Hoàng (Có tích xanh)
-- 6. 23T1080025 - Nguyễn Đình Nhật Huy (Chưa tích xanh)
-- 7. 23T1080088 - Trần Quang Trường (Chưa tích xanh)
-- 8. 23T1080076 - Ngô Ngọc Thu (Chưa tích xanh)

INSERT INTO auth.users (
    id,
    instance_id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    recovery_token,
    email_change,
    email_change_token_new
) VALUES
(
    'a0000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    '23t1080004@husc.edu.vn',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Nguyễn Quốc Đạt","student_id":"23T1080004","university":"Trường Đại học Khoa học","phone":"0905123401","is_verified":true}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
),
(
    'a0000000-0000-0000-0000-000000000002',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    '23t1080051@husc.edu.vn',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Nguyễn Đình Khánh Nguyên","student_id":"23T1080051","university":"Trường Đại học Khoa học","phone":"0905123402","is_verified":true}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
),
(
    'a0000000-0000-0000-0000-000000000003',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    '23t1080045@husc.edu.vn',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Phùng Đặng Anh Minh","student_id":"23T1080045","university":"Trường Đại học Khoa học","phone":"0905123403","is_verified":true}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
),
(
    'a0000000-0000-0000-0000-000000000004',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'anhtuan.23t1080089@gmail.com',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Nguyễn Anh Tuấn","student_id":"23T1080089","university":"Trường Đại học Khoa học","phone":"0905123404","is_verified":false}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
),
(
    'a0000000-0000-0000-0000-000000000005',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    '23t1080015@husc.edu.vn',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Nguyễn Ngọc Huy Hoàng","student_id":"23T1080015","university":"Trường Đại học Khoa học","phone":"0905123405","is_verified":true}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
),
(
    'a0000000-0000-0000-0000-000000000006',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'nhathuy.23t1080025@gmail.com',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Nguyễn Đình Nhật Huy","student_id":"23T1080025","university":"Trường Đại học Khoa học","phone":"0905123406","is_verified":false}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
),
(
    'a0000000-0000-0000-0000-000000000007',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'quangtruong.23t1080088@gmail.com',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Trần Quang Trường","student_id":"23T1080088","university":"Trường Đại học Khoa học","phone":"0905123407","is_verified":false}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
),
(
    'a0000000-0000-0000-0000-000000000008',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'ngocthu.23t1080076@gmail.com',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Ngô Ngọc Thu","student_id":"23T1080076","university":"Trường Đại học Khoa học","phone":"0905123408","is_verified":false}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
)
ON CONFLICT (id) DO UPDATE
SET email = EXCLUDED.email,
    encrypted_password = EXCLUDED.encrypted_password,
    raw_user_meta_data = EXCLUDED.raw_user_meta_data,
    email_change = '',
    email_change_token_new = '',
    updated_at = NOW();

-- ==============================================================================
-- 5. ĐỒNG BỘ AUTH.IDENTITIES CHO 8 SINH VIÊN
-- ==============================================================================
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'auth' AND tablename = 'identities') THEN
        INSERT INTO auth.identities (
            id,
            user_id,
            identity_data,
            provider,
            provider_id,
            last_sign_in_at,
            created_at,
            updated_at
        ) VALUES
        ('a0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', jsonb_build_object('sub', 'a0000000-0000-0000-0000-000000000001', 'email', '23t1080004@husc.edu.vn', 'email_verified', true, 'phone_verified', false), 'email', 'a0000000-0000-0000-0000-000000000001', NOW(), NOW(), NOW()),
        ('a0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000002', jsonb_build_object('sub', 'a0000000-0000-0000-0000-000000000002', 'email', '23t1080051@husc.edu.vn', 'email_verified', true, 'phone_verified', false), 'email', 'a0000000-0000-0000-0000-000000000002', NOW(), NOW(), NOW()),
        ('a0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000003', jsonb_build_object('sub', 'a0000000-0000-0000-0000-000000000003', 'email', '23t1080045@husc.edu.vn', 'email_verified', true, 'phone_verified', false), 'email', 'a0000000-0000-0000-0000-000000000003', NOW(), NOW(), NOW()),
        ('a0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000004', jsonb_build_object('sub', 'a0000000-0000-0000-0000-000000000004', 'email', 'anhtuan.23t1080089@gmail.com', 'email_verified', true, 'phone_verified', false), 'email', 'a0000000-0000-0000-0000-000000000004', NOW(), NOW(), NOW()),
        ('a0000000-0000-0000-0000-000000000005', 'a0000000-0000-0000-0000-000000000005', jsonb_build_object('sub', 'a0000000-0000-0000-0000-000000000005', 'email', '23t1080015@husc.edu.vn', 'email_verified', true, 'phone_verified', false), 'email', 'a0000000-0000-0000-0000-000000000005', NOW(), NOW(), NOW()),
        ('a0000000-0000-0000-0000-000000000006', 'a0000000-0000-0000-0000-000000000006', jsonb_build_object('sub', 'a0000000-0000-0000-0000-000000000006', 'email', 'nhathuy.23t1080025@gmail.com', 'email_verified', true, 'phone_verified', false), 'email', 'a0000000-0000-0000-0000-000000000006', NOW(), NOW(), NOW()),
        ('a0000000-0000-0000-0000-000000000007', 'a0000000-0000-0000-0000-000000000007', jsonb_build_object('sub', 'a0000000-0000-0000-0000-000000000007', 'email', 'quangtruong.23t1080088@gmail.com', 'email_verified', true, 'phone_verified', false), 'email', 'a0000000-0000-0000-0000-000000000007', NOW(), NOW(), NOW()),
        ('a0000000-0000-0000-0000-000000000008', 'a0000000-0000-0000-0000-000000000008', jsonb_build_object('sub', 'a0000000-0000-0000-0000-000000000008', 'email', 'ngocthu.23t1080076@gmail.com', 'email_verified', true, 'phone_verified', false), 'email', 'a0000000-0000-0000-0000-000000000008', NOW(), NOW(), NOW())
        ON CONFLICT (provider, provider_id) DO UPDATE
        SET identity_data = EXCLUDED.identity_data,
            updated_at = NOW();
    END IF;
END $$;

-- ==============================================================================
-- 6. CHÈN HỒ SƠ CHI TIẾT 8 SINH VIÊN VÀO PUBLIC.PROFILES
-- ==============================================================================
INSERT INTO public.profiles (
    id,
    full_name,
    student_id,
    university,
    avatar_url,
    phone,
    rating_avg,
    role,
    is_banned,
    is_verified,
    verification_status,
    verification_note,
    last_seen_at,
    created_at,
    updated_at
) VALUES
(
    'a0000000-0000-0000-0000-000000000001',
    'Nguyễn Quốc Đạt',
    '23T1080004',
    'Trường Đại học Khoa học',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
    '0905123401',
    4.8,
    'student',
    false,
    true,
    'approved',
    NULL,
    NOW() - INTERVAL '2 minutes',
    NOW(),
    NOW()
),
(
    'a0000000-0000-0000-0000-000000000002',
    'Nguyễn Đình Khánh Nguyên',
    '23T1080051',
    'Trường Đại học Khoa học',
    'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=400&q=80',
    '0905123402',
    5.0,
    'student',
    false,
    true,
    'approved',
    NULL,
    NOW(),
    NOW(),
    NOW()
),
(
    'a0000000-0000-0000-0000-000000000003',
    'Phùng Đặng Anh Minh',
    '23T1080045',
    'Trường Đại học Khoa học',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    '0905123403',
    4.9,
    'student',
    false,
    true,
    'approved',
    NULL,
    NOW() - INTERVAL '15 minutes',
    NOW(),
    NOW()
),
(
    'a0000000-0000-0000-0000-000000000004',
    'Nguyễn Anh Tuấn',
    '23T1080089',
    'Trường Đại học Khoa học',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    '0905123404',
    4.5,
    'student',
    false,
    false,
    'none',
    NULL,
    NOW() - INTERVAL '5 hours',
    NOW(),
    NOW()
),
(
    'a0000000-0000-0000-0000-000000000005',
    'Nguyễn Ngọc Huy Hoàng',
    '23T1080015',
    'Trường Đại học Khoa học',
    'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?auto=format&fit=crop&w=400&q=80',
    '0905123405',
    5.0,
    'student',
    false,
    true,
    'approved',
    NULL,
    NOW() - INTERVAL '45 minutes',
    NOW(),
    NOW()
),
(
    'a0000000-0000-0000-0000-000000000006',
    'Nguyễn Đình Nhật Huy',
    '23T1080025',
    'Trường Đại học Khoa học',
    'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=400&q=80',
    '0905123406',
    4.7,
    'student',
    false,
    false,
    'none',
    NULL,
    NOW() - INTERVAL '2 hours',
    NOW(),
    NOW()
),
(
    'a0000000-0000-0000-0000-000000000007',
    'Trần Quang Trường',
    '23T1080088',
    'Trường Đại học Khoa học',
    'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=400&q=80',
    '0905123407',
    4.6,
    'student',
    false,
    false,
    'none',
    NULL,
    NOW() - INTERVAL '1 day',
    NOW(),
    NOW()
),
(
    'a0000000-0000-0000-0000-000000000008',
    'Ngô Ngọc Thu',
    '23T1080076',
    'Trường Đại học Khoa học',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80',
    '0905123408',
    5.0,
    'student',
    false,
    false,
    'none',
    NULL,
    NOW() - INTERVAL '3 days',
    NOW(),
    NOW()
)
ON CONFLICT (id) DO UPDATE
SET full_name = EXCLUDED.full_name,
    student_id = EXCLUDED.student_id,
    university = EXCLUDED.university,
    avatar_url = EXCLUDED.avatar_url,
    phone = EXCLUDED.phone,
    rating_avg = EXCLUDED.rating_avg,
    is_verified = EXCLUDED.is_verified,
    verification_status = EXCLUDED.verification_status,
    verification_note = EXCLUDED.verification_note,
    last_seen_at = EXCLUDED.last_seen_at,
    updated_at = NOW();

-- ==============================================================================
-- 7. CHÈN 21 BÀI ĐĂNG MẪU ĐẦY ĐỦ CÁC LOẠI (SELL, BUY, GIVEAWAY, SOS, LOST_FOUND)
-- ==============================================================================
-- Tọa độ chuẩn HUSC: 77 Nguyễn Huệ, TP. Huế (Lat: 16.458920, Lng: 107.593630)

INSERT INTO public.products (
    id,
    seller_id,
    category_id,
    title,
    description,
    price,
    is_free,
    post_type,
    images,
    status,
    latitude,
    longitude,
    location_name,
    created_at,
    updated_at
) VALUES
-- 1. Sách & Giáo trình CNTT - BÁN (sell) - Nguyễn Đình Khánh Nguyên
(
    'b0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000002',
    2,
    'Giáo trình Cấu trúc dữ liệu & Giải thuật HUSC',
    'Giáo trình chính thức của Khoa Công nghệ Thông tin - Trường Đại học Khoa học Huế. Sách còn mới 95%, có note cẩn thận các dạng bài tập thi kết thúc học phần và code mẫu C++/Java. Nhận lấy trực tiếp tại Giảng đường D hoặc cổng 77 Nguyễn Huệ.',
    35000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1532012164546-f432f2e3777a?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458920,
    107.593630,
    'Cổng chính HUSC - 77 Nguyễn Huệ, TP. Huế',
    NOW() - INTERVAL '2 hours',
    NOW() - INTERVAL '2 hours'
),
-- 2. Combo Giáo trình Toán - BÁN (sell) - Nguyễn Quốc Đạt
(
    'b0000000-0000-0000-0000-000000000002',
    'a0000000-0000-0000-0000-000000000001',
    2,
    'Combo Giáo trình Toán rời rạc & Giải tích 1-2',
    'Bộ sách gối đầu giường cho tân sinh viên HUSC. Kèm theo tệp đề cương ôn tập giữa kỳ và cuối kỳ qua các năm. Không rách bìa, không vẽ bậy. Mình học xong kỳ trước pass A nên nhượng lại cho bạn nào cần.',
    50000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1543002588-bfa74002ed7e?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.459400,
    107.594200,
    'Căn tin Khu D - Đại học Khoa học Huế',
    NOW() - INTERVAL '4 hours',
    NOW() - INTERVAL '4 hours'
),
-- 3. CẦN MUA (buy) - Phùng Đặng Anh Minh
(
    'b0000000-0000-0000-0000-000000000003',
    'a0000000-0000-0000-0000-000000000003',
    2,
    '[CẦN MUA GẤP] Sách Lập trình di động Flutter & Dart',
    'Mình đang làm đồ án chuyên ngành phát triển ứng dụng di động nên cần tìm mua lại cuốn Sách Lập trình Flutter & Dart tiếng Việt. Bạn nào có sách không dùng nữa pass lại cho mình với nhé!',
    70000.00,
    false,
    'buy',
    ARRAY[
        'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458100,
    107.592100,
    'Cổng phụ đường Đống Đa - ĐH Khoa học',
    NOW() - INTERVAL '6 hours',
    NOW() - INTERVAL '6 hours'
),
-- 4. Giáo trình Đại số tuyến tính - BÁN (sell) - Nguyễn Ngọc Huy Hoàng
(
    'b0000000-0000-0000-0000-000000000004',
    'a0000000-0000-0000-0000-000000000005',
    2,
    'Giáo trình Đại số tuyến tính + Bài tập giải mẫu',
    'Sách nguyên vẹn, có bài giải chi tiết ma trận, định thức và không gian vector. Hỗ trợ ship tận phòng KTX Đống Đa hoặc giao tại Khoa Toán - Tin học.',
    30000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.456500,
    107.591200,
    'Ký túc xá Đống Đa - Đại học Huế',
    NOW() - INTERVAL '8 hours',
    NOW() - INTERVAL '8 hours'
),
-- 5. Màn hình máy tính Dell 24 inch - BÁN (sell) - Nguyễn Đình Khánh Nguyên
(
    'b0000000-0000-0000-0000-000000000005',
    'a0000000-0000-0000-0000-000000000002',
    3,
    'Màn hình Dell 24 inch IPS FHD (Dành cho SV lập trình/đồ họa)',
    'Màn hình phụ học code cực đã mắt, tấm nền IPS góc rộng không mỏi mắt, tần số quét 75Hz. Đầy đủ cổng HDMI, VGA và cáp nguồn zin. Bảo hành trách nhiệm 1 tháng cho các bạn sinh viên yên tâm dùng.',
    1450000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1547119957-637f8679db1e?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458920,
    107.593630,
    '77 Nguyễn Huệ, P. Phú Nhuận, TP. Huế',
    NOW() - INTERVAL '1 day',
    NOW() - INTERVAL '1 day'
),
-- 6. Máy tính Casio fx-580VN X - BÁN (sell) - Nguyễn Đình Nhật Huy
(
    'b0000000-0000-0000-0000-000000000006',
    'a0000000-0000-0000-0000-000000000006',
    3,
    'Máy tính bỏ túi Casio fx-580VN X chính hãng Bitex',
    'Máy tính chuyên dụng giải toán, hệ phương trình, ma trận 4x4. Tem chống giả Bitex đầy đủ, phím bấm nảy, màn hình hiển thị sắc nét không đứt nét. Đi kèm nắp trượt cứng bảo vệ.',
    380000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1587145820266-a5951ee6f620?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1611162617213-7d7a39e9b1d7?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.459400,
    107.594200,
    'Giảng đường B - Đại học Khoa học',
    NOW() - INTERVAL '1 day',
    NOW() - INTERVAL '1 day'
),
-- 7. Chuột không dây Logitech Silent M331 - BÁN (sell) - Nguyễn Anh Tuấn
(
    'b0000000-0000-0000-0000-000000000007',
    'a0000000-0000-0000-0000-000000000004',
    3,
    'Chuột không dây Logitech M331 Silent Plus (Êm ái cho thư viện)',
    'Chuột bấm không gây tiếng ồn, cực kỳ thích hợp khi ngồi học trong Thư viện Tổng hợp hoặc thư viện HUSC. Pin xài 1 năm chưa hết. Có sẵn đầu thu USB Receiver cắm là nhận.',
    160000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.463200,
    107.587900,
    'Thư viện Tổng hợp TT-Huế, Lê Lợi',
    NOW() - INTERVAL '1 day',
    NOW() - INTERVAL '1 day'
),
-- 8. Bàn phím cơ DareU EK87 - BÁN (sell) - Trần Quang Trường
(
    'b0000000-0000-0000-0000-000000000008',
    'a0000000-0000-0000-0000-000000000007',
    3,
    'Bàn phím cơ Tenkeyless DareU EK87 D-Switch Blue',
    'Bàn phím cơ nhỏ gọn mang đi lại tiện lợi, led đỏ nổi bật trong đêm. Mọi nút bấm đều hoạt động hoàn hảo, không liệt phím. Thích hợp cho bạn nào thích gõ văn bản hoặc lập trình.',
    250000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1587829741301-dc798b83add3?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1618384887929-16ec33fab9ef?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458100,
    107.592100,
    'Khu trọ sinh viên Đống Đa, TP. Huế',
    NOW() - INTERVAL '2 days',
    NOW() - INTERVAL '2 days'
),
-- 9. Nồi chiên không dầu Sunhouse 4.5L - BÁN (sell) - Ngô Ngọc Thu
(
    'b0000000-0000-0000-0000-000000000009',
    'a0000000-0000-0000-0000-000000000008',
    4,
    'Nồi chiên không dầu Sunhouse 4.5L (Dọn phòng trọ thanh lý)',
    'Nồi chiên còn mới tinh, chống dính tốt, hẹn giờ và điều chỉnh nhiệt độ hoạt động chuẩn xác. Nấu ăn nhanh gọn tiện lợi cho sinh viên ở trọ hoặc KTX. Tặng kèm kẹp gắp đồ ăn.',
    320000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1584992236310-6edddc08acff?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.456500,
    107.591200,
    'KTX Đống Đa - Phòng 304 Nhà A',
    NOW() - INTERVAL '2 days',
    NOW() - INTERVAL '2 days'
),
-- 10. Bàn học gỗ chân gấp mini - BÁN (sell) - Nguyễn Quốc Đạt
(
    'b0000000-0000-0000-0000-000000000010',
    'a0000000-0000-0000-0000-000000000001',
    4,
    'Bàn học gỗ chân gấp có khe để iPad / Điện thoại',
    'Mặt bàn gỗ MDF phủ Melamine chống trầy chống nước. Chân kim loại bọc đệm cao su chắc chắn, gấp gọn lại được khi không dùng giúp tiết kiệm diện tích phòng trọ.',
    65000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458920,
    107.593630,
    'Cổng 77 Nguyễn Huệ, TP. Huế',
    NOW() - INTERVAL '2 days',
    NOW() - INTERVAL '2 days'
),
-- 11. Quạt đứng Senko lỡ - BÁN (sell) - Phùng Đặng Anh Minh
(
    'b0000000-0000-0000-0000-000000000011',
    'a0000000-0000-0000-0000-000000000003',
    4,
    'Quạt đứng lỡ Senko 3 cánh (Gió mạnh, mô-tơ êm)',
    'Quạt hoạt động tốt, 3 cấp tốc độ gió mạnh xua tan mùa nóng xứ Huế. Tuốt năng quay đều không kêu lọc cọc. Dễ tháo lồng quạt để vệ sinh.',
    120000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1565151443833-29bf2ba5dd8d?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.459400,
    107.594200,
    'Khuôn viên Cây xanh HUSC',
    NOW() - INTERVAL '3 days',
    NOW() - INTERVAL '3 days'
),
-- 12. Ấm siêu tốc Inox Lock&Lock - BÁN (sell) - Nguyễn Ngọc Huy Hoàng
(
    'b0000000-0000-0000-0000-000000000012',
    'a0000000-0000-0000-0000-000000000005',
    4,
    'Ấm siêu tốc Lock&Lock Inox 304 dung tích 1.8L',
    'Đun nước sôi siêu nhanh trong 3 phút, tự động ngắt điện khi nước sôi an toàn tuyệt đối. Thân ấm bằng inox 304 sáng bóng không gỉ sét.',
    90000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.456500,
    107.591200,
    'KTX Đống Đa - Cổng bảo vệ',
    NOW() - INTERVAL '3 days',
    NOW() - INTERVAL '3 days'
),
-- 13. Áo khoác đồng phục HUSC - BÁN (sell) - Nguyễn Đình Khánh Nguyên
(
    'b0000000-0000-0000-0000-000000000013',
    'a0000000-0000-0000-0000-000000000002',
    5,
    'Áo khoác đồng phục thể dục HUSC size L (Mới 99%)',
    'Áo khoác gió đồng phục chính thức Trường Đại học Khoa học Huế, size L chuẩn form cho bạn từ 58-70kg. Mình mua dự phòng nhưng chưa mặc lần nào, vải dù dày dặn 2 lớp cản gió tốt mùa mưa Huế.',
    85000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1548883354-7622d03aca27?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458920,
    107.593630,
    'Sảnh Giảng đường A - HUSC 77 Nguyễn Huệ',
    NOW() - INTERVAL '3 days',
    NOW() - INTERVAL '3 days'
),
-- 14. Balo laptop Xiaomi Campus - BÁN (sell) - Nguyễn Đình Nhật Huy
(
    'b0000000-0000-0000-0000-000000000014',
    'a0000000-0000-0000-0000-000000000006',
    5,
    'Balo laptop Xiaomi City Campus chống trượt nước 15.6 inch',
    'Balo màu xám lông chuột lịch sự, có ngăn chống sốc chuyên dụng đựng laptop 15.6 inch và tập vở, quai đeo đệm êm ái trợ lực vai. Khóa kéo mượt mà.',
    140000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458100,
    107.592100,
    'Ngõ 11 Đống Đa, TP. Huế',
    NOW() - INTERVAL '4 days',
    NOW() - INTERVAL '4 days'
),
-- 15. Bộ thước kẻ kỹ thuật chuyên ngành - BÁN (sell) - Nguyễn Anh Tuấn
(
    'b0000000-0000-0000-0000-000000000015',
    'a0000000-0000-0000-0000-000000000004',
    5,
    'Bộ Compa & Thước kẻ kỹ thuật Kiến trúc/Xây dựng HUSC',
    'Đầy đủ thước chữ T, eke vuông, thước đo độ và compa kim loại. Phục vụ đắc lực cho sinh viên học môn Vẽ kỹ thuật và Đồ họa kỹ thuật cơ bản.',
    45000.00,
    false,
    'sell',
    ARRAY[
        'https://images.unsplash.com/photo-1581291518857-4e27b48ff24e?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.459400,
    107.594200,
    'Khoa Kiến trúc - ĐH Khoa học Huế',
    NOW() - INTERVAL '4 days',
    NOW() - INTERVAL '4 days'
),
-- 16. Tặng 0đ (giveaway) - Ngô Ngọc Thu
(
    'b0000000-0000-0000-0000-000000000016',
    'a0000000-0000-0000-0000-000000000008',
    6,
    '[TẶNG 0đ] Tập vở ghi chép môn Triết học & Tư tưởng HCM',
    'Mình đã hoàn thành môn Lý luận chính trị điểm A, xin tặng lại bộ vở ghi chép tay cực kỳ chi tiết, sơ đồ tư duy tóm tắt trọng tâm cho bạn nào chuẩn bị thi học kỳ.',
    0.00,
    true,
    'giveaway',
    ARRAY[
        'https://images.unsplash.com/photo-1544717305-2782549b5136?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.456500,
    107.591200,
    'KTX Đống Đa - Bàn trực tự quản',
    NOW() - INTERVAL '4 days',
    NOW() - INTERVAL '4 days'
),
-- 17. Tặng 0đ (giveaway) - Trần Quang Trường
(
    'b0000000-0000-0000-0000-000000000017',
    'a0000000-0000-0000-0000-000000000007',
    6,
    '[TẶNG 0đ] Kệ để giày dép nhựa 4 tầng cho bạn nào ở KTX',
    'Kệ nhựa tháo lắp dễ dàng, còn chắc chắn, đủ để 8 đôi giày dép. Tặng miễn phí cho tân sinh viên khó khăn hoặc bạn nào ở trọ gần HUSC cần dùng.',
    0.00,
    true,
    'giveaway',
    ARRAY[
        'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458100,
    107.592100,
    'Đầu ngõ Đống Đa, TP. Huế',
    NOW() - INTERVAL '5 days',
    NOW() - INTERVAL '5 days'
),
-- 18. Tặng 0đ (giveaway) - Nguyễn Đình Khánh Nguyên
(
    'b0000000-0000-0000-0000-000000000018',
    'a0000000-0000-0000-0000-000000000002',
    6,
    '[TẶNG 0đ] Bộ đề thi & Lời giải môn Xác suất Thống kê HUSC',
    'Tổng hợp hơn 10 bộ đề thi chính thức kèm lời giải chi tiết, công thức tóm tắt ngắn gọn. Tặng miễn phí bản in giấy cho các bạn sinh viên Đại học Khoa học Huế.',
    0.00,
    true,
    'giveaway',
    ARRAY[
        'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458920,
    107.593630,
    'Sân trường 77 Nguyễn Huệ, HUSC',
    NOW() - INTERVAL '5 days',
    NOW() - INTERVAL '5 days'
),
-- 19. CẦU CỨU / SOS (sos) - Nguyễn Quốc Đạt
(
    'b0000000-0000-0000-0000-000000000019',
    'a0000000-0000-0000-0000-000000000001',
    3,
    '[SOS KHẨN CẤP] Cần mượn máy tính Casio fx-580 gấp chiều nay thi Giảng đường B',
    'CỨU MÌNH VỚI! 13h30 chiều nay mình thi môn Xác suất Thống kê ở Giảng đường B mà sáng nay quên máy tính ở trọ. Bạn nào thi ca sáng xong hoặc không dùng cho mình mượn 2 tiếng, thi xong mình xin hậu tạ cốc trà sữa hoặc tiền thuê ạ!',
    0.00,
    true,
    'sos',
    ARRAY[
        'https://images.unsplash.com/photo-1587145820266-a5951ee6f620?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.459400,
    107.594200,
    'Giảng đường B - HUSC 77 Nguyễn Huệ',
    NOW() - INTERVAL '30 minutes',
    NOW() - INTERVAL '30 minutes'
),
-- 20. CẦU CỨU / SOS (sos) - Trần Quang Trường
(
    'b0000000-0000-0000-0000-000000000020',
    'a0000000-0000-0000-0000-000000000007',
    4,
    '[CỨU HỘ XE] Xe thủng lốp ngay Cổng phụ Đống Đa HUSC cần mượn bơm tay gấp',
    'Xe máy mình bị xì lốp non hơi ngay cổng phụ đường Đống Đa, bạn nào ở KTX hoặc phòng trọ gần đây có bơm tay mini cho mình mượn bơm tạm để chạy ra tiệm sửa xe đầu đường với ạ. Cảm ơn các bạn rất nhiều!',
    0.00,
    true,
    'sos',
    ARRAY[
        'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.458100,
    107.592100,
    'Cổng phụ đường Đống Đa - ĐH Khoa học Huế',
    NOW() - INTERVAL '45 minutes',
    NOW() - INTERVAL '45 minutes'
),
-- 21. TÌM ĐỒ THẤT LẠC (lost_found) - Ngô Ngọc Thu
(
    'b0000000-0000-0000-0000-000000000021',
    'a0000000-0000-0000-0000-000000000008',
    5,
    '[TÌM ĐỒ RƠI] Đánh rơi ví kèm Thẻ sinh viên MSV 23T1080076 tại Căn tin Khu D',
    'Trưa nay tầm 11h45 mình ăn trưa ở Căn tin Khu D HUSC có đánh rơi một ví vải màu nâu, bên trong có Thẻ sinh viên mang tên Ngô Ngọc Thu, vé xe tháng và thẻ căn cước. Bạn nào nhặt được cho mình xin chuộc lại và xin hậu tạ ạ!',
    0.00,
    true,
    'lost_found',
    ARRAY[
        'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=800&q=80'
    ],
    'available',
    16.459400,
    107.594200,
    'Căn tin Khu D - Đại học Khoa học Huế',
    NOW() - INTERVAL '1 hour',
    NOW() - INTERVAL '1 hour'
)
ON CONFLICT (id) DO UPDATE
SET title = EXCLUDED.title,
    description = EXCLUDED.description,
    price = EXCLUDED.price,
    is_free = EXCLUDED.is_free,
    post_type = EXCLUDED.post_type,
    images = EXCLUDED.images,
    status = EXCLUDED.status,
    latitude = EXCLUDED.latitude,
    longitude = EXCLUDED.longitude,
    location_name = EXCLUDED.location_name,
    updated_at = NOW();

-- ==============================================================================
-- 8. CHÈN ĐÁNH GIÁ MẪU (PUBLIC.REVIEWS) GIỮA CÁC BẠN SINH VIÊN
-- ==============================================================================
INSERT INTO public.reviews (
    id,
    seller_id,
    reviewer_id,
    product_id,
    rating,
    comment,
    created_at
) VALUES
-- Minh đánh giá tài khoản Nguyên (tôi)
(
    'c0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000002',
    'a0000000-0000-0000-0000-000000000003',
    'b0000000-0000-0000-0000-000000000001',
    5,
    'Giao dịch nhanh chóng tại căn tin HUSC, bạn Nguyên rất nhiệt tình, sách còn mới tinh và có nhiều note hay!',
    NOW() - INTERVAL '1 day'
),
-- Hoàng đánh giá tài khoản Nguyên (tôi)
(
    'c0000000-0000-0000-0000-000000000002',
    'a0000000-0000-0000-0000-000000000002',
    'a0000000-0000-0000-0000-000000000005',
    'b0000000-0000-0000-0000-000000000005',
    5,
    'Màn hình xài ngon lành, test trực tiếp tại phòng trọ rất yên tâm. 10 điểm cho sự uy tín của bạn Nguyên!',
    NOW() - INTERVAL '18 hours'
),
-- Đạt đánh giá Minh
(
    'c0000000-0000-0000-0000-000000000003',
    'a0000000-0000-0000-0000-000000000003',
    'a0000000-0000-0000-0000-000000000001',
    'b0000000-0000-0000-0000-000000000003',
    5,
    'Bạn Minh rất chu đáo, gửi thêm tài liệu ôn tập và hướng dẫn nhiệt tình.',
    NOW() - INTERVAL '2 days'
),
-- Nguyên (tôi) đánh giá Đạt
(
    'c0000000-0000-0000-0000-000000000004',
    'a0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000002',
    'b0000000-0000-0000-0000-000000000002',
    5,
    'Bộ sách Toán hữu ích, giao đúng hẹn ngay cổng 77 Nguyễn Huệ. Người bán thân thiện, nhiệt tình!',
    NOW() - INTERVAL '3 days'
),
-- Tuấn đánh giá Hoàng
(
    'c0000000-0000-0000-0000-000000000005',
    'a0000000-0000-0000-0000-000000000005',
    'a0000000-0000-0000-0000-000000000004',
    'b0000000-0000-0000-0000-000000000012',
    5,
    'Ấm siêu tốc đun nước nhanh, bạn Hoàng hướng dẫn test kỹ càng tại KTX Đống Đa. Rất hài lòng.',
    NOW() - INTERVAL '2 days'
),
-- Huy đánh giá Thu
(
    'c0000000-0000-0000-0000-000000000006',
    'a0000000-0000-0000-0000-000000000008',
    'a0000000-0000-0000-0000-000000000006',
    'b0000000-0000-0000-0000-000000000009',
    5,
    'Nồi chiên còn rất mới và sạch sẽ, chiên khoai tây giòn rụm. Cảm ơn bạn Thu nhiều nhé!',
    NOW() - INTERVAL '1 day'
)
ON CONFLICT (reviewer_id, product_id) DO UPDATE
SET rating = EXCLUDED.rating,
    comment = EXCLUDED.comment;

-- ==============================================================================
-- 9. CẬP NHẬT ĐIỂM RATING_AVG THỰC TẾ CHO CÁC PROFILES
-- ==============================================================================
UPDATE public.profiles p
SET rating_avg = ROUND((
    SELECT COALESCE(AVG(rating), 5.0)
    FROM public.reviews r
    WHERE r.seller_id = p.id
)::numeric, 1);

-- ==============================================================================
-- 10. CHÈN TIN ĐÃ LƯU MẪU (SAVED_PRODUCTS) CHO TÀI KHOẢN NGUYÊN (TÔI)
-- ==============================================================================
INSERT INTO public.saved_products (
    id,
    user_id,
    product_id,
    created_at
) VALUES
(
    'd0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000002',
    'b0000000-0000-0000-0000-000000000006',
    NOW() - INTERVAL '3 hours'
),
(
    'd0000000-0000-0000-0000-000000000002',
    'a0000000-0000-0000-0000-000000000002',
    'b0000000-0000-0000-0000-000000000007',
    NOW() - INTERVAL '2 hours'
),
(
    'd0000000-0000-0000-0000-000000000003',
    'a0000000-0000-0000-0000-000000000002',
    'b0000000-0000-0000-0000-000000000019',
    NOW() - INTERVAL '30 minutes'
)
ON CONFLICT (user_id, product_id) DO NOTHING;

-- ADMIN DEMO: chỉ dùng trên database thử nghiệm.
-- Đăng nhập bằng: ADMIN01 hoặc admin@hueuni.edu.vn
-- Mật khẩu: MatKhau@123
INSERT INTO auth.users (
    id,
    instance_id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    recovery_token,
    email_change,
    email_change_token_new
) VALUES (
    'a7b4b70f-9cd6-4b8b-8f7e-8698d3d26bf1',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'admin@hueuni.edu.vn',
    crypt('MatKhau@123', gen_salt('bf')),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Quản trị viên ĐH Huế","student_id":"ADMIN01","university":"Đại học Huế","role":"admin","is_verified":true}'::jsonb,
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
)
ON CONFLICT (id) DO UPDATE
SET email = EXCLUDED.email,
    raw_user_meta_data = EXCLUDED.raw_user_meta_data,
    email_change = '',
    email_change_token_new = '',
    updated_at = NOW();

-- Đồng bộ auth.identities cho Admin
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'auth' AND tablename = 'identities') THEN
        INSERT INTO auth.identities (
            id,
            user_id,
            identity_data,
            provider,
            provider_id,
            last_sign_in_at,
            created_at,
            updated_at
        ) VALUES (
            'a7b4b70f-9cd6-4b8b-8f7e-8698d3d26bf1',
            'a7b4b70f-9cd6-4b8b-8f7e-8698d3d26bf1',
            jsonb_build_object(
                'sub', 'a7b4b70f-9cd6-4b8b-8f7e-8698d3d26bf1',
                'email', 'admin@hueuni.edu.vn',
                'full_name', 'Quản trị viên ĐH Huế',
                'student_id', 'ADMIN01',
                'university', 'Đại học Huế',
                'email_verified', true,
                'phone_verified', false
            ),
            'email',
            'a7b4b70f-9cd6-4b8b-8f7e-8698d3d26bf1',
            NOW(),
            NOW(),
            NOW()
        )
        ON CONFLICT (provider, provider_id) DO UPDATE
        SET identity_data = EXCLUDED.identity_data,
            updated_at = NOW();
    END IF;
END $$;

-- Tạo hoặc cập nhật hồ sơ Admin trong public.profiles
INSERT INTO public.profiles (
    id,
    full_name,
    student_id,
    university,
    avatar_url,
    phone,
    rating_avg,
    role,
    is_banned,
    is_verified,
    verification_status,
    last_seen_at,
    created_at,
    updated_at
) VALUES (
    'a7b4b70f-9cd6-4b8b-8f7e-8698d3d26bf1',
    'Quản trị viên ĐH Huế',
    'ADMIN01',
    'Đại học Huế',
    'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=400&q=80',
    '0905999999',
    5.0,
    'admin',
    false,
    true,
    'approved',
    NOW(),
    NOW(),
    NOW()
)
ON CONFLICT (id) DO UPDATE
SET full_name = EXCLUDED.full_name,
    student_id = EXCLUDED.student_id,
    university = EXCLUDED.university,
    avatar_url = EXCLUDED.avatar_url,
    phone = EXCLUDED.phone,
    rating_avg = EXCLUDED.rating_avg,
    role = EXCLUDED.role,
    is_verified = EXCLUDED.is_verified,
    verification_status = EXCLUDED.verification_status,
    last_seen_at = EXCLUDED.last_seen_at,
    updated_at = NOW();
COMMIT;
