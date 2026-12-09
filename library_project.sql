-- ============================================
-- Library Management System (MySQL) - Single File
-- Sections: 1) Schema  2) Sample Data  3) Queries
-- ============================================

-- ---------- 1. SCHEMA ----------
-- Library Management System (MySQL)
DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db;
USE library_db;

CREATE TABLE authors (
    author_id   INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    country     VARCHAR(50)
);

CREATE TABLE books (
    book_id          INT AUTO_INCREMENT PRIMARY KEY,
    title            VARCHAR(150) NOT NULL,
    author_id        INT NOT NULL,
    genre            VARCHAR(50),
    published_year   INT,
    copies_available INT NOT NULL DEFAULT 1 CHECK (copies_available >= 0),
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
);

CREATE TABLE members (
    member_id   INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    join_date   DATE NOT NULL
);

CREATE TABLE loans (
    loan_id       INT AUTO_INCREMENT PRIMARY KEY,
    book_id       INT NOT NULL,
    member_id     INT NOT NULL,
    loan_date     DATE NOT NULL,
    due_date      DATE NOT NULL,
    return_date   DATE NULL,
    FOREIGN KEY (book_id)   REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_books_genre  ON books(genre);

-- ---------- 2. SAMPLE DATA ----------

INSERT INTO authors (name, country) VALUES
('George Orwell', 'UK'),
('Jane Austen', 'UK'),
('Chinua Achebe', 'Nigeria'),
('R.K. Narayan', 'India'),
('Agatha Christie', 'UK');

INSERT INTO books (title, author_id, genre, published_year, copies_available) VALUES
('1984', 1, 'Dystopian', 1949, 3),
('Animal Farm', 1, 'Satire', 1945, 2),
('Pride and Prejudice', 2, 'Romance', 1813, 2),
('Emma', 2, 'Romance', 1815, 1),
('Things Fall Apart', 3, 'Historical', 1958, 2),
('Malgudi Days', 4, 'Short Stories', 1943, 4),
('The Guide', 4, 'Fiction', 1958, 1),
('Murder on the Orient Express', 5, 'Mystery', 1934, 2),
('And Then There Were None', 5, 'Mystery', 1939, 0);

INSERT INTO members (full_name, email, join_date) VALUES
('Ravi Kumar',   'ravi@example.com',   '2024-01-10'),
('Sneha Reddy',  'sneha@example.com',  '2024-03-22'),
('Arjun Rao',    'arjun@example.com',  '2024-06-05'),
('Priya Sharma', 'priya@example.com',  '2025-02-14'),
('Kiran Patel',  'kiran@example.com',  '2025-08-01');

INSERT INTO loans (book_id, member_id, loan_date, due_date, return_date) VALUES
(1, 1, '2026-10-01', '2026-10-15', '2026-10-12'),
(3, 2, '2026-10-05', '2026-10-19', '2026-10-25'),
(8, 3, '2026-11-02', '2026-11-16', NULL),
(9, 1, '2026-11-10', '2026-11-24', NULL),
(6, 4, '2026-11-15', '2026-11-29', '2026-11-27'),
(2, 2, '2026-11-20', '2026-12-04', NULL),
(5, 5, '2026-12-01', '2026-12-15', NULL),
(1, 3, '2026-12-03', '2026-12-17', NULL);

-- ---------- 3. QUERIES ----------

-- 1. All books with their authors
SELECT b.title, a.name AS author, b.genre, b.published_year
FROM books b
JOIN authors a ON a.author_id = b.author_id
ORDER BY b.title;

-- 2. Books currently out of stock
SELECT title FROM books WHERE copies_available = 0;

-- 3. Number of books per author
SELECT a.name, COUNT(b.book_id) AS total_books
FROM authors a
LEFT JOIN books b ON b.author_id = a.author_id
GROUP BY a.author_id, a.name
ORDER BY total_books DESC;

-- 4. Books currently on loan (not returned) and who has them
SELECT m.full_name, b.title, l.loan_date, l.due_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books   b ON b.book_id   = l.book_id
WHERE l.return_date IS NULL;

-- 5. Overdue books (as of today)
SELECT m.full_name, b.title, l.due_date,
       DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books   b ON b.book_id   = l.book_id
WHERE l.return_date IS NULL AND l.due_date < CURDATE();

-- 6. Late returns (returned after due date)
SELECT m.full_name, b.title, l.due_date, l.return_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books   b ON b.book_id   = l.book_id
WHERE l.return_date > l.due_date;

-- 7. Most borrowed books
SELECT b.title, COUNT(*) AS times_borrowed
FROM loans l
JOIN books b ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC;

-- 8. Members who have never borrowed a book
SELECT m.full_name
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
WHERE l.loan_id IS NULL;

-- 9. Loans per member
SELECT m.full_name, COUNT(l.loan_id) AS total_loans
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
ORDER BY total_loans DESC;

-- 10. Books per genre
SELECT genre, COUNT(*) AS total FROM books GROUP BY genre;

-- 11. A view for active loans (reusable)
CREATE OR REPLACE VIEW active_loans AS
SELECT l.loan_id, m.full_name, b.title, l.due_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books   b ON b.book_id   = l.book_id
WHERE l.return_date IS NULL;

SELECT * FROM active_loans;

-- 12. Borrow a book: add loan and reduce stock (book_id 6, member_id 5)
START TRANSACTION;
INSERT INTO loans (book_id, member_id, loan_date, due_date)
VALUES (6, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 14 DAY));
UPDATE books SET copies_available = copies_available - 1 WHERE book_id = 6;
COMMIT;

-- 13. Return a book: set return date and restore stock (loan_id 3)
START TRANSACTION;
UPDATE loans SET return_date = CURDATE() WHERE loan_id = 3;
UPDATE books SET copies_available = copies_available + 1
WHERE book_id = (SELECT book_id FROM loans WHERE loan_id = 3);
COMMIT;
