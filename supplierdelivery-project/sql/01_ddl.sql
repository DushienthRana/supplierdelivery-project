-- ============================================================================
-- 01_ddl.sql: Oracle SQL Star-Schema DDL for Supplier Delivery Performance
-- ============================================================================

-- Drop existing tables if re-running
DROP TABLE fact_purchase_orders CASCADE CONSTRAINTS;
DROP TABLE dim_supplier CASCADE CONSTRAINTS;
DROP TABLE dim_date CASCADE CONSTRAINTS;

-- 1. Dimension Table: Suppliers
CREATE TABLE dim_supplier (
    supplier_id     VARCHAR2(20) PRIMARY KEY,
    supplier_name   VARCHAR2(100) NOT NULL,
    city            VARCHAR2(50),
    tier            VARCHAR2(20)
);

-- 2. Dimension Table: Date
CREATE TABLE dim_date (
    date_key        DATE PRIMARY KEY,
    year_num        NUMBER(4),
    quarter_num     NUMBER(1),
    month_num       NUMBER(2),
    month_name      VARCHAR2(15),
    day_of_week     VARCHAR2(15)
);

-- 3. Fact Table: Purchase Orders
CREATE TABLE fact_purchase_orders (
    order_id                VARCHAR2(30) PRIMARY KEY,
    supplier_id             VARCHAR2(20) REFERENCES dim_supplier(supplier_id),
    order_date              DATE REFERENCES dim_date(date_key),
    expected_delivery_date  DATE,
    actual_delivery_date    DATE,
    ordered_qty             NUMBER(10),
    delivered_qty           NUMBER(10),
    order_amount_inr        NUMBER(12, 2),
    delivery_status         VARCHAR2(20),
    delay_days_raw          NUMBER(5),
    late_days               NUMBER(5),
    is_on_time              NUMBER(1),
    fill_rate_pct           NUMBER(5, 2),
    is_in_full              NUMBER(1),
    is_otif                 NUMBER(1),
    shipment_category       VARCHAR2(40)
);

-- Indexes for Power BI query performance
CREATE INDEX idx_fact_supplier ON fact_purchase_orders(supplier_id);
CREATE INDEX idx_fact_order_date ON fact_purchase_orders(order_date);
