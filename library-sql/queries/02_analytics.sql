-- ==========================================
-- 02 - Analytical Queries
-- Library Management Database
-- ==========================================


-- 1. Total number of records in each table

SELECT 'members' AS table_name, COUNT(*) AS total_records FROM members
UNION ALL
SELECT 'authors', COUNT(*) FROM authors
UNION ALL
SELECT 'publishers', COUNT(*) FROM publishers
UNION ALL
SELECT 'books', COUNT(*) FROM books
UNION ALL
SELECT 'book_authors', COUNT(*) FROM book_authors
UNION ALL
SELECT 'copies', COUNT(*) FROM copies
UNION ALL
SELECT 'loans', COUNT(*) FROM loans;


-- 2. Number of books published by each publisher

SELECT
    p.publisher_name,
    COUNT(b.book_id) AS total_books
FROM publishers AS p
LEFT JOIN books AS b
    ON p.publisher_id = b.publisher_id
GROUP BY p.publisher_id, p.publisher_name
ORDER BY total_books DESC;


-- 3. Number of books written by each author

SELECT
    a.author_id,
    a.full_name AS author_name,
    COUNT(ba.book_id) AS total_books
FROM authors AS a
LEFT JOIN book_authors AS ba
    ON a.author_id = ba.author_id
GROUP BY a.author_id, a.full_name
ORDER BY total_books DESC;


-- 4. Members with the highest number of loans

SELECT
    m.member_id,
    m.full_name,
    COUNT(l.loan_id) AS total_loans
FROM members AS m
LEFT JOIN loans AS l
    ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
ORDER BY total_loans DESC;


-- 5. Most borrowed books

SELECT
    b.book_id,
    b.title,
    COUNT(l.loan_id) AS total_loans
FROM books AS b
JOIN copies AS c
    ON b.book_id = c.book_id
JOIN loans AS l
    ON c.copy_id = l.copy_id
GROUP BY b.book_id, b.title
ORDER BY total_loans DESC
LIMIT 10;


-- 6. Currently active loans

SELECT
    COUNT(*) AS active_loans
FROM loans
WHERE returned_on IS NULL;


-- 7. Overdue loans that have not been returned

SELECT
    l.loan_id,
    m.full_name AS member_name,
    b.title AS book_title,
    l.due_on
FROM loans AS l
JOIN members AS m
    ON l.member_id = m.member_id
JOIN copies AS c
    ON l.copy_id = c.copy_id
JOIN books AS b
    ON c.book_id = b.book_id
WHERE l.returned_on IS NULL
  AND l.due_on < CURRENT_DATE
ORDER BY l.due_on;


-- 8. Monthly loan statistics

SELECT
    DATE_TRUNC('month', loaned_on)::DATE AS loan_month,
    COUNT(*) AS total_loans
FROM loans
GROUP BY DATE_TRUNC('month', loaned_on)
ORDER BY loan_month;