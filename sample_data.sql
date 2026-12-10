USE ecommerce_analytics;

INSERT INTO categories (category_name) VALUES
('Electronics'), ('Apparel'), ('Home & Kitchen'), ('Fitness'), ('Books');

INSERT INTO products (product_name, category_id, cost_price, selling_price) VALUES
('Wireless Earbuds', 1, 800.00, 1999.00),
('Mechanical Keyboard', 1, 1800.00, 3499.00),
('Cotton Oversized T-Shirt', 2, 250.00, 799.00),
('Denim Jacket', 2, 950.00, 2499.00),
('Air Fryer 4L', 3, 2500.00, 4999.00),
('Stainless Steel Bottle', 3, 200.00, 599.00),
('Yoga Mat 6mm', 4, 300.00, 899.00),
('Adjustable Dumbbells', 4, 1500.00, 3299.00),
('SQL Performance Tuning', 5, 350.00, 850.00),
('Data Analytics Handbook', 5, 300.00, 750.00);

INSERT INTO customers (full_name, email, city, state, registration_date) VALUES
('Aarav Sharma', 'aarav@example.com', 'Mumbai', 'Maharashtra', '2025-12-10'),
('Priya Patel', 'priya@example.com', 'Ahmedabad', 'Gujarat', '2025-12-18'),
('Rohan Verma', 'rohan@example.com', 'Bengaluru', 'Karnataka', '2026-01-05'),
('Sneha Iyer', 'sneha@example.com', 'Chennai', 'Tamil Nadu', '2026-01-14'),
('Kabir Mehta', 'kabir@example.com', 'Pune', 'Maharashtra', '2026-02-02'),
('Ananya Nair', 'ananya@example.com', 'Kochi', 'Kerala', '2026-02-19'),
('Vikram Singh', 'vikram@example.com', 'Delhi', 'Delhi', '2026-03-08'),
('Meera Joshi', 'meera@example.com', 'Jaipur', 'Rajasthan', '2026-03-22'),
('Dev Kapoor', 'dev@example.com', 'Hyderabad', 'Telangana', '2026-04-11'),
('Neha Gupta', 'neha@example.com', 'Kolkata', 'West Bengal', '2026-05-03');

INSERT INTO orders (customer_id, order_date, order_status) VALUES
(1, '2026-01-10', 'Completed'),
(2, '2026-01-18', 'Completed'),
(3, '2026-01-25', 'Returned'),
(1, '2026-02-08', 'Completed'),
(4, '2026-02-14', 'Completed'),
(5, '2026-02-20', 'Completed'),
(2, '2026-03-05', 'Completed'),
(6, '2026-03-12', 'Returned'),
(7, '2026-03-21', 'Completed'),
(1, '2026-04-04', 'Completed'),
(5, '2026-04-15', 'Completed'),
(8, '2026-04-22', 'Cancelled'),
(9, '2026-04-28', 'Completed'),
(3, '2026-05-06', 'Completed'),
(7, '2026-05-14', 'Returned'),
(10, '2026-05-25', 'Completed'),
(2, '2026-06-03', 'Completed'),
(4, '2026-06-15', 'Completed');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 1999.00), (1, 6, 2, 599.00),
(2, 5, 1, 4999.00),
(3, 4, 1, 2499.00),
(4, 2, 1, 3499.00),
(5, 3, 2, 799.00), (5, 7, 1, 899.00),
(6, 8, 1, 3299.00),
(7, 1, 2, 1999.00),
(8, 5, 1, 4999.00),
(9, 9, 1, 850.00), (9, 10, 1, 750.00),
(10, 4, 1, 2499.00),
(11, 2, 1, 3499.00), (11, 6, 1, 599.00),
(12, 3, 1, 799.00),
(13, 8, 1, 3299.00),
(14, 1, 1, 1999.00),
(15, 4, 1, 2499.00),
(16, 7, 2, 899.00), (16, 9, 1, 850.00),
(17, 5, 1, 4999.00),
(18, 2, 1, 3499.00);

INSERT INTO payments (order_id, payment_date, payment_method, amount, payment_status) VALUES
(1, '2026-01-10', 'UPI', 3197.00, 'Success'),
(2, '2026-01-18', 'Credit Card', 4999.00, 'Success'),
(3, '2026-01-25', 'Debit Card', 2499.00, 'Refunded'),
(4, '2026-02-08', 'UPI', 3499.00, 'Success'),
(5, '2026-02-14', 'Net Banking', 2497.00, 'Success'),
(6, '2026-02-20', 'Credit Card', 3299.00, 'Success'),
(7, '2026-03-05', 'UPI', 3998.00, 'Success'),
(8, '2026-03-12', 'Credit Card', 4999.00, 'Refunded'),
(9, '2026-03-21', 'UPI', 1600.00, 'Success'),
(10, '2026-04-04', 'UPI', 2499.00, 'Success'),
(11, '2026-04-15', 'Credit Card', 4098.00, 'Success'),
(12, '2026-04-22', 'Debit Card', 799.00, 'Failed'),
(13, '2026-04-28', 'Net Banking', 3299.00, 'Success'),
(14, '2026-05-06', 'UPI', 1999.00, 'Success'),
(15, '2026-05-14', 'Credit Card', 2499.00, 'Refunded'),
(16, '2026-05-25', 'UPI', 2648.00, 'Success'),
(17, '2026-06-03', 'Credit Card', 4999.00, 'Success'),
(18, '2026-06-15', 'UPI', 3499.00, 'Success');

INSERT INTO returns (order_id, product_id, return_date, reason) VALUES
(3, 4, '2026-02-01', 'Size did not fit'),
(8, 5, '2026-03-18', 'Damaged on arrival'),
(15, 4, '2026-05-20', 'Fabric quality issue');