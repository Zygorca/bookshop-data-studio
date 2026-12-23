PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    city TEXT NOT NULL,
    joined_date TEXT NOT NULL
);

CREATE TABLE books (
    book_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    category TEXT NOT NULL,
    price REAL NOT NULL CHECK (price > 0),
    stock INTEGER NOT NULL CHECK (stock >= 0)
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date TEXT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

CREATE TABLE order_items (
    order_id INTEGER NOT NULL,
    book_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price REAL NOT NULL,
    PRIMARY KEY (order_id, book_id),
    FOREIGN KEY (order_id) REFERENCES orders (order_id),
    FOREIGN KEY (book_id) REFERENCES books (book_id)
);

INSERT INTO customers VALUES
(1, 'Thandi Mokoena', 'Johannesburg', '2025-01-15'),
(2, 'Sipho Dlamini', 'Durban', '2025-02-03'),
(3, 'Lerato Nkosi', 'Cape Town', '2025-02-20'),
(4, 'Pieter van Wyk', 'Bloemfontein', '2025-03-11'),
(5, 'Aisha Patel', 'Durban', '2025-04-02'),
(6, 'Kagiso Molefe', 'Johannesburg', '2025-05-19'),
(7, 'Naledi Khumalo', 'Cape Town', '2025-06-08'),
(8, 'Johan Botha', 'Gqeberha', '2025-07-25');

INSERT INTO books VALUES
(1, 'The Quiet Garden', 'M. Adams', 'Fiction', 189.00, 25),
(2, 'River of Stars', 'L. Okoye', 'Fiction', 210.00, 18),
(3, 'Python for Beginners', 'S. Roberts', 'Technology', 349.00, 12),
(4, 'Data Stories', 'K. Singh', 'Technology', 399.00, 9),
(5, 'Cooking at Home', 'A. Jacobs', 'Cooking', 275.00, 15),
(6, 'Simple Sauces', 'A. Jacobs', 'Cooking', 230.00, 0),
(7, 'Ancient Kingdoms', 'T. Mbeki', 'History', 320.00, 10),
(8, 'A Short History of Maps', 'R. Clarke', 'History', 295.00, 7),
(9, 'Sketching Basics', 'N. Lopez', 'Art', 260.00, 20),
(10, 'Colour and Light', 'N. Lopez', 'Art', 310.00, 14);

INSERT INTO orders VALUES
(1, 1, '2025-08-02'), (2, 2, '2025-08-05'), (3, 3, '2025-08-12'),
(4, 1, '2025-08-20'), (5, 4, '2025-09-01'), (6, 5, '2025-09-07'),
(7, 3, '2025-09-15'), (8, 6, '2025-09-22'), (9, 2, '2025-10-03'),
(10, 7, '2025-10-11'), (11, 1, '2025-10-25'), (12, 5, '2025-11-04');

INSERT INTO order_items VALUES
(1, 1, 2, 189.00), (1, 3, 1, 349.00), (2, 5, 1, 275.00),
(3, 9, 2, 260.00), (3, 10, 1, 310.00), (4, 4, 1, 399.00),
(5, 7, 1, 320.00), (5, 8, 1, 295.00), (6, 2, 1, 210.00),
(6, 5, 2, 275.00), (7, 3, 1, 349.00), (7, 4, 1, 399.00),
(8, 1, 1, 189.00), (9, 6, 2, 230.00), (9, 9, 1, 260.00),
(10, 10, 2, 310.00), (11, 3, 2, 349.00), (11, 2, 1, 210.00),
(12, 7, 1, 320.00), (12, 8, 2, 295.00);
