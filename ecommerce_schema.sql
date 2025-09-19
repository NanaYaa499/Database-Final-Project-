-- ecommerce_schema.sql
-- MySQL schema for an E-commerce / Order Management system
-- Contains: CREATE DATABASE, CREATE TABLEs, constraints, indexes


/* DROP existing database if you want a fresh start (optional) */
DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;

-- Table: users (customers)
-- One user can have many orders and many addresses
CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL, -- store hashed password
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  phone VARCHAR(30),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Table: addresses
-- One user can have multiple addresses (one-to-many)
CREATE TABLE addresses (
  address_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  label VARCHAR(50), -- e.g., 'Home', 'Office'
  street VARCHAR(255) NOT NULL,
  city VARCHAR(100) NOT NULL,
  state VARCHAR(100),
  postal_code VARCHAR(20),
  country VARCHAR(100) NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Table: categories
-- Product categories (self-referencing for subcategories)
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  parent_id INT DEFAULT NULL,
  description TEXT,
  FOREIGN KEY (parent_id) REFERENCES categories(category_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Table: products
CREATE TABLE products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(64) NOT NULL UNIQUE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  stock INT NOT NULL DEFAULT 0,
  category_id INT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Index to help search by name
CREATE INDEX idx_products_name ON products(name(50));

-- Table: product_images (one product -> many images)
CREATE TABLE product_images (
  image_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  url VARCHAR(512) NOT NULL,
  alt_text VARCHAR(255),
  is_primary BOOLEAN DEFAULT FALSE,
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Table: orders
-- One order belongs to one user and optionally uses an address
CREATE TABLE orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  shipping_address_id INT NULL,
  billing_address_id INT NULL,
  order_status ENUM('pending','paid','shipped','delivered','cancelled','refunded') NOT NULL DEFAULT 'pending',
  total_amount DECIMAL(12,2) NOT NULL CHECK (total_amount >= 0),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
  FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id) ON DELETE SET NULL,
  FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Table: order_items (many-to-many between orders and products)
-- Composite PK ensures uniqueness per (order_id, product_id)
CREATE TABLE order_items (
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Table: payments (one-to-one-ish with orders; an order may have many payments but typically one)
CREATE TABLE payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL UNIQUE, -- enforce one recorded payment per order in this design (change if multiple payments allowed)
  payment_method ENUM('card','paypal','bank_transfer','cash_on_delivery') NOT NULL,
  payment_status ENUM('initiated','completed','failed','refunded') NOT NULL DEFAULT 'initiated',
  amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
  transaction_reference VARCHAR(255),
  paid_at DATETIME,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Table: product_reviews
-- One user can leave many reviews for different products
CREATE TABLE product_reviews (
  review_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  user_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  title VARCHAR(255),
  body TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY ux_product_user (product_id, user_id), -- one review per user per product
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Sample seed data (optional, helpful for testing)
INSERT INTO categories (name, description) VALUES
  ('Electronics', 'Electronic devices and accessories'),
  ('Computers', 'Desktops and laptops'),
  ('Accessories', 'Computer accessories and peripherals');

INSERT INTO products (sku, name, description, price, stock, category_id) VALUES
  ('SKU-LAP-001','Super Laptop','14 inch laptop, 8GB RAM, 256GB SSD', 799.99, 10, 2),
  ('SKU-MOU-001','Wireless Mouse','Ergonomic wireless mouse', 19.99, 100, 3),
  ('SKU-PHN-001','Smart Phone','5.5 inch smartphone, 64GB', 299.99, 50, 1);

INSERT INTO users (email, password_hash, first_name, last_name, phone) VALUES
  ('alice@example.com','$2b$...','Alice','Adams','+233123456789'),
  ('bob@example.com','$2b$...','Bob','Brown','+233987654321');

INSERT INTO addresses (user_id, label, street, city, state, postal_code, country) VALUES
  (1,'Home','12 Church St','Accra','Greater Accra','00000','Ghana'),
  (2,'Home','4 Market Rd','Kumasi','Ashanti','00001','Ghana');

-- Create an order for Alice
INSERT INTO orders (user_id, shipping_address_id, billing_address_id, total_amount, order_status)
VALUES (1, 1, 1, 819.98, 'paid');

-- Insert order items (order_id will likely be 1)
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
  (1, 1, 1, 799.99),
  (1, 2, 1, 19.99);

-- Payment record for the order
INSERT INTO payments (order_id, payment_method, payment_status, amount, transaction_reference, paid_at)
VALUES (1, 'card', 'completed', 819.98, 'TXN123456', NOW());

-- End of schema
