create schema sales_data;

CREATE TABLE numbers (
    n INT PRIMARY KEY
);

SET cte_max_recursion_depth = 1000000;

INSERT INTO numbers (n)
WITH RECURSIVE seq AS (
  SELECT 0 AS n
  UNION ALL
  SELECT n + 1 FROM seq WHERE n < 999999
)
SELECT n FROM seq;

CREATE TABLE regions (
    region_id INT PRIMARY KEY AUTO_INCREMENT,
    region_name VARCHAR(100)
);

INSERT INTO regions(region_name)
SELECT CONCAT('Region ', n)
FROM numbers
LIMIT 10;

CREATE TABLE cities (
    city_id INT PRIMARY KEY AUTO_INCREMENT,
    city_name VARCHAR(100),
    region_id INT,
    FOREIGN KEY (region_id) REFERENCES regions(region_id)
);

INSERT INTO cities(city_name, region_id)
SELECT CONCAT('City ', n), (n % 10) + 1
FROM numbers
LIMIT 1000000;

CREATE TABLE stores (
    store_id INT PRIMARY KEY AUTO_INCREMENT,
    store_name VARCHAR(100),
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES cities(city_id)
);

INSERT INTO stores(store_name, city_id)
SELECT CONCAT('Store ', n), (n % 1000000) + 1
FROM numbers
LIMIT 100000;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    email VARCHAR(200),
    phone VARCHAR(20),
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES cities(city_id)
);

INSERT INTO customers(customer_name, email, phone, city_id)
SELECT 
    CONCAT('Customer ', n),
    CONCAT('customer', n, '@example.com'),
    CONCAT('9', LPAD(n % 9999999, 9, '0')),
    (n % 1000000) + 1
FROM numbers
LIMIT 1000000;

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(200),
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES cities(city_id)
);

INSERT INTO suppliers(supplier_name, city_id)
SELECT 
    CONCAT('Supplier ', n),
    (n % 1000000) + 1
FROM numbers
LIMIT 10000;

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100)
);

INSERT INTO categories(category_name)
SELECT CONCAT('Category ', n)
FROM numbers
LIMIT 50;

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(200),
    category_id INT,
    supplier_id INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

INSERT INTO products(product_name, category_id, supplier_id, unit_price)
SELECT 
    CONCAT('Product ', n),
    (n % 50) + 1,
    (n % 10000) + 1,
    (RAND()*90000)+500
FROM numbers
LIMIT 200000;

CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_name VARCHAR(200),
    store_id INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

INSERT INTO employees(employee_name, store_id)
SELECT 
    CONCAT('Employee ', n),
    (n % 100000) + 1
FROM numbers
LIMIT 100000;

CREATE TABLE sales_orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    store_id INT,
    employee_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

INSERT INTO sales_orders(customer_id, store_id, employee_id, order_date)
SELECT 
    (n % 1000000) + 1,
    (n % 100000) + 1,
    (n % 100000) + 1,
    DATE('2024-01-01') + INTERVAL (n % 365) DAY
FROM numbers
LIMIT 1000000;

CREATE TABLE sales_order_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES sales_orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO sales_order_items(order_id, product_id, quantity, unit_price)
SELECT
    (n % 1000000) + 1,
    (n % 200000) + 1,
    (n % 5) + 1,
    (RAND()*90000)+500
FROM numbers
LIMIT 5000000;

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    amount DECIMAL(10,2),
    payment_method VARCHAR(50),
    payment_date DATE,
    FOREIGN KEY (order_id) REFERENCES sales_orders(order_id)
);

INSERT INTO payments(order_id, amount, payment_method, payment_date)
SELECT
    (n % 1000000) + 1,
    (RAND()*100000)+500,
    ELT((n % 4) + 1, 'UPI', 'Cash', 'Card', 'Bank Transfer'),
    DATE('2024-01-01') + INTERVAL (n % 365) DAY
FROM numbers
LIMIT 1000000;

CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    store_id INT,
    stock_quantity INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

INSERT INTO inventory(product_id, store_id, stock_quantity)
SELECT
    (n % 200000) + 1,
    (n % 100000) + 1,
    (n % 500) + 1
FROM numbers
LIMIT 200000;

CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    shipment_date DATE,
    delivery_status VARCHAR(50),
    FOREIGN KEY (order_id) REFERENCES sales_orders(order_id)
);

INSERT INTO shipments(order_id, shipment_date, delivery_status)
SELECT
    (n % 1000000) + 1,
    DATE('2024-01-01') + INTERVAL (n % 365) DAY,
    ELT((n % 3)+1, 'Delivered', 'In Transit', 'Processing')
FROM numbers
LIMIT 1000000;

CREATE TABLE discounts (
    discount_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    discount_percent DECIMAL(5,2),
    valid_until DATE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO discounts(product_id, discount_percent, valid_until)
SELECT
    (n % 200000) + 1,
    (n % 20) + 1,
    DATE('2025-01-01') + INTERVAL (n % 90) DAY
FROM numbers
LIMIT 200000;

CREATE TABLE returns (
    return_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    return_reason VARCHAR(255),
    return_date DATE,
    FOREIGN KEY (order_id) REFERENCES sales_orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO returns(order_id, product_id, return_reason, return_date)
SELECT
    (n % 1000000) + 1,
    (n % 200000) + 1,
    CONCAT('Reason ', n),
    DATE('2024-01-01') + INTERVAL (n % 365) DAY
FROM numbers
LIMIT 200000;
