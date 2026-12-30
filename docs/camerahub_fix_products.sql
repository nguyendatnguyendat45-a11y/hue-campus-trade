-- ==============================================================================
-- CAMERAHUB - SỬA ẢNH BỊ MẤT & DỌN LOẠI TIN CŨ TRÊN SUPABASE (SQL EDITOR)
-- Lưu ý: App đã được cập nhật AppProductImage để hiển thị được cả ảnh cục bộ
-- (`assets/images/...`) lẫn URL mạng (`https://...`).
-- ==============================================================================

BEGIN;

-- 1. Gán ngay bộ ảnh máy ảnh studio có sẵn trong app cho 4 máy đang hiển thị sai/mất ảnh
--    (Không còn chữ placeholder nữa -> chạy là hiện ảnh ngay sau khi restart app!)
UPDATE public.products
SET post_type = 'sell', is_free = false, category_id = 2,
    images = ARRAY['assets/images/bento_compact.jpg'],
    location_name = 'CameraHub - TP. Huế',
    updated_at = NOW()
WHERE title ILIKE '%Sony A6000%';

UPDATE public.products
SET post_type = 'sell', is_free = false, category_id = 2,
    images = ARRAY['assets/images/bento_mirrorless.jpg'],
    location_name = 'CameraHub - TP. Huế',
    updated_at = NOW()
WHERE title ILIKE '%Sony Alpha A7 IV%';

UPDATE public.products
SET post_type = 'sell', is_free = false, category_id = 2,
    images = ARRAY['assets/images/bento_mirrorless.jpg'],
    location_name = 'CameraHub - TP. Huế',
    updated_at = NOW()
WHERE title ILIKE '%Canon EOS R6 Mark II%';

UPDATE public.products
SET post_type = 'sell', is_free = false, category_id = 2,
    images = ARRAY['assets/images/camerahub_welcome.jpg'],
    location_name = 'CameraHub - TP. Huế',
    updated_at = NOW()
WHERE title ILIKE '%Nikon Z6 III%';

-- 2. Nếu bạn muốn mọi bài đăng còn lại đều là 'sell' (bỏ nhãn SOS / Cần tìm / Tặng 0đ / Tìm đồ rơi):
-- UPDATE public.products
-- SET post_type = 'sell', is_free = false
-- WHERE post_type IN ('buy', 'giveaway', 'sos', 'lost_found');

-- 3. Hoặc nếu bạn muốn XÓA HẲN các bài đăng cũ thuộc loại sos / lost_found / buy / giveaway:
-- DELETE FROM public.products
-- WHERE post_type IN ('buy', 'giveaway', 'sos', 'lost_found');

COMMIT;

-- Kiểm tra lại kết quả:
SELECT id, title, price, post_type, is_free, category_id, location_name, images
FROM public.products
ORDER BY created_at DESC;
