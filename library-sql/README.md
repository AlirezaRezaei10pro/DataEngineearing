# University Library Database

A relational database for a university library, built with **PostgreSQL 16** and **Docker Compose**.
The project covers schema design, constraints, sample data, JOIN and analytical queries, and automated constraint tests.

## Features

- 7 normalized tables with primary keys, foreign keys, unique, check and not-null constraints
- One-to-many and many-to-many relationships (books and authors through a junction table)
- A separate table for physical **copies**, so one book title can exist on the shelf several times
- ~1,200 rows of realistic sample data, including edge cases (members who never borrowed, books without copies, unreturned loans)
- Reproducible setup: the database is built automatically from `initdb/` on first start
- SQL practice files: JOINs, aggregations, date analysis and self-checking constraint tests
- pgAdmin included for browsing the data

## Tech stack

PostgreSQL 16 · Docker · Docker Compose · pgAdmin 4 · SQL

## Quick start

Requirements: Docker with Docker Compose.

```bash
git clone https://github.com/<your-username>/library-sql.git
cd library-sql
cp .env.example .env
```

Open `.env` and choose your own passwords, then start the stack:

```bash
docker compose up -d
docker compose ps
```

Wait until `postgres` shows `healthy`. Check that the data was loaded:

```bash
docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT COUNT(*) FROM loans;"'
```

Expected result: `646`.

## Configuration

All credentials live in `.env` (not committed). `.env.example` lists the required variables:

| Variable | Used for |
|---|---|
| `POSTGRES_USER` | database user |
| `POSTGRES_PASSWORD` | database password |
| `POSTGRES_DB` | database name |
| `PGADMIN_DEFAULT_EMAIL` | pgAdmin login |
| `PGADMIN_DEFAULT_PASSWORD` | pgAdmin password |

## Connecting to the database

| Tool | Settings |
|---|---|
| `psql` inside the container | `docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"'` |
| `psql`, DBeaver, VS Code from your machine | host `127.0.0.1`, port **`5433`**, user, password and database from `.env` |
| pgAdmin | open http://localhost:5050, register a server with host **`postgres`** and port **`5432`** |

Port `5433` is the port on your computer; inside the Docker network PostgreSQL listens on `5432`.
That is why pgAdmin, which runs in Docker too, uses `5432`.

## Project structure

```text
library-sql/
├── docker-compose.yml        PostgreSQL + pgAdmin
├── .env.example              template for the required variables
├── .gitignore
├── README.md
├── initdb/                   runs once, in order, on the first start
│   ├── 01_schema.sql         tables and columns
│   ├── 02_constraints.sql    primary keys, unique, foreign keys, check
│   └── 03_data.sql           sample data
└── queries/
    ├── 01_basic_joins.sql    INNER JOIN / LEFT JOIN practice
    ├── 02_analytics.sql      aggregations and date analysis
    └── 03_constraint_tests.sql  self-checking constraint tests
```

## Data model

```mermaid
erDiagram
    PUBLISHERS ||--o{ BOOKS : publishes
    BOOKS ||--o{ BOOK_AUTHORS : "written by"
    AUTHORS ||--o{ BOOK_AUTHORS : writes
    BOOKS ||--o{ COPIES : "has"
    COPIES ||--o{ LOANS : "is lent in"
    MEMBERS ||--o{ LOANS : borrows

    MEMBERS {
        bigint member_id PK
        text full_name
        text email UK
        date joined_on
    }
    AUTHORS {
        bigint author_id PK
        text full_name
    }
    PUBLISHERS {
        bigint publisher_id PK
        text publisher_name UK
        text country
    }
    BOOKS {
        bigint book_id PK
        text title
        date published_at
        bigint publisher_id FK
    }
    BOOK_AUTHORS {
        bigint book_id PK, FK
        bigint author_id PK, FK
    }
    COPIES {
        bigint copy_id PK
        bigint book_id FK
        text shelf_code
    }
    LOANS {
        bigint loan_id PK
        bigint member_id FK
        bigint copy_id FK
        date loaned_on
        date due_on
        date returned_on
    }
```

| Relationship | Type | How it is modelled |
|---|---|---|
| publisher → books | one-to-many | `books.publisher_id` |
| book → copies | one-to-many | `copies.book_id` |
| member → loans | one-to-many | `loans.member_id` |
| copy → loans | one-to-many | `loans.copy_id` |
| books ↔ authors | many-to-many | junction table `book_authors` with a composite primary key |

A **book** is a title; a **copy** is one physical item with a `shelf_code`.
A loan always refers to a copy, and `returned_on` is `NULL` while the copy is still out.

## Constraints

| Rule | Implementation |
|---|---|
| Every table has a primary key | identity columns (`GENERATED ALWAYS AS IDENTITY`); composite key on `book_authors` |
| One account per email, unique publisher names | `UNIQUE` on `members.email` and `publishers.publisher_name` |
| Required values are never empty | `NOT NULL` on names, emails, dates and foreign keys |
| Rows cannot point to something that does not exist | `FOREIGN KEY` on all relationships |
| A publisher that still has books cannot be deleted | `ON DELETE RESTRICT` on `books.publisher_id` |
| A loan cannot be due before it starts | `CHECK (due_on >= loaned_on)` |
| Default values | `joined_on` and `loaned_on` default to today |

## Sample data

The data is fictional (member emails use `example.com`) and is loaded by `initdb/03_data.sql`.

| Table | Rows |
|---|---|
| `members` | 150 |
| `authors` | 68 |
| `publishers` | 20 |
| `books` | 61 |
| `book_authors` | 75 |
| `copies` | 159 |
| `loans` | 646 |

It deliberately contains cases that are useful for testing queries: members who never borrowed a book,
books without copies, authors and publishers without books, books with an unknown publication date,
and loans that are still active (some overdue).

The active loans were created relative to **3 November 2026**. Queries that use `CURRENT_DATE`
(for example overdue loans) return more rows as time passes.

## Queries

Run any query file against the running container:

```bash
docker compose exec -T postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1' < queries/01_basic_joins.sql
```

| File | Content |
|---|---|
| `01_basic_joins.sql` | books with publishers, authors and copies; loans with members and books; `LEFT JOIN` listing all members |
| `02_analytics.sql` | record counts, books per publisher and per author, members with most loans, most borrowed books, active and overdue loans, loans per month |
| `03_constraint_tests.sql` | tests for the primary key, unique, not-null, foreign key and check constraints |

### Constraint tests

Each test tries to break one rule inside a `DO` block, expects the matching error, and prints a notice:

```text
NOTICE:  PASS: PRIMARY KEY constraint
NOTICE:  PASS: UNIQUE constraint
NOTICE:  PASS: NOT NULL constraint
NOTICE:  PASS: FOREIGN KEY constraint
NOTICE:  PASS: CHECK constraint
```

The tests use negative ids and never commit anything, so the sample data stays unchanged.

## Resetting the database

PostgreSQL runs the scripts in `initdb/` **only when the data volume is empty**.
To rebuild everything from scratch (this **deletes all data**):

```bash
docker compose down -v
docker compose up -d
```

To stop the containers and keep the data, use `docker compose stop` (or `docker compose down` without `-v`).

## Security notes

- The credentials in `.env` are meant for local practice. Use your own values and never commit `.env`.
- `.gitignore` excludes `.env`.
- Do not expose ports `5433` or `5050` to the internet.

## Possible improvements

- Explicit `ON DELETE` behaviour on every foreign key
- `CHECK (returned_on >= loaned_on)` and lowercase-only emails
- A partial unique index so a copy can have only one active loan at a time
- Indexes on foreign key columns
- Views for active and overdue loans, and a trigger limiting each member to 3 active loans
- A test for `ON DELETE RESTRICT` in `03_constraint_tests.sql`