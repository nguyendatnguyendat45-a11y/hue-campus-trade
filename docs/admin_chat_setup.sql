-- ==============================================================================
-- CẤU HÌNH CHAT GIỮA QUẢN TRỊ VIÊN VÀ KHÁCH HÀNG (CAMERAHUB)
-- Chạy đoạn SQL này trong Supabase Dashboard -> SQL Editor
-- ==============================================================================

-- 1. Cho phép phòng chat hỗ trợ trực tiếp không cần gắn product_id
ALTER TABLE public.chat_rooms
    ALTER COLUMN product_id DROP NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS unique_support_room_per_buyer_seller
    ON public.chat_rooms (buyer_id, seller_id)
    WHERE product_id IS NULL;

-- 2. Mở quyền RLS cho Admin xem và tham gia phòng chat hỗ trợ
DROP POLICY IF EXISTS "Participants or admin view chat rooms" ON public.chat_rooms;
DROP POLICY IF EXISTS "Users can view their own chat rooms" ON public.chat_rooms;
CREATE POLICY "Participants or admin view chat rooms" ON public.chat_rooms
    FOR SELECT TO authenticated
    USING (
        auth.uid() = buyer_id
        OR auth.uid() = seller_id
        OR public.is_admin()
    );

DROP POLICY IF EXISTS "Participants or admin create chat rooms" ON public.chat_rooms;
DROP POLICY IF EXISTS "Users can create chat rooms" ON public.chat_rooms;
CREATE POLICY "Participants or admin create chat rooms" ON public.chat_rooms
    FOR INSERT TO authenticated
    WITH CHECK (
        auth.uid() = buyer_id
        OR (public.is_admin() AND auth.uid() = seller_id)
    );

DROP POLICY IF EXISTS "Participants or admin view messages" ON public.messages;
DROP POLICY IF EXISTS "Users can view messages in their rooms" ON public.messages;
CREATE POLICY "Participants or admin view messages" ON public.messages
    FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.chat_rooms r
            WHERE r.id = room_id
              AND (r.buyer_id = auth.uid() OR r.seller_id = auth.uid() OR public.is_admin())
        )
    );

DROP POLICY IF EXISTS "Participants or admin send messages" ON public.messages;
DROP POLICY IF EXISTS "Users can send messages in their rooms" ON public.messages;
CREATE POLICY "Participants or admin send messages" ON public.messages
    FOR INSERT TO authenticated
    WITH CHECK (
        auth.uid() = sender_id
        AND EXISTS (
            SELECT 1 FROM public.chat_rooms r
            WHERE r.id = room_id
              AND (r.buyer_id = auth.uid() OR r.seller_id = auth.uid() OR public.is_admin())
        )
    );

-- 3. Hàm RPC lấy hoặc tạo phòng chat trực tiếp giữa Quản trị viên và Khách hàng
DROP FUNCTION IF EXISTS public.get_or_create_support_chat_room(UUID);
CREATE OR REPLACE FUNCTION public.get_or_create_support_chat_room(
    p_target_user_id UUID DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_buyer_id UUID;
    v_seller_id UUID;
    v_room_id UUID;
BEGIN
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'Vui lòng đăng nhập để nhắn tin!';
    END IF;

    IF public.is_admin() THEN
        IF p_target_user_id IS NULL THEN
            RAISE EXCEPTION 'Thiếu ID khách hàng cần nhắn tin!';
        END IF;
        v_buyer_id := p_target_user_id;
        v_seller_id := v_uid;
    ELSE
        v_buyer_id := v_uid;
        SELECT id INTO v_seller_id
        FROM public.profiles
        WHERE role = 'admin'
        ORDER BY created_at ASC
        LIMIT 1;

        IF v_seller_id IS NULL THEN
            RAISE EXCEPTION 'Chưa có tài khoản Quản trị viên trong hệ thống!';
        END IF;
    END IF;

    SELECT id INTO v_room_id
    FROM public.chat_rooms
    WHERE product_id IS NULL
      AND buyer_id = v_buyer_id
      AND seller_id = v_seller_id
    LIMIT 1;

    IF v_room_id IS NULL THEN
        INSERT INTO public.chat_rooms (product_id, buyer_id, seller_id)
        VALUES (NULL, v_buyer_id, v_seller_id)
        ON CONFLICT (buyer_id, seller_id) WHERE product_id IS NULL
        DO UPDATE SET updated_at = TIMEZONE('utc'::text, NOW())
        RETURNING id INTO v_room_id;
    END IF;

    RETURN v_room_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

GRANT EXECUTE ON FUNCTION public.get_or_create_support_chat_room(UUID) TO authenticated, service_role;
