
CREATE TABLE members (
    member_id BIGINT GENERATED ALWAYS AS IDENTITY,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    joined_on DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE authors (
    author_id BIGINT GENERATED ALWAYS AS IDENTITY,
    full_name TEXT NOT NULL
);

CREATE TABLE publishers (
    publisher_id BIGINT GENERATED ALWAYS AS IDENTITY,
    publisher_name TEXT NOT NULL,
    country TEXT
);

CREATE TABLE books (
    book_id BIGINT GENERATED ALWAYS AS IDENTITY,
    title TEXT NOT NULL,
    published_at DATE,
    publisher_id BIGINT NOT NULL
);

CREATE TABLE book_authors (
    book_id BIGINT NOT NULL,
    author_id BIGINT NOT NULL
);

CREATE TABLE copies (
    copy_id BIGINT GENERATED ALWAYS AS IDENTITY,
    book_id BIGINT NOT NULL,
    shelf_code TEXT NOT NULL
);

CREATE TABLE loans (
    loan_id BIGINT GENERATED ALWAYS AS IDENTITY,
    member_id BIGINT NOT NULL,
    copy_id BIGINT NOT NULL,
    loaned_on DATE NOT NULL DEFAULT CURRENT_DATE,
    due_on DATE NOT NULL,
    returned_on DATE
);
-- SQLBook: Code
