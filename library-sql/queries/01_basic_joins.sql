-- ==========================================
-- 01 - Basic JOIN Queries
-- Library Management Database
-- ==========================================


-- 1. Books with their publishers

SELECT
    b.book_id,
    b.title,
    p.publisher_name
FROM books AS b
INNER JOIN publishers AS p
    ON b.publisher_id = p.publisher_id;


-- 2. Books with their authors

SELECT
    b.book_id,
    b.title,
    a.author_id,
    a.full_name AS author_name
FROM books AS b
INNER JOIN book_authors AS ba
    ON b.book_id = ba.book_id
INNER JOIN authors AS a
    ON ba.author_id = a.author_id;


-- 3. Books with their physical copies

SELECT
    b.book_id,
    b.title,
    c.copy_id,
    c.shelf_code
FROM books AS b
INNER JOIN copies AS c
    ON b.book_id = c.book_id;


-- 4. Loans with members and book information

SELECT
    l.loan_id,
    m.full_name AS member_name,
    b.title AS book_title,
    l.loaned_on,
    l.due_on,
    l.returned_on
FROM loans AS l
INNER JOIN members AS m
    ON l.member_id = m.member_id
INNER JOIN copies AS c
    ON l.copy_id = c.copy_id
INNER JOIN books AS b
    ON c.book_id = b.book_id;


-- 5. All members and their loans

SELECT
    m.member_id,
    m.full_name,
    l.loan_id,
    l.loaned_on,
    l.due_on
FROM members AS m
LEFT JOIN loans AS l
    ON m.member_id = l.member_id
ORDER BY m.member_id;