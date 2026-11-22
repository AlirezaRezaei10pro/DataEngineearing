
-- Primary Keys
ALTER TABLE members
ADD CONSTRAINT pk_members PRIMARY KEY (member_id);

ALTER TABLE authors
ADD CONSTRAINT pk_authors PRIMARY KEY (author_id);

ALTER TABLE publishers
ADD CONSTRAINT pk_publishers PRIMARY KEY (publisher_id);

ALTER TABLE books
ADD CONSTRAINT pk_books PRIMARY KEY (book_id);

ALTER TABLE book_authors
ADD CONSTRAINT pk_book_authors PRIMARY KEY (book_id, author_id);

ALTER TABLE copies
ADD CONSTRAINT pk_copies PRIMARY KEY (copy_id);

ALTER TABLE loans
ADD CONSTRAINT pk_loans PRIMARY KEY (loan_id);


-- Unique Constraints
ALTER TABLE members
ADD CONSTRAINT uq_members_email UNIQUE (email);

ALTER TABLE publishers
ADD CONSTRAINT uq_publishers_name UNIQUE (publisher_name);


-- Foreign Keys
ALTER TABLE books
ADD CONSTRAINT fk_books_publishers
FOREIGN KEY (publisher_id)
REFERENCES publishers (publisher_id)
ON DELETE RESTRICT;

ALTER TABLE book_authors
ADD CONSTRAINT fk_book_authors_books
FOREIGN KEY (book_id)
REFERENCES books (book_id);

ALTER TABLE book_authors
ADD CONSTRAINT fk_book_authors_authors
FOREIGN KEY (author_id)
REFERENCES authors (author_id);

ALTER TABLE copies
ADD CONSTRAINT fk_copies_books
FOREIGN KEY (book_id)
REFERENCES books (book_id);

ALTER TABLE loans
ADD CONSTRAINT fk_loans_members
FOREIGN KEY (member_id)
REFERENCES members (member_id);

ALTER TABLE loans
ADD CONSTRAINT fk_loans_copies
FOREIGN KEY (copy_id)
REFERENCES copies (copy_id);


-- Check Constraint
ALTER TABLE loans
ADD CONSTRAINT chk_loans_due_date
CHECK (due_on >= loaned_on);
