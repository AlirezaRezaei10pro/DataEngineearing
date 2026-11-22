-- ==========================================
-- 03 - Constraint Tests
-- Library Management Database
-- ==========================================


-- 1. Test PRIMARY KEY constraint

DO $$
DECLARE
    existing_id BIGINT;
BEGIN
    SELECT member_id INTO existing_id
    FROM members
    LIMIT 1;

    BEGIN
        INSERT INTO members (member_id, full_name, email)
        OVERRIDING SYSTEM VALUE
        VALUES (
            existing_id,
            'Constraint Test',
            'pk-test@example.invalid'
        );

        RAISE EXCEPTION 'PRIMARY KEY test failed';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS: PRIMARY KEY constraint';
    END;
END $$;


-- 2. Test UNIQUE constraint

DO $$
DECLARE
    existing_email TEXT;
BEGIN
    SELECT email INTO existing_email
    FROM members
    LIMIT 1;

    BEGIN
        INSERT INTO members (member_id, full_name, email)
        OVERRIDING SYSTEM VALUE
        VALUES (
            -900001,
            'Constraint Test',
            existing_email
        );

        RAISE EXCEPTION 'UNIQUE test failed';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS: UNIQUE constraint';
    END;
END $$;


-- 3. Test NOT NULL constraint

DO $$
BEGIN
    BEGIN
        INSERT INTO members (member_id, full_name, email)
        OVERRIDING SYSTEM VALUE
        VALUES (
            -900002,
            NULL,
            'not-null-test@example.invalid'
        );

        RAISE EXCEPTION 'NOT NULL test failed';

    EXCEPTION
        WHEN not_null_violation THEN
            RAISE NOTICE 'PASS: NOT NULL constraint';
    END;
END $$;


-- 4. Test FOREIGN KEY constraint

DO $$
DECLARE
    existing_copy_id BIGINT;
BEGIN
    SELECT copy_id INTO existing_copy_id
    FROM copies
    LIMIT 1;

    BEGIN
        INSERT INTO loans (
            loan_id,
            member_id,
            copy_id,
            loaned_on,
            due_on
        )
        OVERRIDING SYSTEM VALUE
        VALUES (
            -900001,
            -900001,
            existing_copy_id,
            DATE '2026-01-01',
            DATE '2026-01-15'
        );

        RAISE EXCEPTION 'FOREIGN KEY test failed';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS: FOREIGN KEY constraint';
    END;
END $$;


-- 5. Test CHECK constraint

DO $$
DECLARE
    existing_member_id BIGINT;
    existing_copy_id BIGINT;
BEGIN
    SELECT member_id INTO existing_member_id
    FROM members
    LIMIT 1;

    SELECT copy_id INTO existing_copy_id
    FROM copies
    LIMIT 1;

    BEGIN
        INSERT INTO loans (
            loan_id,
            member_id,
            copy_id,
            loaned_on,
            due_on
        )
        OVERRIDING SYSTEM VALUE
        VALUES (
            -900002,
            existing_member_id,
            existing_copy_id,
            DATE '2026-01-15',
            DATE '2026-01-01'
        );

        RAISE EXCEPTION 'CHECK test failed';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS: CHECK constraint';
    END;
END $$;