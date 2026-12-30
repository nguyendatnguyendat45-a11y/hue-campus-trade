BEGIN;

-- ==============================================================================
-- CAMPUSTRADE - TOÀN BỘ SCRIPT DATABASE SCHEMA & POLICIES (SUPABASE POSTGRESQL)
-- Hệ thống Chợ sinh viên & Trao đổi Giáo trình - Đại học Huế
-- ==============================================================================

-- 1. BẬT TIỆN ÍCH EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 2. BẢNG TRƯỜNG ĐẠI HỌC (UNIVERSITIES)
CREATE TABLE IF NOT EXISTS public.universities (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    code TEXT NOT NULL UNIQUE,
    email_domain TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 3. BẢNG DANH MỤC SẢN PHẨM (CATEGORIES)
CREATE TABLE IF NOT EXISTS public.categories (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    icon TEXT,
    icon_name TEXT,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 4. BẢNG HỒ SƠ SINH VIÊN (PROFILES)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    student_id TEXT,
    university TEXT NOT NULL DEFAULT '',
    avatar_url TEXT,
    phone TEXT,
    rating_avg NUMERIC(3, 2) DEFAULT 5.00 NOT NULL,
    role TEXT NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'admin')),
    is_banned BOOLEAN NOT NULL DEFAULT FALSE,
    banned_reason TEXT,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    verification_status TEXT NOT NULL DEFAULT 'none' CHECK (verification_status IN ('none', 'pending', 'approved', 'rejected')),
    verification_note TEXT,
    student_card_url TEXT,
    last_seen_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 5. BẢNG BÀI ĐĂNG SẢN PHẨM (PRODUCTS)
CREATE TABLE IF NOT EXISTS public.products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    seller_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    category_id INT NOT NULL REFERENCES public.categories(id) ON DELETE RESTRICT,
    title TEXT NOT NULL,
    description TEXT,
    price NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    is_free BOOLEAN NOT NULL DEFAULT FALSE,
    post_type TEXT NOT NULL DEFAULT 'sell' CHECK (post_type IN ('sell', 'buy', 'giveaway', 'sos', 'lost_found')),
    images TEXT[] NOT NULL DEFAULT '{}',
    status TEXT NOT NULL DEFAULT 'available' CHECK (status IN ('available', 'reserved', 'sold', 'hidden')),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    location_name TEXT,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 6. BẢNG PHÒNG CHAT (CHAT_ROOMS)
CREATE TABLE IF NOT EXISTS public.chat_rooms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
    buyer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    seller_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    CONSTRAINT unique_room_per_buyer_product UNIQUE (product_id, buyer_id)
);

-- 7. BẢNG TIN NHẮN (MESSAGES)
CREATE TABLE IF NOT EXISTS public.messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    room_id UUID NOT NULL REFERENCES public.chat_rooms(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 8. BẢNG BÁO CÁO VI PHẠM (REPORTS)
CREATE TABLE IF NOT EXISTS public.reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID REFERENCES public.products(id) ON DELETE SET NULL,
    reporter_id UUID,
    reason TEXT NOT NULL,
    details TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'resolved', 'dismissed')),
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    resolved_at TIMESTAMPTZ,
    CONSTRAINT reports_reporter_profile_fkey FOREIGN KEY (reporter_id) REFERENCES public.profiles(id) ON DELETE SET NULL
);

-- 9. BẢNG ĐÁNH GIÁ NGƯỜI BÁN (REVIEWS)
CREATE TABLE IF NOT EXISTS public.reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    seller_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    reviewer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    product_id UUID REFERENCES public.products(id) ON DELETE SET NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    CONSTRAINT unique_reviewer_product UNIQUE (reviewer_id, product_id)
);

-- 10. BẢNG TIN ĐÃ LƯU / YÊU THÍCH (SAVED_PRODUCTS)
CREATE TABLE IF NOT EXISTS public.saved_products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    CONSTRAINT unique_user_saved_product UNIQUE (user_id, product_id)
);

-- ==============================================================================
-- ĐẢM BẢO CÁC CỘT & KHÓA NGOẠI BỔ SUNG TỒN TẠI KHI CHẠY LẠI TRÊN DB CŨ
-- ==============================================================================
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS verification_status TEXT NOT NULL DEFAULT 'none';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.profiles'::regclass
          AND conname = 'profiles_verification_status_check'
    ) THEN
        ALTER TABLE public.profiles
        ADD CONSTRAINT profiles_verification_status_check
        CHECK (verification_status IN ('none', 'pending', 'approved', 'rejected'));
    END IF;
END $$;

ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS verification_note TEXT;

ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS last_seen_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL;

ALTER TABLE public.products
ADD COLUMN IF NOT EXISTS post_type TEXT NOT NULL DEFAULT 'sell';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.reports'::regclass
          AND conname = 'reports_reporter_profile_fkey'
    ) THEN
        ALTER TABLE public.reports
        ADD CONSTRAINT reports_reporter_profile_fkey
        FOREIGN KEY (reporter_id) REFERENCES public.profiles(id) ON DELETE SET NULL;
    END IF;
END $$;

-- ==============================================================================
-- INDEXES TĂNG TỐC ĐỘ TRUY VẤN
-- ==============================================================================
CREATE INDEX IF NOT EXISTS idx_profiles_last_seen ON public.profiles(last_seen_at);
CREATE INDEX IF NOT EXISTS idx_profiles_verification_status ON public.profiles(verification_status);
CREATE INDEX IF NOT EXISTS idx_products_category ON public.products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_post_type ON public.products(post_type);
CREATE INDEX IF NOT EXISTS idx_products_seller ON public.products(seller_id);
CREATE INDEX IF NOT EXISTS idx_products_status ON public.products(status);
CREATE INDEX IF NOT EXISTS idx_products_created ON public.products(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_chat_rooms_users ON public.chat_rooms(buyer_id, seller_id);
CREATE INDEX IF NOT EXISTS idx_messages_room ON public.messages(room_id, created_at ASC);
CREATE INDEX IF NOT EXISTS idx_reports_status ON public.reports(status);
CREATE INDEX IF NOT EXISTS idx_reviews_seller ON public.reviews(seller_id);
CREATE INDEX IF NOT EXISTS idx_saved_products_user ON public.saved_products(user_id);
CREATE INDEX IF NOT EXISTS idx_saved_products_product ON public.saved_products(product_id);

-- ==============================================================================
-- KÍCH HOẠT ROW LEVEL SECURITY (RLS)
-- ==============================================================================
ALTER TABLE public.universities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saved_products ENABLE ROW LEVEL SECURITY;

-- Hàm kiểm tra quyền Admin dùng SECURITY DEFINER để tránh đệ quy RLS trên bảng profiles
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = auth.uid() AND role = 'admin'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER STABLE SET search_path = public;

GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated, service_role;

-- 1. Policies cho Universities & Categories (Ai cũng đọc được)
DROP POLICY IF EXISTS "Public read universities" ON public.universities;
CREATE POLICY "Public read universities" ON public.universities FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public read categories" ON public.categories;
CREATE POLICY "Public read categories" ON public.categories FOR SELECT USING (true);

-- 2. Policies cho Profiles
DROP POLICY IF EXISTS "Public read profiles" ON public.profiles;
DROP POLICY IF EXISTS "Users read own profile" ON public.profiles;
CREATE POLICY "Users read own profile" ON public.profiles
FOR SELECT TO authenticated USING ((SELECT auth.uid()) = id);

-- Projection intentionally uses view-owner access; only these fields are public.
CREATE OR REPLACE VIEW public.public_profiles WITH (security_barrier = true) AS
SELECT id, full_name, university, avatar_url, rating_avg, is_verified, last_seen_at
FROM public.profiles;
REVOKE ALL ON TABLE public.public_profiles FROM PUBLIC, anon, authenticated;
GRANT SELECT ON TABLE public.public_profiles TO anon, authenticated, service_role;

-- Explicit PostgREST many-to-one relationships avoid ambiguous view FK inference.
CREATE OR REPLACE FUNCTION public.product_seller(item public.products)
RETURNS SETOF public.public_profiles ROWS 1
LANGUAGE sql STABLE SECURITY INVOKER AS $$
    SELECT p.* FROM public.public_profiles p WHERE p.id = item.seller_id
$$;
CREATE OR REPLACE FUNCTION public.review_author(item public.reviews)
RETURNS SETOF public.public_profiles ROWS 1
LANGUAGE sql STABLE SECURITY INVOKER AS $$
    SELECT p.* FROM public.public_profiles p WHERE p.id = item.reviewer_id
$$;
CREATE OR REPLACE FUNCTION public.chat_buyer(item public.chat_rooms)
RETURNS SETOF public.public_profiles ROWS 1
LANGUAGE sql STABLE SECURITY INVOKER AS $$
    SELECT p.* FROM public.public_profiles p WHERE p.id = item.buyer_id
$$;
CREATE OR REPLACE FUNCTION public.chat_seller(item public.chat_rooms)
RETURNS SETOF public.public_profiles ROWS 1
LANGUAGE sql STABLE SECURITY INVOKER AS $$
    SELECT p.* FROM public.public_profiles p WHERE p.id = item.seller_id
$$;
REVOKE ALL ON FUNCTION public.product_seller(public.products), public.review_author(public.reviews),
    public.chat_buyer(public.chat_rooms), public.chat_seller(public.chat_rooms) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.product_seller(public.products),
    public.review_author(public.reviews) TO anon, authenticated, service_role;
REVOKE EXECUTE ON FUNCTION public.chat_buyer(public.chat_rooms),
    public.chat_seller(public.chat_rooms) FROM anon;
GRANT EXECUTE ON FUNCTION public.chat_buyer(public.chat_rooms),
    public.chat_seller(public.chat_rooms) TO authenticated, service_role;

DROP POLICY IF EXISTS "Users insert own profile" ON public.profiles;
CREATE POLICY "Users insert own profile" ON public.profiles FOR INSERT WITH CHECK (
    auth.uid() = id
    AND role = 'student'
    AND is_banned = FALSE
    AND is_verified = FALSE
    AND verification_status = 'none'
    AND student_card_url IS NULL
);

DROP POLICY IF EXISTS "Users update own profile" ON public.profiles;
CREATE POLICY "Users update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

DROP POLICY IF EXISTS "Admin manage profiles" ON public.profiles;
CREATE POLICY "Admin manage profiles" ON public.profiles FOR ALL USING (
    public.is_admin()
);

-- 3. Policies cho Products
DROP POLICY IF EXISTS "Public read available products" ON public.products;
CREATE POLICY "Public read available products" ON public.products FOR SELECT USING (
    status != 'hidden' OR seller_id = (SELECT auth.uid()) OR (SELECT public.is_admin())
);

DROP POLICY IF EXISTS "Users create own products" ON public.products;
CREATE POLICY "Users create own products" ON public.products FOR INSERT WITH CHECK (
    auth.uid() = seller_id AND
    NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND is_banned = true)
);

DROP POLICY IF EXISTS "Users update own products" ON public.products;
CREATE POLICY "Users update own products" ON public.products FOR UPDATE USING (auth.uid() = seller_id);

DROP POLICY IF EXISTS "Users delete own products" ON public.products;
CREATE POLICY "Users delete own products" ON public.products FOR DELETE USING (auth.uid() = seller_id);

DROP POLICY IF EXISTS "Admin delete violating products" ON public.products;
CREATE POLICY "Admin delete violating products" ON public.products FOR DELETE USING (
    public.is_admin()
);

-- 4. Policies cho Chat Rooms
DROP POLICY IF EXISTS "Users access own chat rooms" ON public.chat_rooms;
CREATE POLICY "Users access own chat rooms" ON public.chat_rooms FOR SELECT USING (
    auth.uid() = buyer_id OR auth.uid() = seller_id
);

DROP POLICY IF EXISTS "Users create chat room" ON public.chat_rooms;
CREATE POLICY "Users create chat room" ON public.chat_rooms FOR INSERT WITH CHECK (
    auth.uid() = buyer_id
);

DROP POLICY IF EXISTS "Users update chat room" ON public.chat_rooms;
CREATE POLICY "Users update chat room" ON public.chat_rooms FOR UPDATE USING (
    auth.uid() = buyer_id OR auth.uid() = seller_id
);

-- 5. Policies cho Messages
DROP POLICY IF EXISTS "Users read messages in their rooms" ON public.messages;
CREATE POLICY "Users read messages in their rooms" ON public.messages FOR SELECT USING (
    EXISTS (
        SELECT 1 FROM public.chat_rooms
        WHERE id = room_id AND (buyer_id = auth.uid() OR seller_id = auth.uid())
    )
);

DROP POLICY IF EXISTS "Users send messages" ON public.messages;
CREATE POLICY "Users send messages" ON public.messages FOR INSERT WITH CHECK (
    auth.uid() = sender_id AND
    EXISTS (
        SELECT 1 FROM public.chat_rooms
        WHERE id = room_id AND (buyer_id = auth.uid() OR seller_id = auth.uid())
    )
);

-- 6. Policies cho Reports
DROP POLICY IF EXISTS "Users create reports" ON public.reports;
CREATE POLICY "Users create reports" ON public.reports FOR INSERT WITH CHECK (auth.uid() = reporter_id);

DROP POLICY IF EXISTS "Admin view and manage reports" ON public.reports;
CREATE POLICY "Admin view and manage reports" ON public.reports FOR ALL USING (
    public.is_admin()
);

-- 7. Policies cho Reviews
DROP POLICY IF EXISTS "Public read reviews" ON public.reviews;
CREATE POLICY "Public read reviews" ON public.reviews FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users insert reviews for others" ON public.reviews;
CREATE POLICY "Users insert reviews for others" ON public.reviews FOR INSERT WITH CHECK (
    auth.uid() = reviewer_id AND reviewer_id != seller_id
);

-- 8. Policies cho Saved Products (Tin đã lưu)
DROP POLICY IF EXISTS "Users read own saved products" ON public.saved_products;
CREATE POLICY "Users read own saved products" ON public.saved_products FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users insert own saved products" ON public.saved_products;
CREATE POLICY "Users insert own saved products" ON public.saved_products FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users delete own saved products" ON public.saved_products;
CREATE POLICY "Users delete own saved products" ON public.saved_products FOR DELETE USING (auth.uid() = user_id);

-- ==============================================================================
-- TRIGGERS & FUNCTIONS TỰ ĐỘNG
-- ==============================================================================

-- A. Tự động tính điểm rating_avg khi có đánh giá mới
CREATE OR REPLACE FUNCTION public.handle_update_seller_rating()
RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    old_seller uuid;
    new_seller uuid;
BEGIN
    IF TG_OP <> 'INSERT' THEN old_seller := OLD.seller_id; END IF;
    IF TG_OP <> 'DELETE' THEN new_seller := NEW.seller_id; END IF;

    -- Separate lock statement serializes concurrent changes for the same seller.
    PERFORM id FROM public.profiles
    WHERE id IN (old_seller, new_seller) ORDER BY id FOR NO KEY UPDATE;

    UPDATE public.profiles AS p
    SET rating_avg = COALESCE((
        SELECT round(avg(r.rating), 1)
        FROM public.reviews AS r WHERE r.seller_id = p.id
    ), 5.0)
    WHERE p.id IN (old_seller, new_seller);
    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trigger_update_seller_rating ON public.reviews;
CREATE TRIGGER trigger_update_seller_rating
AFTER INSERT OR UPDATE OR DELETE ON public.reviews
FOR EACH ROW EXECUTE FUNCTION public.handle_update_seller_rating();

-- B. Tự động tạo hồ sơ profile khi sinh viên đăng ký qua Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
    is_hue_email BOOLEAN := FALSE;
BEGIN
    -- Tự động cấp tích xanh nếu email có đuôi Đại học Huế
    IF NEW.email ~* '@(husc|hce|huflis|huaf|dhsphue|hul|huemed-univ|huht|hueuni)\.edu\.vn$' THEN
        is_hue_email := TRUE;
    END IF;

    INSERT INTO public.profiles (
        id,
        full_name,
        student_id,
        university,
        phone,
        is_verified,
        verification_status,
        role
    )
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'full_name', 'Sinh viên'),
        NULLIF(UPPER(TRIM(NEW.raw_user_meta_data->>'student_id')), ''),
        COALESCE(NEW.raw_user_meta_data->>'university', 'Đại học Huế'),
        NULLIF(TRIM(NEW.raw_user_meta_data->>'phone'), ''),
        is_hue_email,
        CASE WHEN is_hue_email THEN 'approved' ELSE 'none' END,
        'student'
    )
    ON CONFLICT (id) DO UPDATE
    SET student_id = COALESCE(EXCLUDED.student_id, public.profiles.student_id),
        phone = COALESCE(EXCLUDED.phone, public.profiles.phone),
        is_verified = is_hue_email,
        verification_status = CASE WHEN is_hue_email THEN 'approved' ELSE public.profiles.verification_status END;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- MSSV is private profile data. Use email for authentication and reset.
DROP FUNCTION IF EXISTS public.get_email_by_student_id(TEXT);
CREATE UNIQUE INDEX IF NOT EXISTS uq_profiles_student_id_normalized
ON public.profiles ((upper(btrim(student_id))))
WHERE nullif(btrim(student_id), '') IS NOT NULL;

-- Update the conversation timestamp atomically with message delivery.
CREATE OR REPLACE FUNCTION public.touch_chat_room_after_message()
RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    UPDATE public.chat_rooms
    SET updated_at = greatest(updated_at, statement_timestamp())
    WHERE id = NEW.room_id;
    RETURN NULL;
END;
$$;
REVOKE ALL ON FUNCTION public.touch_chat_room_after_message() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS trigger_touch_chat_room_after_message ON public.messages;
CREATE TRIGGER trigger_touch_chat_room_after_message
AFTER INSERT ON public.messages FOR EACH ROW
EXECUTE FUNCTION public.touch_chat_room_after_message();

-- D. Ngăn người dùng thường tự sửa role, is_banned, banned_reason, is_verified hoặc tự duyệt thẻ SV
CREATE OR REPLACE FUNCTION public.prevent_profile_privilege_escalation()
RETURNS TRIGGER AS $$
BEGIN
    IF current_user NOT IN ('postgres', 'service_role', 'supabase_admin')
       AND current_user <> pg_catalog.pg_get_userbyid((
           SELECT relowner FROM pg_catalog.pg_class
           WHERE oid = 'public.profiles'::regclass
       ))
       AND NOT public.is_admin() THEN
        IF NEW.student_card_url IS DISTINCT FROM OLD.student_card_url
           AND NEW.student_card_url IS NOT NULL
           AND NEW.student_card_url !~ (
               '^' || NEW.id::text || '/card_[0-9]+_[0-9a-f]{16}[.](jpg|png|webp)$'
           ) THEN
            RAISE EXCEPTION 'Đường dẫn ảnh thẻ sinh viên không hợp lệ';
        END IF;
        IF NEW.role IS DISTINCT FROM OLD.role
            OR NEW.rating_avg IS DISTINCT FROM OLD.rating_avg
            OR NEW.is_banned IS DISTINCT FROM OLD.is_banned
            OR NEW.banned_reason IS DISTINCT FROM OLD.banned_reason
            OR NEW.is_verified IS DISTINCT FROM OLD.is_verified
            OR (NEW.verification_status IS DISTINCT FROM OLD.verification_status AND NEW.verification_status <> 'pending')
            OR (NEW.verification_note IS DISTINCT FROM OLD.verification_note AND NOT (NEW.verification_status = 'pending' AND NEW.verification_note IS NULL)) THEN
            RAISE EXCEPTION 'Không có quyền thay đổi vai trò, trạng thái khóa hoặc trạng thái xác minh tài khoản!';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = public;

DROP TRIGGER IF EXISTS trigger_prevent_profile_privilege_escalation ON public.profiles;
CREATE TRIGGER trigger_prevent_profile_privilege_escalation
BEFORE UPDATE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.prevent_profile_privilege_escalation();

-- E. Các hàm RPC phục vụ Cổng Quản trị viên (Admin Portal)
DROP FUNCTION IF EXISTS public.get_admin_stats();
CREATE OR REPLACE FUNCTION public.get_admin_stats()
RETURNS JSONB AS $$
DECLARE
    v_result JSONB;
BEGIN
    IF NOT public.is_admin() THEN
        RAISE EXCEPTION 'Chỉ quản trị viên mới có quyền xem thống kê!';
    END IF;

    SELECT jsonb_build_object(
        'total_users', (SELECT COUNT(*) FROM public.profiles),
        'banned_users', (SELECT COUNT(*) FROM public.profiles WHERE is_banned = TRUE),
        'total_products', (SELECT COUNT(*) FROM public.products),
        'active_products', (SELECT COUNT(*) FROM public.products WHERE status = 'available'),
        'sold_products', (SELECT COUNT(*) FROM public.products WHERE status = 'sold'),
        'pending_reports', (SELECT COUNT(*) FROM public.reports WHERE status = 'pending'),
        'pending_verifications', (SELECT COUNT(*) FROM public.profiles WHERE verification_status = 'pending'),
        'university_stats', COALESCE((
            SELECT jsonb_agg(row_to_json(t))
            FROM (
                SELECT university, COUNT(*) AS count
                FROM public.profiles
                WHERE COALESCE(TRIM(university), '') <> ''
                GROUP BY university
                ORDER BY count DESC
            ) t
        ), '[]'::jsonb)
    ) INTO v_result;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP FUNCTION IF EXISTS public.admin_ban_user(UUID, TEXT);
CREATE OR REPLACE FUNCTION public.admin_ban_user(p_user_id UUID, p_reason TEXT)
RETURNS VOID AS $$
DECLARE
    v_target_role TEXT;
BEGIN
    IF NOT public.is_admin() THEN
        RAISE EXCEPTION 'Chỉ quản trị viên mới có quyền khóa tài khoản!';
    END IF;

    SELECT role INTO v_target_role FROM public.profiles WHERE id = p_user_id;
    IF v_target_role = 'admin' THEN
        RAISE EXCEPTION 'Không thể khóa tài khoản Quản trị viên!';
    END IF;

    UPDATE public.profiles
    SET is_banned = TRUE,
        banned_reason = COALESCE(NULLIF(TRIM(p_reason), ''), 'Vi phạm quy chế giao dịch Đại học Huế'),
        updated_at = NOW()
    WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP FUNCTION IF EXISTS public.admin_unban_user(UUID);
CREATE OR REPLACE FUNCTION public.admin_unban_user(p_user_id UUID)
RETURNS VOID AS $$
BEGIN
    IF NOT public.is_admin() THEN
        RAISE EXCEPTION 'Chỉ quản trị viên mới có quyền mở khóa tài khoản!';
    END IF;

    UPDATE public.profiles
    SET is_banned = FALSE,
        banned_reason = NULL,
        updated_at = NOW()
    WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP FUNCTION IF EXISTS public.admin_approve_student_verification(UUID);
CREATE OR REPLACE FUNCTION public.admin_approve_student_verification(p_user_id UUID)
RETURNS VOID AS $$
BEGIN
    IF NOT public.is_admin() THEN
        RAISE EXCEPTION 'Chỉ quản trị viên mới có quyền duyệt thẻ sinh viên!';
    END IF;

    UPDATE public.profiles
    SET is_verified = TRUE,
        verification_status = 'approved',
        verification_note = NULL,
        updated_at = NOW()
    WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP FUNCTION IF EXISTS public.admin_reject_student_verification(UUID, TEXT);
CREATE OR REPLACE FUNCTION public.admin_reject_student_verification(p_user_id UUID, p_reason TEXT)
RETURNS VOID AS $$
BEGIN
    IF NOT public.is_admin() THEN
        RAISE EXCEPTION 'Chỉ quản trị viên mới có quyền từ chối xác minh sinh viên!';
    END IF;

    UPDATE public.profiles
    SET is_verified = FALSE,
        verification_status = 'rejected',
        verification_note = COALESCE(NULLIF(TRIM(p_reason), ''), 'Ảnh thẻ sinh viên chưa rõ nét hoặc không hợp lệ'),
        updated_at = NOW()
    WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

GRANT EXECUTE ON FUNCTION public.get_admin_stats() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.admin_ban_user(UUID, TEXT) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.admin_unban_user(UUID) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.admin_approve_student_verification(UUID) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.admin_reject_student_verification(UUID, TEXT) TO authenticated, service_role;

-- ==============================================================================
-- F. STORAGE BUCKET (PRODUCT-IMAGES) & REALTIME (MESSAGES)
-- ==============================================================================
-- Private verification media. Never store or serve a public card URL.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('student-cards', 'student-cards', false, 10485760,
        ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO UPDATE SET public = false,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "Owner uploads student card" ON storage.objects;
CREATE POLICY "Owner uploads student card" ON storage.objects
FOR INSERT TO authenticated WITH CHECK (
    bucket_id = 'student-cards' AND name ~ (
        '^' || (SELECT auth.uid())::text || '/card_[0-9]+_[0-9a-f]{16}[.](jpg|png|webp)$'
    )
);
DROP POLICY IF EXISTS "Owner or admin reads student card" ON storage.objects;
CREATE POLICY "Owner or admin reads student card" ON storage.objects
FOR SELECT TO authenticated USING (
    bucket_id = 'student-cards' AND (
        split_part(name, '/', 1) = (SELECT auth.uid())::text OR (SELECT public.is_admin())
    )
);
DROP POLICY IF EXISTS "Owner removes unsubmitted student card" ON storage.objects;
CREATE POLICY "Owner removes unsubmitted student card" ON storage.objects
FOR DELETE TO authenticated USING (
    bucket_id = 'student-cards' AND split_part(name, '/', 1) = (SELECT auth.uid())::text
    AND NOT EXISTS (
        SELECT 1 FROM public.profiles AS profile
        WHERE profile.id = (SELECT auth.uid())
          AND profile.student_card_url = storage.objects.name
    )
);

INSERT INTO storage.buckets (id, name, public)
VALUES ('product-images', 'product-images', true)
ON CONFLICT (id) DO UPDATE SET public = true;

DROP POLICY IF EXISTS "Public read product-images" ON storage.objects;
CREATE POLICY "Public read product-images" ON storage.objects
FOR SELECT USING (bucket_id = 'product-images');

DROP POLICY IF EXISTS "Authenticated upload product-images" ON storage.objects;
CREATE POLICY "Authenticated upload product-images" ON storage.objects
FOR INSERT TO authenticated WITH CHECK (bucket_id = 'product-images');

DROP POLICY IF EXISTS "Authenticated update product-images" ON storage.objects;
CREATE POLICY "Authenticated update product-images" ON storage.objects
FOR UPDATE TO authenticated
USING (bucket_id = 'product-images' AND owner_id = (SELECT auth.uid())::text)
WITH CHECK (bucket_id = 'product-images' AND owner_id = (SELECT auth.uid())::text);

DROP POLICY IF EXISTS "Authenticated delete product-images" ON storage.objects;
CREATE POLICY "Authenticated delete product-images" ON storage.objects
FOR DELETE TO authenticated USING (bucket_id = 'product-images' AND (owner_id = (SELECT auth.uid())::text OR (SELECT public.is_admin())));

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
       AND NOT EXISTS (
           SELECT 1 FROM pg_publication_tables
           WHERE pubname = 'supabase_realtime'
             AND schemaname = 'public'
             AND tablename = 'messages'
       ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;
    END IF;
END $$;

-- ==============================================================================
-- DỮ LIỆU KHỞI TẠO CỐT LÕI (UNIVERSITIES, CATEGORIES)
-- ==============================================================================

-- 1. DANH SÁCH 13 TRƯỜNG THÀNH VIÊN & KHOA TRỰC THUỘC ĐẠI HỌC HUẾ
INSERT INTO public.universities (id, name, code, email_domain) VALUES
    (1, 'Trường Đại học Khoa học', 'HUSC', 'husc.edu.vn'),
    (2, 'Trường Đại học Kinh tế', 'HCE', 'hce.edu.vn'),
    (3, 'Trường Đại học Ngoại ngữ', 'HUFLIS', 'huflis.edu.vn'),
    (4, 'Trường Đại học Nông Lâm', 'HUAF', 'huaf.edu.vn'),
    (5, 'Trường Đại học Sư phạm', 'DHSP', 'dhsphue.edu.vn'),
    (6, 'Trường Đại học Luật', 'HUL', 'hul.edu.vn'),
    (7, 'Trường Đại học Y - Dược', 'HueUMP', 'huemed-univ.edu.vn'),
    (8, 'Trường Du lịch', 'HUHT', 'huht.edu.vn'),
    (9, 'Trường Đại học Nghệ thuật', 'HUA', 'hueuni.edu.vn'),
    (10, 'Khoa Kỹ thuật và Công nghệ', 'HSET', 'hueuni.edu.vn'),
    (11, 'Khoa Quốc tế', 'HUEIS', 'hueuni.edu.vn'),
    (12, 'Khoa Giáo dục Thể chất', 'HUE-FPE', 'hueuni.edu.vn'),
    (13, 'Phân hiệu ĐH Huế tại Quảng Trị', 'HUE-QT', 'hueuni.edu.vn')
ON CONFLICT (id) DO UPDATE 
SET name = EXCLUDED.name, code = EXCLUDED.code, email_domain = EXCLUDED.email_domain;

-- 2. 6 DANH MỤC SẢN PHẨM MẶC ĐỊNH
INSERT INTO public.categories (id, name, icon, icon_name) VALUES
    (1, 'Tất cả', 'storefront', 'storefront'),
    (2, 'Giáo trình & Sách', 'book', 'book'),
    (3, 'Đồ điện tử / Phụ kiện', 'laptop', 'laptop'),
    (4, 'Đồ phòng trọ', 'house', 'house'),
    (5, 'Dụng cụ học tập', 'edit', 'edit'),
    (6, 'Tặng 0đ', 'volunteer_activism', 'volunteer_activism')
ON CONFLICT (id) DO UPDATE 
SET name = EXCLUDED.name, icon = EXCLUDED.icon, icon_name = EXCLUDED.icon_name;

-- Data API: cấp đúng quyền cho từng bảng; RLS vẫn kiểm soát từng dòng.
-- Supabase mới không tự cấp quyền, và DB cũ có thể còn quyền mặc định rộng.
GRANT USAGE ON SCHEMA public TO anon, authenticated;
REVOKE ALL ON TABLE public.universities, public.categories, public.profiles,
    public.products, public.chat_rooms, public.messages, public.reports,
    public.reviews, public.saved_products FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE public.universities, public.categories,
    public.products, public.reviews TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.profiles TO authenticated;
GRANT INSERT, UPDATE, DELETE ON TABLE public.products TO authenticated;
GRANT SELECT, INSERT ON TABLE public.chat_rooms, public.messages TO authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.reports TO authenticated;
GRANT INSERT ON TABLE public.reviews TO authenticated;
GRANT SELECT, INSERT, DELETE ON TABLE public.saved_products TO authenticated;

-- Tự kiểm tra cấu hình trước khi chốt giao dịch.
DO $verify$
DECLARE
    projection oid := pg_catalog.to_regclass('public.public_profiles');
    profiles oid := pg_catalog.to_regclass('public.profiles');
    projection_columns text[];
    access_rule record;
    operation text;
    read_policies text[];
    api_role text;
    link record;
    link_oid oid;
BEGIN
    IF projection IS NULL
       OR NOT EXISTS (
           SELECT 1 FROM pg_catalog.pg_class c
           WHERE c.oid = projection
             AND c.relkind = 'v'
             AND COALESCE(c.reloptions, ARRAY[]::text[]) @> ARRAY['security_barrier=true']
       ) THEN
        RAISE EXCEPTION 'public_profiles is missing or is not a security-barrier view';
    END IF;

    SELECT array_agg(a.attname::text ORDER BY a.attnum)
      INTO projection_columns
    FROM pg_catalog.pg_attribute a
    WHERE a.attrelid = projection AND a.attnum > 0 AND NOT a.attisdropped;

    IF projection_columns IS DISTINCT FROM ARRAY[
        'id', 'full_name', 'university', 'avatar_url',
        'rating_avg', 'is_verified', 'last_seen_at'
    ]::text[] THEN
        RAISE EXCEPTION 'public_profiles does not expose exactly the approved public columns';
    END IF;

    FOREACH api_role IN ARRAY ARRAY['anon', 'authenticated'] LOOP
        IF NOT pg_catalog.has_table_privilege(api_role, projection, 'SELECT')
           OR pg_catalog.has_table_privilege(
               api_role, projection, 'INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER'
           )
           OR pg_catalog.has_any_column_privilege(
               api_role, projection, 'INSERT, UPDATE, REFERENCES'
           ) THEN
            RAISE EXCEPTION 'public_profiles must be read-only for role %', api_role;
        END IF;
    END LOOP;

    IF profiles IS NULL OR NOT EXISTS (
        SELECT 1 FROM pg_catalog.pg_class c
        WHERE c.oid = profiles AND c.relrowsecurity
    ) THEN
        RAISE EXCEPTION 'Row-level security is not enabled on public.profiles';
    END IF;

    SELECT array_agg(p.policyname::text ORDER BY p.policyname::text COLLATE "C")
      INTO read_policies
    FROM pg_catalog.pg_policies p
    WHERE p.schemaname = 'public' AND p.tablename = 'profiles'
      AND p.cmd IN ('SELECT', 'ALL');

    IF read_policies IS DISTINCT FROM ARRAY[
        'Admin manage profiles', 'Users read own profile'
    ]::text[]
       OR NOT EXISTS (
           SELECT 1 FROM pg_catalog.pg_policies p
           WHERE p.schemaname = 'public' AND p.tablename = 'profiles'
             AND p.policyname = 'Users read own profile'
             AND p.cmd = 'SELECT' AND p.roles = ARRAY['authenticated']::name[]
             AND p.qual ILIKE '%auth.uid()%' AND p.qual ILIKE '%= id%'
       )
       OR NOT EXISTS (
           SELECT 1 FROM pg_catalog.pg_policies p
           WHERE p.schemaname = 'public' AND p.tablename = 'profiles'
             AND p.policyname = 'Admin manage profiles'
             AND p.cmd = 'ALL' AND p.qual ILIKE '%is_admin()%'
       ) THEN
        RAISE EXCEPTION 'public.profiles must allow reads only through the owner and admin policies';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM storage.buckets b
        WHERE b.id = 'student-cards' AND b.public IS FALSE
          AND b.file_size_limit = 10485760
          AND cardinality(b.allowed_mime_types) = 3
          AND b.allowed_mime_types @> ARRAY['image/jpeg', 'image/png', 'image/webp']
    ) THEN
        RAISE EXCEPTION 'student-cards must be private and limited to JPEG, PNG, WebP and 10 MiB';
    END IF;

    IF (
        SELECT count(*) FROM pg_catalog.pg_policies p
        WHERE p.schemaname = 'storage' AND p.tablename = 'objects'
          AND p.roles = ARRAY['authenticated']::name[]
          AND (
              (p.policyname = 'Owner uploads student card' AND p.cmd = 'INSERT'
               AND p.with_check ILIKE '%student-cards%' AND p.with_check ILIKE '%auth.uid()%')
              OR (p.policyname = 'Owner or admin reads student card' AND p.cmd = 'SELECT'
                  AND p.qual ILIKE '%student-cards%' AND p.qual ILIKE '%auth.uid()%'
                  AND p.qual ILIKE '%is_admin()%')
              OR (p.policyname = 'Owner removes unsubmitted student card' AND p.cmd = 'DELETE'
                  AND p.qual ILIKE '%student-cards%' AND p.qual ILIKE '%student_card_url%')
          )
    ) <> 3 THEN
        RAISE EXCEPTION 'student-cards owner/admin storage policies are incomplete';
    END IF;

    FOR link IN SELECT * FROM (VALUES
        ('public.product_seller(public.products)', true),
        ('public.review_author(public.reviews)', true),
        ('public.chat_buyer(public.chat_rooms)', false),
        ('public.chat_seller(public.chat_rooms)', false)
    ) AS links(signature, anon_expected) LOOP
        link_oid := pg_catalog.to_regprocedure(link.signature);
        IF link_oid IS NULL OR NOT EXISTS (
            SELECT 1
            FROM pg_catalog.pg_proc p
            JOIN pg_catalog.pg_class c ON c.oid = projection
            WHERE p.oid = link_oid AND p.proretset AND p.prorettype = c.reltype
              AND p.prorows = 1 AND p.provolatile = 's' AND NOT p.prosecdef
        ) THEN
            RAISE EXCEPTION 'Invalid or missing relationship: %', link.signature;
        END IF;

        IF NOT pg_catalog.has_function_privilege('authenticated', link_oid, 'EXECUTE')
           OR pg_catalog.has_function_privilege('anon', link_oid, 'EXECUTE')
              IS DISTINCT FROM link.anon_expected THEN
            RAISE EXCEPTION 'Unexpected API grants for relationship: %', link.signature;
        END IF;
    END LOOP;

    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_proc p
        JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public' AND p.proname = 'get_email_by_student_id'
    ) THEN
        RAISE EXCEPTION 'Legacy MSSV-to-email lookup is still installed';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_index i
        WHERE i.indexrelid = pg_catalog.to_regclass('public.uq_profiles_student_id_normalized')
          AND i.indrelid = profiles AND i.indisunique AND i.indisvalid
          AND i.indnkeyatts = 1 AND i.indexprs IS NOT NULL AND i.indpred IS NOT NULL
          AND pg_catalog.pg_get_indexdef(i.indexrelid) ILIKE '%upper(btrim(student_id))%'
    ) THEN
        RAISE EXCEPTION 'Valid unique index for normalized student IDs is missing';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_trigger t
        WHERE t.tgrelid = pg_catalog.to_regclass('public.messages')
          AND t.tgname = 'trigger_touch_chat_room_after_message'
          AND t.tgfoid = pg_catalog.to_regprocedure('public.touch_chat_room_after_message()')
          AND t.tgtype = 5 -- row-level AFTER INSERT
          AND t.tgenabled IN ('O', 'A') AND NOT t.tgisinternal
    ) THEN
        RAISE EXCEPTION 'Enabled AFTER INSERT chat timestamp trigger is missing';
    END IF;

    IF NOT pg_catalog.has_schema_privilege('anon', 'public', 'USAGE')
       OR NOT pg_catalog.has_schema_privilege('authenticated', 'public', 'USAGE') THEN
        RAISE EXCEPTION 'Missing Data API schema usage grants';
    END IF;

    FOR access_rule IN SELECT * FROM (VALUES
        ('universities', ARRAY['SELECT'], ARRAY['SELECT']),
        ('categories',   ARRAY['SELECT'], ARRAY['SELECT']),
        ('profiles',     ARRAY[]::text[], ARRAY['SELECT','INSERT','UPDATE']),
        ('products',     ARRAY['SELECT'], ARRAY['SELECT','INSERT','UPDATE','DELETE']),
        ('chat_rooms',   ARRAY[]::text[], ARRAY['SELECT','INSERT']),
        ('messages',     ARRAY[]::text[], ARRAY['SELECT','INSERT']),
        ('reports',      ARRAY[]::text[], ARRAY['SELECT','INSERT','UPDATE']),
        ('reviews',      ARRAY['SELECT'], ARRAY['SELECT','INSERT']),
        ('saved_products', ARRAY[]::text[], ARRAY['SELECT','INSERT','DELETE'])
    ) AS contract(table_name, guest_ops, member_ops) LOOP
        FOREACH operation IN ARRAY ARRAY[
            'SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'
        ] LOOP
            IF pg_catalog.has_table_privilege('anon', 'public.' || access_rule.table_name, operation)
                    IS DISTINCT FROM (operation = ANY(access_rule.guest_ops))
               OR pg_catalog.has_table_privilege('authenticated', 'public.' || access_rule.table_name, operation)
                    IS DISTINCT FROM (operation = ANY(access_rule.member_ops)) THEN
                RAISE EXCEPTION 'Unexpected Data API privilege: public.% (%)', access_rule.table_name, operation;
            END IF;
        END LOOP;
    END LOOP;

    RAISE NOTICE 'CampusTrade: all read-only schema smoke checks passed.';
END;
$verify$;

NOTIFY pgrst, 'reload schema';
COMMIT;
