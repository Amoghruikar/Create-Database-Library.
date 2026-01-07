CREATE DATABASE library;
USE library; 

-- Table for Books
CREATE TABLE Books (
    BookID INT PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(100),
    PublishedYear INT,
    AvailableCopies INT
);

-- Table for Members
CREATE TABLE Members (
    MemberID INT PRIMARY KEY,
    Name VARCHAR(100),
    JoinDate DATE
);

-- Table for Borrowed Books
CREATE TABLE BorrowedBooks (
    BorrowID INT PRIMARY KEY,
    BookID INT,
    MemberID INT,
    BorrowDate DATE,
    DueDate DATE,
    ReturnDate DATE,
    FOREIGN KEY (BookID) REFERENCES Books(BookID),
    FOREIGN KEY (MemberID) REFERENCES Members(MemberID)
);

-- Insert books
INSERT INTO Books VALUES
(1, 'The Great Gatsby', 'F. Scott Fitzgerald', 1925, 3),
(2, '1984', 'George Orwell', 1949, 5),
(3, 'To Kill a Mockingbird', 'Harper Lee', 1960, 2);

-- Insert members
INSERT INTO Members VALUES
(101, 'Alice Johnson', '2023-01-15'),
(102, 'Bob Smith', '2023-02-10'),
(103, 'Charlie Brown', '2023-03-05');

-- Insert borrowed books
INSERT INTO BorrowedBooks VALUES
(1001, 1, 101, '2023-09-01', '2023-09-10', NULL),  
(1002, 2, 102, '2023-09-05', '2023-09-15', '2023-09-12'), 
(1003, 3, 103, '2023-09-08', '2023-09-18', NULL);   

SELECT b.Title, m.Name, bb.DueDate
FROM BorrowedBooks bb
JOIN Books b ON bb.BookID = b.BookID
JOIN Members m ON bb.MemberID = m.MemberID
WHERE bb.ReturnDate IS NULL 
AND bb.DueDate < CURRENT_DATE;

SELECT m.Name, COUNT(bb.BorrowID) AS TotalBorrowed
FROM Members m
LEFT JOIN BorrowedBooks bb ON m.MemberID = bb.MemberID
GROUP BY m.Name;


-- Q1.List all books with their title, author, and available copies.
SELECT Title, Author, AvailableCopies
FROM Books;

-- Q2.Show all members who joined after 2023-02-01.
SELECT *
FROM Members
WHERE JoinDate > '2023-02-01';

-- Q3.Display all books that were published before the year 1950.
SELECT *
FROM Books
WHERE PublishedYear < 1950;

-- Q4.Find the details of all books borrowed by Alice Johnson.
SELECT b.Title, b.Author, bb.BorrowDate, bb.DueDate, bb.ReturnDate
FROM BorrowedBooks bb
JOIN Books b ON bb.BookID = b.BookID
JOIN Members m ON bb.MemberID = m.MemberID
WHERE m.Name = 'Alice Johnson';

-- Q5.Show all borrowed books that have not yet been returned.
SELECT b.Title, m.Name, bb.BorrowDate
FROM BorrowedBooks bb
JOIN Books b ON bb.BookID = b.BookID
JOIN Members m ON bb.MemberID = m.MemberID
WHERE bb.ReturnDate IS NULL;



-- Q6.Find the due date of the book titled 1984.
SELECT bb.DueDate
FROM BorrowedBooks bb
JOIN Books b ON bb.BookID = b.BookID
WHERE b.Title = '1984';

-- Q7.Count how many books are currently borrowed by each member.
SELECT m.Name, COUNT(bb.BorrowID) AS TotalBorrowed
FROM Members m
LEFT JOIN BorrowedBooks bb ON m.MemberID = bb.MemberID
WHERE bb.ReturnDate IS NULL
GROUP BY m.Name;

-- Q8.Find members who have not borrowed any books.
SELECT m.Name
FROM Members m
LEFT JOIN BorrowedBooks bb ON m.MemberID = bb.MemberID
WHERE bb.BorrowID IS NULL;

-- Q9.Show the top 3 most recently joined members.
SELECT *
FROM Members
ORDER BY JoinDate DESC
LIMIT 3;

-- Q10.List all books that have fewer than 3 available copies.
SELECT *
FROM Books
WHERE AvailableCopies < 3;

-- Q11.Find the number of books borrowed but not yet returned.
SELECT COUNT(*) AS NotReturned
FROM BorrowedBooks
WHERE ReturnDate IS NULL;

-- Q12.Show books that are currently overdue (ReturnDate IS NULL and DueDate < today).
SELECT b.Title, m.Name, bb.DueDate
FROM BorrowedBooks bb
JOIN Books b ON bb.BookID = b.BookID
JOIN Members m ON bb.MemberID = m.MemberID
WHERE bb.ReturnDate IS NULL
AND bb.DueDate < CURRENT_DATE;


-- Q13.Find the most borrowed book (title + borrow count).
SELECT b.Title, COUNT(bb.BorrowID) AS BorrowCount
FROM BorrowedBooks bb
JOIN Books b ON bb.BookID = b.BookID
GROUP BY b.Title
ORDER BY BorrowCount DESC
LIMIT 1;

-- Q14.Find the member who borrowed the most books.
SELECT m.Name, COUNT(bb.BorrowID) AS TotalBorrowed
FROM BorrowedBooks bb
JOIN Members m ON bb.MemberID = m.MemberID
GROUP BY m.Name
ORDER BY TotalBorrowed DESC
LIMIT 1;

-- Q15.Show the total number of books borrowed in September 2023.
SELECT COUNT(*) AS TotalBorrowed
FROM BorrowedBooks
WHERE MONTH(BorrowDate) = 9 AND YEAR(BorrowDate) = 2023;

-- Q16.Find members who returned books before the due date.
SELECT m.Name, b.Title, bb.BorrowDate, bb.ReturnDate, bb.DueDate
FROM BorrowedBooks bb
JOIN Members m ON bb.MemberID = m.MemberID
JOIN Books b ON bb.BookID = b.BookID
WHERE bb.ReturnDate IS NOT NULL
AND bb.ReturnDate < bb.DueDate;

-- Q17.Show books that have never been borrowed.
SELECT b.Title
FROM Books b
LEFT JOIN BorrowedBooks bb ON b.BookID = bb.BookID
WHERE bb.BorrowID IS NULL;

-- Q18.Calculate the average number of days a book is borrowed (ReturnDate - BorrowDate).
SELECT AVG(DATEDIFF(bb.ReturnDate, bb.BorrowDate)) AS AvgBorrowDays
FROM BorrowedBooks bb
WHERE bb.ReturnDate IS NOT NULL;

-- Q19.Show all members and the titles of books they borrowed, ordered by BorrowDate.
SELECT m.Name, b.Title, bb.BorrowDate
FROM BorrowedBooks bb
JOIN Members m ON bb.MemberID = m.MemberID
JOIN Books b ON bb.BookID = b.BookID
ORDER BY bb.BorrowDate;

-- Q20.Generate a report: Member Name, Book Title, BorrowDate, DueDate, ReturnDate (NULL if not returned).
SELECT m.Name AS MemberName, b.Title AS BookTitle, 
       bb.BorrowDate, bb.DueDate, bb.ReturnDate
FROM BorrowedBooks bb
JOIN Members m ON bb.MemberID = m.MemberID
JOIN Books b ON bb.BookID = b.BookID
ORDER BY m.Name;
