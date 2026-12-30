-- ==============================================================================
-- CAMERAHUB - CẬP NHẬT DANH MỤC MÁY ẢNH TRÊN SUPABASE (SQL EDITOR)
-- Chạy script này trong Supabase Dashboard -> SQL Editor -> Run
-- Lưu ý: Giao diện (màu đỏ Canon, banner, bố cục Bento, thẻ sản phẩm)
-- được chỉnh trực tiếp trong code Flutter (VS Code).
-- SQL này chỉ cập nhật DỮ LIỆU danh mục trong database mà không làm mất
-- sản phẩm hay phá khóa ngoại (category_id) hiện có.
-- ==============================================================================

BEGIN;

-- Cập nhật 6 danh mục sẵn có sang chủ đề CameraHub (giữ nguyên ID 1 = Tất cả, ID 6 = Tặng 0đ
-- để tương thích hoàn toàn với logic lọc trong Flutter app)
INSERT INTO public.categories (id, name, icon, icon_name) VALUES
    (1, 'Tất cả', 'apps', 'apps'),
    (2, 'Máy ảnh', 'photo_camera', 'photo_camera'),
    (3, 'Ống kính', 'camera', 'camera'),
    (4, 'Đèn flash', 'flash_on', 'flash_on'),
    (5, 'Phụ kiện & Túi', 'business_center', 'business_center'),
    (6, 'Tặng 0đ', 'volunteer_activism', 'volunteer_activism'),
    (7, 'Máy quay phim', 'videocam', 'videocam')
ON CONFLICT (id) DO UPDATE
SET name = EXCLUDED.name,
    icon = EXCLUDED.icon,
    icon_name = EXCLUDED.icon_name;

-- Đồng bộ lại sequence của SERIAL id để tránh lỗi duplicate key khi thêm danh mục mới sau này
SELECT setval(
    pg_get_serial_sequence('public.categories', 'id'),
    GREATEST((SELECT COALESCE(MAX(id), 1) FROM public.categories), 7)
);

COMMIT;

-- Kiểm tra lại kết quả sau khi chạy:
SELECT id, name, icon_name FROM public.categories ORDER BY id ASC;
