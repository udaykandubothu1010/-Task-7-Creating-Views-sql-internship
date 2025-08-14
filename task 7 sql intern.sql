USE ecommerce_db;
-- 2. Create Tables
CREATE TABLE IF NOT EXISTS Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    address TEXT
);

CREATE TABLE IF NOT EXISTS Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    description TEXT,
    price DECIMAL(10,2),
    stock_quantity INT
);

CREATE TABLE IF NOT EXISTS Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    status VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE IF NOT EXISTS OrderItem (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

CREATE TABLE IF NOT EXISTS Payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    payment_date DATE,
    amount DECIMAL(10,2),
    payment_method VARCHAR(50),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);

-- 3. Insert Sample Data (Uday, Prem, Chandu)
INSERT INTO Customer (name, email, phone, address) VALUES
('Uday', 'uday@example.com', '9876543210', 'Vijayawada'),
('Prem', 'prem@example.com', '9123456780', 'Hyderabad'),
('Chandu', 'chandu@example.com', '9001234567', 'Vizag');

INSERT INTO Product (name, description, price, stock_quantity) VALUES
('Laptop', 'Dell Inspiron 14"', 55000.00, 10),
('Mobile', 'Samsung Galaxy M14', 18000.00, 25),
('Keyboard', 'Wireless Logitech Keyboard', 1200.00, 50);

INSERT INTO Orders (customer_id, order_date, status) VALUES
(1, '2025-08-05', 'Pending'),
(2, '2025-08-04', 'Shipped'),
(3, '2025-08-03', 'Delivered');

INSERT INTO OrderItem (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 55000.00),
(1, 3, 2, 1200.00),
(2, 2, 1, 18000.00),
(3, 1, 1, 55000.00);

INSERT INTO Payment (order_id, payment_date, amount, payment_method) VALUES
(2, '2025-08-04', 18000.00, 'UPI'),
(3, '2025-08-03', 55000.00, 'Credit Card');

-- 4. Create Views

-- View 1: Customer Full Order Details
CREATE OR REPLACE VIEW customer_full_order_details AS
SELECT 
    c.customer_id,
    c.name AS customer_name,
    o.order_id,
    o.order_date,
    o.status,
    p.name AS product_name,
    oi.quantity,
    oi.price,
    (oi.quantity * oi.price) AS total_item_price
FROM Customer c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderItem oi ON o.order_id = oi.order_id
JOIN Product p ON oi.product_id = p.product_id;

-- View 2: Pending Orders Only
CREATE OR REPLACE VIEW pending_orders AS
SELECT 
    o.order_id,
    c.name AS customer_name,
    o.order_date,
    o.status
FROM Orders o
JOIN Customer c ON o.customer_id = c.customer_id
WHERE o.status = 'Pending';

-- View 3: High Value Customers
CREATE OR REPLACE VIEW high_value_customers AS
SELECT 
    c.customer_id,
    c.name,
    SUM(oi.price * oi.quantity) AS total_spent
FROM Customer c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderItem oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.name
HAVING total_spent > 20000;

-- 5. Test the Views
SELECT * FROM customer_full_order_details;
SELECT * FROM pending_orders;
SELECT * FROM high_value_customers;
