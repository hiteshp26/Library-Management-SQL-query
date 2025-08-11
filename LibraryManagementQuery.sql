-- 1. Create Database
CREATE DATABASE LibraryDB;
GO

-- 2. Use Database
USE LibraryDB;
GO

-- 3. Create Tables
CREATE TABLE Members (
    member_id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(100) NOT NULL,
    email NVARCHAR(100) UNIQUE,
    join_date DATE DEFAULT GETDATE(),
    CONSTRAINT chk_name_length CHECK (LEN(name) >= 3)
);
GO

CREATE TABLE Books (
    book_id INT PRIMARY KEY IDENTITY(1,1),
    title NVARCHAR(200) NOT NULL,
    author NVARCHAR(100),
    genre NVARCHAR(50),
    published_year INT CHECK (published_year > 1500),
    copies_available INT DEFAULT 1
);
GO

CREATE TABLE Borrowing (
    borrow_id INT PRIMARY KEY IDENTITY(1,1),
    member_id INT,
    book_id INT,
    borrow_date DATE DEFAULT GETDATE(),
    return_date DATE,
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);
GO

-- 4. Insert Sample Data
INSERT INTO Members (name, email) VALUES
('John Snow', 'john@example.com'),
('Sara Loren', 'sara@example.com'),
('Boston Kim', 'david@example.com');
GO

INSERT INTO Books (title, author, genre, published_year, copies_available) VALUES
('The Alchemist', 'Paulo Coelho', 'Fiction', 1988, 5),
('Clean Code', 'Robert C. Martin', 'Programming', 2008, 3),
('Atomic Habits', 'James Clear', 'Self-help', 2018, 4);
GO

INSERT INTO Borrowing (member_id, book_id, borrow_date) VALUES
(1, 1, '2025-08-01'),
(2, 2, '2025-08-03');
GO

-- 5. Update 
UPDATE Books
SET copies_available = copies_available - 1
WHERE book_id = 1;
GO

-- 6. Delete Example
DELETE FROM Members
WHERE member_id = 3;
GO

-- 7. Select Queries
SELECT name AS MemberName, email
FROM Members
WHERE join_date > '2025-01-01'
ORDER BY name ASC;
GO

-- 8. Join Example
SELECT m.name, b.title, br.borrow_date
FROM Borrowing br
INNER JOIN Members m ON br.member_id = m.member_id
INNER JOIN Books b ON br.book_id = b.book_id;
GO

-- 9. Aggregation & Grouping
SELECT genre, COUNT(*) AS TotalBooks
FROM Books
GROUP BY genre
HAVING COUNT(*) > 1;
GO

-- 10. Subquery Example
SELECT title
FROM Books
WHERE book_id IN (
    SELECT book_id
    FROM Borrowing
    WHERE member_id = 1
);
GO

-- 11. Create View
CREATE VIEW BorrowedBooks AS
SELECT m.name, b.title, br.borrow_date
FROM Borrowing br
JOIN Members m ON br.member_id = m.member_id
JOIN Books b ON br.book_id = b.book_id;
GO

-- 12. Create Index
CREATE INDEX idx_genre ON Books(genre);
GO

-- 13. Transaction Example
BEGIN TRANSACTION;

UPDATE Books
SET copies_available = copies_available - 1
WHERE book_id = 2;

INSERT INTO Borrowing (member_id, book_id, borrow_date)
VALUES (1, 2, GETDATE());

COMMIT TRANSACTION;
GO

-- 14. Stored Procedure
CREATE PROCEDURE GetBooksByGenre
    @genreName NVARCHAR(50)
AS
BEGIN
    SELECT * FROM Books WHERE genre = @genreName;
END;
GO

-- 15. Trigger
CREATE TRIGGER DecreaseCopies
ON Borrowing
AFTER INSERT
AS
BEGIN
    UPDATE Books
    SET copies_available = copies_available - 1
    FROM Books b
    INNER JOIN inserted i ON b.book_id = i.book_id;
END;
GO

-- 16. Test Stored Procedure
EXEC GetBooksByGenre 'Fiction';
GO

-- 17. View Borrowed Books
SELECT * FROM BorrowedBooks;
GO
