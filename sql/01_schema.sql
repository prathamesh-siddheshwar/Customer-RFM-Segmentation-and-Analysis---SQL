-- ============================================
-- RFM Customer Segmentation Project
-- File: 01_schema.sql
-- Database: rfm_project
-- Description: Table definitions with explicit
--              primary and foreign key syntax
-- ============================================


-- ============================================
-- Table 1: Customers
-- Root table — no foreign keys
-- ============================================
CREATE TABLE customers (
    customer_id              VARCHAR(50),
    customer_unique_id       VARCHAR(50)  NOT NULL,
    customer_zip_code_prefix VARCHAR(10),
    customer_city            VARCHAR(100),
    customer_state           VARCHAR(5),

    PRIMARY KEY (customer_id)
);


-- ============================================
-- Table 2: Orders
-- Links to customers via customer_id
-- ============================================
CREATE TABLE orders (
    order_id                      VARCHAR(50),
    customer_id                   VARCHAR(50),
    order_status                  VARCHAR(20),
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,

    PRIMARY KEY (order_id),

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- ============================================
-- Table 3: Order Items
-- One order can have multiple items
-- So primary key is TWO columns combined
-- Links to orders via order_id
-- ============================================
CREATE TABLE order_items (
    order_id            VARCHAR(50),
    order_item_id       INTEGER,
    product_id          VARCHAR(50),
    seller_id           VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10,2),
    freight_value       NUMERIC(10,2),

    PRIMARY KEY (order_id, order_item_id),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);


-- ============================================
-- Table 4: Order Payments
-- One order can have multiple payment rows
-- So primary key is TWO columns combined
-- Links to orders via order_id
-- ============================================
CREATE TABLE order_payments (
    order_id             VARCHAR(50),
    payment_sequential   INTEGER,
    payment_type         VARCHAR(20),
    payment_installments INTEGER,
    payment_value        NUMERIC(10,2),

    PRIMARY KEY (order_id, payment_sequential),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);