-- E-Commerce Database Schema
-- Purpose: Create database structure for sales analytics
-- Author: Koushik Babu Guduru

-- Create Tables
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    city VARCHAR(50),
    country VARCHAR(50),
    join_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    stock_quantity INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_amount DECIMAL(12, 2) NOT NULL,
    order_status VARCHAR(20) DEFAULT 'Completed',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    line_total DECIMAL(12, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Sample Data Insertion
INSERT INTO categories (category_name, description) VALUES
('Electronics', 'Electronic devices and gadgets'),
('Clothing', 'Apparel and fashion items'),
('Home & Garden', 'Household and garden products'),
('Sports', 'Sports equipment and gear'),
('Books', 'Books and publications');

INSERT INTO products (product_name, category_id, unit_price, stock_quantity) VALUES
('Laptop', 1, 899.99, 50),
('Smartphone', 1, 599.99, 75),
('Wireless Headphones', 1, 149.99, 120),
('T-Shirt', 2, 29.99, 200),
('Jeans', 2, 79.99, 150),
('Running Shoes', 2, 99.99, 100),
('Coffee Maker', 3, 49.99, 80),
('Desk Lamp', 3, 39.99, 110),
('Yoga Mat', 4, 24.99, 90),
('Dumbbells Set', 4, 199.99, 40),
('Data Science Handbook', 5, 45.99, 60),
('SQL Mastery Guide', 5, 54.99, 50);

INSERT INTO customers (customer_name, email, city, country, join_date) VALUES
('John Smith', 'john@example.com', 'London', 'UK', '2024-01-15'),
('Sarah Johnson', 'sarah@example.com', 'Manchester', 'UK', '2024-02-20'),
('Michael Brown', 'michael@example.com', 'Birmingham', 'UK', '2024-03-10'),
('Emily Davis', 'emily@example.com', 'Leeds', 'UK', '2024-04-05'),
('David Wilson', 'david@example.com', 'Glasgow', 'UK', '2024-01-25'),
('Jessica Garcia', 'jessica@example.com', 'Liverpool', 'UK', '2024-05-01'),
('Robert Martinez', 'robert@example.com', 'Bristol', 'UK', '2024-06-15'),
('Lisa Anderson', 'lisa@example.com', 'Edinburgh', 'UK', '2024-02-10');

INSERT INTO orders (customer_id, order_date, order_amount, order_status) VALUES
(1, '2024-06-01', 1549.97, 'Completed'),
(1, '2024-07-15', 299.97, 'Completed'),
(2, '2024-06-10', 899.99, 'Completed'),
(2, '2024-07-20', 149.99, 'Completed'),
(3, '2024-06-05', 1199.98, 'Completed'),
(3, '2024-08-01', 79.99, 'Completed'),
(4, '2024-06-20', 449.98, 'Completed'),
(5, '2024-07-01', 699.98, 'Completed'),
(5, '2024-08-10', 249.99, 'Completed'),
(6, '2024-06-15', 399.99, 'Completed'),
(7, '2024-07-25', 1299.97, 'Completed'),
(8, '2024-08-05', 199.99, 'Completed'),
(1, '2024-08-20', 499.99, 'Completed'),
(4, '2024-08-25', 349.99, 'Completed');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 899.99),
(1, 3, 1, 149.99),
(1, 3, 1, 149.99),
(2, 4, 5, 29.99),
(2, 5, 3, 79.99),
(3, 2, 1, 599.99),
(3, 7, 5, 49.99),
(4, 3, 1, 149.99),
(5, 1, 1, 899.99),
(5, 10, 1, 199.99),
(5, 6, 1, 99.99),
(6, 8, 3, 39.99),
(7, 4, 10, 29.99),
(7, 9, 5, 24.99),
(8, 11, 2, 45.99),
(8, 12, 2, 54.99),
(9, 7, 8, 49.99),
(9, 8, 1, 39.99),
(10, 2, 1, 599.99),
(11, 1, 1, 899.99),
(11, 3, 2, 149.99),
(11, 6, 2, 99.99),
(12, 5, 3, 79.99),
(13, 4, 15, 29.99),
(13, 9, 2, 24.99),
(14, 10, 1, 199.99);

-- Create Indexes for Performance
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_products_category ON products(category_id);

SELECT 'Database schema created successfully!' AS status;
