-- Only for a disposable local cluster with test_db_fixture.sql and database_schema.sql.
BEGIN;
INSERT INTO auth.users(id,email,raw_user_meta_data) VALUES
('10000000-0000-4000-8000-000000000001','seller@example.invalid','{"full_name":"Test seller","phone":"0000000001"}'),
('10000000-0000-4000-8000-000000000002','buyer@example.invalid','{"full_name":"Test buyer","phone":"0000000002"}');
INSERT INTO public.products(id,seller_id,category_id,title)
VALUES ('10000000-0000-4000-8000-000000000010','10000000-0000-4000-8000-000000000001',2,'Test listing');
INSERT INTO public.chat_rooms(id,product_id,buyer_id,seller_id,updated_at)
VALUES ('10000000-0000-4000-8000-000000000020','10000000-0000-4000-8000-000000000010',
        '10000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000001','2020-01-01 UTC');
INSERT INTO public.reviews(id,product_id,reviewer_id,seller_id,rating)
VALUES ('10000000-0000-4000-8000-000000000030','10000000-0000-4000-8000-000000000010',
        '10000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000001',2);
DO $$ BEGIN
    IF (SELECT rating_avg FROM public.profiles WHERE id = '10000000-0000-4000-8000-000000000001') <> 2 THEN
        RAISE EXCEPTION 'Insert rating regression';
    END IF;
END $$;
DELETE FROM public.reviews WHERE id = '10000000-0000-4000-8000-000000000030';
DO $$ BEGIN
    IF (SELECT rating_avg FROM public.profiles WHERE id = '10000000-0000-4000-8000-000000000001') <> 5 THEN
        RAISE EXCEPTION 'Delete rating regression';
    END IF;
END $$;
SET LOCAL ROLE authenticated;
SET LOCAL request.jwt.claim.sub = '10000000-0000-4000-8000-000000000002';
INSERT INTO public.messages(room_id,sender_id,content)
VALUES ('10000000-0000-4000-8000-000000000020','10000000-0000-4000-8000-000000000002','Synthetic test only');
INSERT INTO storage.objects(bucket_id,name,owner_id)
VALUES ('student-cards','10000000-0000-4000-8000-000000000002/card_1_0011223344556677.jpg','10000000-0000-4000-8000-000000000002');
UPDATE public.profiles 
SET student_card_url='10000000-0000-4000-8000-000000000002/card_1_0011223344556677.jpg',
    verification_status='pending'
WHERE id='10000000-0000-4000-8000-000000000002';
DO $$ BEGIN
    IF (SELECT updated_at FROM public.chat_rooms WHERE id = '10000000-0000-4000-8000-000000000020') <= '2020-01-01 UTC' THEN
        RAISE EXCEPTION 'Message timestamp regression';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE phone='0000000002') OR
       EXISTS (SELECT 1 FROM public.profiles WHERE phone='0000000001') OR
       NOT EXISTS (SELECT 1 FROM public.public_profiles WHERE full_name='Test seller') THEN
        RAISE EXCEPTION 'Private profile access regression';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM storage.objects WHERE bucket_id='student-cards') THEN
        RAISE EXCEPTION 'Card owner cannot read card';
    END IF;
END $$;
SET LOCAL request.jwt.claim.sub = '10000000-0000-4000-8000-000000000001';
DO $$ BEGIN
    IF EXISTS (SELECT 1 FROM storage.objects WHERE bucket_id='student-cards') THEN
        RAISE EXCEPTION 'Card visible outside owner role';
    END IF;
END $$;
ROLLBACK;
