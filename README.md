# 🛒 E-commerce Database Schema (MySQL)

## 📌 Overview
This project contains a **MySQL schema** for a complete **E-commerce / Order Management System**.  
It is designed to demonstrate good practices in **relational database design**, including **normalization, constraints, indexing, and relationships**.  

The schema is implemented in [`ecommerce_schema.sql`](./ecommerce_schema.sql).

---

## 🗂️ Database Features
- ✅ Supports **Users, Addresses, Products, Categories, Orders, Payments, and Reviews**
- ✅ Implements **One-to-One, One-to-Many, and Many-to-Many relationships**
- ✅ Enforces **data integrity** with `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE`, and `CHECK` constraints
- ✅ Includes **sample seed data** for quick testing
- ✅ Compatible with **MySQL 5.7+ / 8.0+**

---

## 🏗️ Schema Design

### **Entities & Relationships**
- **Users** 👤  
  - Customers with basic profile info.  
  - Can have **multiple addresses** and **many orders**.  

- **Addresses** 📍  
  - Linked to users (One-to-Many).  
  - Can be used for **shipping** or **billing** in orders.  

- **Categories** 🏷️  
  - Products are grouped into categories.  
  - Supports **subcategories** via a self-referencing relationship.  

- **Products** 📦  
  - Belongs to a category.  
  - Can have multiple images.  
  - Reviewed by users.  

- **Orders & Order Items** 🛍️  
  - Orders belong to users and reference addresses.  
  - `order_items` table handles Many-to-Many relationship between Orders and Products.  

- **Payments** 💳  
  - One payment record per order (extendable for multiple).  

- **Product Reviews** ⭐  
  - Users can leave **one review per product**.  

---

## 🔑 Key Constraints & Integrity Rules
- `users.email` → must be **unique**
- `products.sku` → must be **unique**
- `order_items` → composite primary key `(order_id, product_id)`
- `CHECK` constraints on prices, quantities, and ratings
- Cascading deletes where appropriate (e.g., deleting a product removes its images and reviews)

---

## ⚡ Quick Start

### 1️⃣ Setup Database
```sql
-- Run this inside MySQL Workbench or CLI
SOURCE ecommerce_schema.sql;
SHOW TABLES;
DESCRIBE users;
DESCRIBE orders;


-- Get all products with their categories
SELECT p.name, c.name AS category
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id;

-- List all orders with user details
SELECT o.order_id, u.first_name, u.last_name, o.total_amount, o.order_status
FROM orders o
JOIN users u ON o.user_id = u.user_id;

Files in this Project

ecommerce_schema.sql → Full SQL schema + seed data

README.md → Documentation (this file)

🚀 Future Enhancements

Add admin roles for product management

Support multiple payments per order

Implement stored procedures & triggers for order status updates

Add views for reporting (e.g., total sales per category)

👩🏽‍💻 Author
Nana Yaa ✨

Final Year Electrical Engineering Student | Passionate about Databases & Systems Design