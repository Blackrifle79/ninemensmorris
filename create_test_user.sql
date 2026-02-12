-- Update existing test user password or create if not exists
DO $$
DECLARE
    user_uuid uuid;
BEGIN
    -- Check if user exists
    SELECT id INTO user_uuid FROM auth.users WHERE email = 'test.reviewer@gmail.com';
    
    IF user_uuid IS NULL THEN
        -- Create new user
        INSERT INTO auth.users (
            instance_id, id, aud, role, email, encrypted_password, 
            email_confirmed_at, created_at, updated_at,
            raw_app_meta_data, raw_user_meta_data,
            confirmation_token, email_change, email_change_token_new, recovery_token
        ) VALUES (
            '00000000-0000-0000-0000-000000000000', gen_random_uuid(),
            'authenticated', 'authenticated', 'test.reviewer@gmail.com',
            crypt('TestPass123!', gen_salt('bf')), now(), now(), now(),
            '{"provider": "email", "providers": ["email"]}',
            '{"username": "GoogleReviewer"}', '', '', '', ''
        ) RETURNING id INTO user_uuid;
        
        -- Create profile (use UPSERT to handle existing profiles)
        INSERT INTO profiles (id, username, created_at)
        VALUES (user_uuid, 'GoogleReviewer', now())
        ON CONFLICT (id) DO UPDATE SET
            username = EXCLUDED.username;
    ELSE
        -- Update existing user password
        UPDATE auth.users 
        SET encrypted_password = crypt('TestPass123!', gen_salt('bf')),
            updated_at = now()
        WHERE email = 'test.reviewer@gmail.com';
        
        -- Update profile username if needed
        UPDATE profiles 
        SET username = 'GoogleReviewer'
        WHERE id = user_uuid;
    END IF;
END $$;
