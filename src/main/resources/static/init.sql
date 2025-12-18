-- Use utf8mb4 and InnoDB for reliable Unicode & transactional safety
CREATE DATABASE IF NOT EXISTS retail CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE retail;

-- ------------------------------------------------------------
-- SETTINGS / UTILS
-- ------------------------------------------------------------
SET sql_mode = 'STRICT_ALL_TABLES,NO_AUTO_VALUE_ON_ZERO';
-- (Enable strict mode for safer inserts)

-- ------------------------------------------------------------
-- COMPANY / SYSTEM SETTINGS
-- ------------------------------------------------------------
CREATE TABLE company (
                         company_id INT PRIMARY KEY AUTO_INCREMENT,
                         name VARCHAR(255),
                         address TEXT,
                         phone VARCHAR(50),
                         email VARCHAR(255),
                         tax_registration_no VARCHAR(100),
                         currency_code CHAR(3) DEFAULT 'LKR',
                         created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- USERS, ROLES, PERMISSIONS (RBAC)
-- ------------------------------------------------------------
CREATE TABLE users (
                       user_id INT PRIMARY KEY AUTO_INCREMENT,
                       fname VARCHAR(100),
                       lname VARCHAR(100),
                       email VARCHAR(255) UNIQUE,
                       password_hash VARCHAR(255),
                       is_active TINYINT(1) DEFAULT 1,
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       last_login TIMESTAMP NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE roles (
                       role_id INT PRIMARY KEY AUTO_INCREMENT,
                       role_name VARCHAR(100) NOT NULL UNIQUE,
                       description VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE permissions (
                             permission_id INT PRIMARY KEY AUTO_INCREMENT,
                             permission_key VARCHAR(150) NOT NULL UNIQUE, -- e.g. 'product.create', 'bill.view'
                             description VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE role_permission (
                                 role_permission_id INT PRIMARY KEY AUTO_INCREMENT,
                                 role_id INT NOT NULL,
                                 permission_id INT NOT NULL,
                                 FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE,
                                 FOREIGN KEY (permission_id) REFERENCES permissions(permission_id) ON DELETE CASCADE,
                                 UNIQUE (role_id, permission_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE user_role (
                           user_role_id INT PRIMARY KEY AUTO_INCREMENT,
                           user_id INT NOT NULL,
                           role_id INT NOT NULL,
                           FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
                           FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE,
                           UNIQUE (user_id, role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Index helper
CREATE INDEX idx_user_role_user ON user_role(user_id);
CREATE INDEX idx_user_role_role ON user_role(role_id);

-- ------------------------------------------------------------
-- CORE MASTER TABLES (Product, Category, Brand)
-- ------------------------------------------------------------
CREATE TABLE category (
                          category_id INT PRIMARY KEY AUTO_INCREMENT,
                          category_name VARCHAR(255) NOT NULL UNIQUE,
                          parent_id INT NULL,
                          FOREIGN KEY (parent_id) REFERENCES category(category_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE brand (
                       brand_id INT PRIMARY KEY AUTO_INCREMENT,
                       brand_name VARCHAR(255) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE product (
                         product_id INT PRIMARY KEY AUTO_INCREMENT,
                         barcode VARCHAR(255) UNIQUE,
                         product_name VARCHAR(255) NOT NULL,
                         description TEXT,
                         image_url VARCHAR(512),
                         unit VARCHAR(20) DEFAULT 'pcs',                -- default selling unit
                         base_unit VARCHAR(20) DEFAULT 'pcs',           -- smallest unit for conversion
                         category_id INT,
                         brand_id INT,
                         has_serial TINYINT(1) DEFAULT 0,               -- 1 if serialized items
                         created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                         is_active TINYINT(1) DEFAULT 1,
                         FOREIGN KEY (category_id) REFERENCES category(category_id) ON DELETE SET NULL,
                         FOREIGN KEY (brand_id) REFERENCES brand(brand_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_product_category ON product(category_id);
CREATE INDEX idx_product_brand ON product(brand_id);

-- ------------------------------------------------------------
-- UNIT CONVERSION (e.g., carton -> pcs)
-- ------------------------------------------------------------
CREATE TABLE unit_conversion (
                                 convert_id INT PRIMARY KEY AUTO_INCREMENT,
                                 product_id INT NOT NULL,
                                 from_unit VARCHAR(50) NOT NULL,
                                 to_unit VARCHAR(50) NOT NULL,
                                 factor DECIMAL(20,6) NOT NULL,   -- multiply from_unit * factor = to_unit
                                 FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE,
                                 UNIQUE (product_id, from_unit, to_unit)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- PRODUCT BATCHES (MFG / EXP) & SERIALS
-- ------------------------------------------------------------
CREATE TABLE product_batch (
                               batch_id INT PRIMARY KEY AUTO_INCREMENT,
                               product_id INT NOT NULL,
                               batch_no VARCHAR(255) NOT NULL,
                               mfg_date DATE,
                               exp_date DATE,
                               cost DECIMAL(18,4) DEFAULT 0.0000,
                               created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                               FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE,
                               UNIQUE (product_id, batch_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_batch_product ON product_batch(product_id);
CREATE INDEX idx_batch_exp ON product_batch(exp_date);

-- ------------------------------------------------------------
-- PRICE & PRICE HISTORY
-- ------------------------------------------------------------
CREATE TABLE price (
                       price_id INT PRIMARY KEY AUTO_INCREMENT,
                       product_id INT NOT NULL,
                       retail_price DECIMAL(18,4),
                       wholesale_price DECIMAL(18,4),
                       credit_price DECIMAL(18,4),
                       online_price DECIMAL(18,4),
                       effective_from DATE,
                       effective_to DATE,
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_price_product ON price(product_id);

-- ------------------------------------------------------------
-- STOCK LEDGER (Every stock movement: FIFO-friendly)
-- reference_type: GOODS_IN (GRN), SALE_OUT (Bill), RETURN_IN, ADJUST
-- reference_id points to relevant table id (goods_no, bill_no, etc.)
-- ------------------------------------------------------------
CREATE TABLE stock_ledger (
                              ledger_id INT PRIMARY KEY AUTO_INCREMENT,
                              product_id INT NOT NULL,
                              batch_id INT NULL, -- if stocked by batch
                              warehouse_id INT NULL, -- optional for multi-warehouse
                              reference_type ENUM('GOODS_IN','SALE_OUT','PURCHASE_RETURN','SALES_RETURN','ADJUST') NOT NULL,
                              reference_id INT NULL,
                              qty_change DECIMAL(18,4) NOT NULL, -- positive for IN, negative for OUT
                              unit VARCHAR(20) DEFAULT 'pcs',
                              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                              FOREIGN KEY (product_id) REFERENCES product(product_id),
                              FOREIGN KEY (batch_id) REFERENCES product_batch(batch_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_ledger_product ON stock_ledger(product_id);
CREATE INDEX idx_ledger_batch ON stock_ledger(batch_id);
CREATE INDEX idx_ledger_ref ON stock_ledger(reference_type, reference_id);

-- ------------------------------------------------------------
-- STOCK (current aggregated balances, per batch & product)
-- ------------------------------------------------------------
CREATE TABLE stock (
                       stock_id INT PRIMARY KEY AUTO_INCREMENT,
                       product_id INT NOT NULL,
                       batch_id INT NULL,
                       warehouse_id INT NULL,
                       quantity DECIMAL(18,4) DEFAULT 0,
                       last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                       FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE,
                       FOREIGN KEY (batch_id) REFERENCES product_batch(batch_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE UNIQUE INDEX ux_stock_product_batch_warehouse ON stock(product_id, batch_id, warehouse_id);

-- ------------------------------------------------------------
-- SUPPLIER & CUSTOMER
-- ------------------------------------------------------------
CREATE TABLE supplier (
                          supplier_id INT PRIMARY KEY AUTO_INCREMENT,
                          supplier_name VARCHAR(255) NOT NULL,
                          rep_name VARCHAR(255),
                          max_check_days INT DEFAULT 0, -- allowed check validity / credit days
                          address TEXT,
                          phone_number VARCHAR(50),
                          email VARCHAR(255),
                          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE customer (
                          customer_id INT PRIMARY KEY AUTO_INCREMENT,
                          customer_name VARCHAR(255) NOT NULL,
                          nic VARCHAR(50),
                          gender VARCHAR(10),
                          address TEXT,
                          phone_number VARCHAR(50),
                          email VARCHAR(255),
                          credit_limit DECIMAL(18,4) DEFAULT 0,
                          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- GOODS (GRN / Purchase)
-- ------------------------------------------------------------
CREATE TABLE goods (
                       goods_no INT PRIMARY KEY AUTO_INCREMENT,
                       supplier_id INT,
                       user_id INT,                -- who received
                       total DECIMAL(18,4),
                       status ENUM('PENDING','RECEIVED','CANCELLED') DEFAULT 'RECEIVED',
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id),
                       FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE goods_item (
                            goods_item_id INT PRIMARY KEY AUTO_INCREMENT,
                            goods_no INT NOT NULL,
                            product_id INT NOT NULL,
                            batch_id INT NULL,
                            quantity DECIMAL(18,4) NOT NULL,
                            unit_price DECIMAL(18,4) NOT NULL,
                            total_price DECIMAL(18,4) NOT NULL,
                            FOREIGN KEY (goods_no) REFERENCES goods(goods_no) ON DELETE CASCADE,
                            FOREIGN KEY (product_id) REFERENCES product(product_id),
                            FOREIGN KEY (batch_id) REFERENCES product_batch(batch_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_goods_supplier ON goods(supplier_id);
CREATE INDEX idx_goods_item_goods ON goods_item(goods_no);
CREATE INDEX idx_goods_item_product ON goods_item(product_id);

-- ------------------------------------------------------------
-- BILLS (Sales) + BILL ITEMS
-- ------------------------------------------------------------
CREATE TABLE bill_type (
                           bill_type_id INT PRIMARY KEY AUTO_INCREMENT,
                           bill_type_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Main bill (invoice)
CREATE TABLE bill (
                      bill_no INT PRIMARY KEY AUTO_INCREMENT,
                      customer_id INT NULL,
                      user_id INT,                   -- cashier
                      bill_type_id INT,
                      total DECIMAL(18,4),
                      discount DECIMAL(18,4) DEFAULT 0,
                      tax_amount DECIMAL(18,4) DEFAULT 0,
                      net_total DECIMAL(18,4),
                      status ENUM('DRAFT','PAID','CREDIT','REFUNDED') DEFAULT 'PAID',
                      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                      FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
                      FOREIGN KEY (user_id) REFERENCES users(user_id),
                      FOREIGN KEY (bill_type_id) REFERENCES bill_type(bill_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE bill_item (
                           bill_item_id INT PRIMARY KEY AUTO_INCREMENT,
                           bill_no INT NOT NULL,
                           product_id INT NOT NULL,
                           batch_id INT NULL,
                           quantity DECIMAL(18,4) NOT NULL,
                           unit_price DECIMAL(18,4) NOT NULL,
                           discount DECIMAL(18,4) DEFAULT 0,
                           item_total DECIMAL(18,4) NOT NULL,
                           FOREIGN KEY (bill_no) REFERENCES bill(bill_no) ON DELETE CASCADE,
                           FOREIGN KEY (product_id) REFERENCES product(product_id),
                           FOREIGN KEY (batch_id) REFERENCES product_batch(batch_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_bill_customer ON bill(customer_id);
CREATE INDEX idx_bill_user ON bill(user_id);

-- ------------------------------------------------------------
-- BILL PAYMENT (support multiple payments per bill)
-- ------------------------------------------------------------
CREATE TABLE payment_method (
                                payment_id INT PRIMARY KEY AUTO_INCREMENT,
                                payment_name VARCHAR(100) NOT NULL UNIQUE, -- CASH, CARD, CHEQUE
                                params JSON NULL -- optional JSON to store metadata (card provider etc.)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE bill_payment (
                              bill_payment_id INT PRIMARY KEY AUTO_INCREMENT,
                              bill_no INT NOT NULL,
                              payment_id INT NOT NULL,
                              amount DECIMAL(18,4) NOT NULL,
                              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                              reference VARCHAR(255) NULL, -- e.g., card txn id, cheque no
                              FOREIGN KEY (bill_no) REFERENCES bill(bill_no) ON DELETE CASCADE,
                              FOREIGN KEY (payment_id) REFERENCES payment_method(payment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_bill_payment_bill ON bill_payment(bill_no);
CREATE INDEX idx_bill_payment_method ON bill_payment(payment_id);

-- ------------------------------------------------------------
-- CUSTOMER PAYMENT HISTORY (for receipts, partial payments)
-- ------------------------------------------------------------
CREATE TABLE customer_payment (
                                  customer_payment_id INT PRIMARY KEY AUTO_INCREMENT,
                                  customer_id INT,
                                  bill_no INT NULL,
                                  amount DECIMAL(18,4) NOT NULL,
                                  payment_id INT,
                                  user_id INT,          -- who recorded payment
                                  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                  FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
                                  FOREIGN KEY (bill_no) REFERENCES bill(bill_no),
                                  FOREIGN KEY (payment_id) REFERENCES payment_method(payment_id),
                                  FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- SUPPLIER PAYMENT (for GRN payments)
-- ------------------------------------------------------------
CREATE TABLE supplier_payment (
                                  supplier_payment_id INT PRIMARY KEY AUTO_INCREMENT,
                                  supplier_id INT,
                                  goods_no INT,
                                  amount DECIMAL(18,4),
                                  payment_id INT,
                                  user_id INT,
                                  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                  FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id),
                                  FOREIGN KEY (goods_no) REFERENCES goods(goods_no),
                                  FOREIGN KEY (payment_id) REFERENCES payment_method(payment_id),
                                  FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- RETURNS (Sales return & Purchase return)
-- ------------------------------------------------------------
CREATE TABLE sales_return (
                              return_id INT PRIMARY KEY AUTO_INCREMENT,
                              bill_no INT,
                              customer_id INT,
                              total_refund DECIMAL(18,4),
                              status ENUM('PENDING','COMPLETED','CANCELLED') DEFAULT 'PENDING',
                              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                              FOREIGN KEY (bill_no) REFERENCES bill(bill_no),
                              FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE purchase_return (
                                 return_id INT PRIMARY KEY AUTO_INCREMENT,
                                 goods_no INT,
                                 supplier_id INT,
                                 total_refund DECIMAL(18,4),
                                 status ENUM('PENDING','COMPLETED','CANCELLED') DEFAULT 'PENDING',
                                 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                 FOREIGN KEY (goods_no) REFERENCES goods(goods_no),
                                 FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- CHEQUE & CASH RECORDS (cheque as payment detail)
-- ------------------------------------------------------------
CREATE TABLE cheque (
                        cheque_id INT PRIMARY KEY AUTO_INCREMENT,
                        cheque_number VARCHAR(100),
                        bank_name VARCHAR(100),
                        amount DECIMAL(18,4),
                        holder_name VARCHAR(255),
                        pass_date DATE,
                        status ENUM('PENDING','PASSED','RETURNED') DEFAULT 'PENDING',
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        user_id INT,
                        payment_id INT,
                        FOREIGN KEY (user_id) REFERENCES users(user_id),
                        FOREIGN KEY (payment_id) REFERENCES payment_method(payment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE cashbook (
                          cashbook_id INT PRIMARY KEY AUTO_INCREMENT,
                          date DATE NOT NULL,
                          opening_balance DECIMAL(18,4) DEFAULT 0,
                          total_in DECIMAL(18,4) DEFAULT 0,
                          total_out DECIMAL(18,4) DEFAULT 0,
                          closing_balance DECIMAL(18,4) DEFAULT 0,
                          user_id INT,
                          FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- EXPENSES
-- ------------------------------------------------------------
CREATE TABLE expense_category (
                                  expense_cat_id INT PRIMARY KEY AUTO_INCREMENT,
                                  name VARCHAR(255)
);

CREATE TABLE expenses (
                          expense_id INT PRIMARY KEY AUTO_INCREMENT,
                          expense_cat_id INT,
                          amount DECIMAL(18,4),
                          expense_name VARCHAR(255),
                          expense_date DATE,
                          payment_id INT,
                          user_id INT,
                          notes TEXT,
                          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                          FOREIGN KEY (expense_cat_id) REFERENCES expense_category(expense_cat_id),
                          FOREIGN KEY (payment_id) REFERENCES payment_method(payment_id),
                          FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- ATTENDANCE (improved)
-- ------------------------------------------------------------
CREATE TABLE attendance (
                            attendance_id INT PRIMARY KEY AUTO_INCREMENT,
                            emp_id INT,
                            check_in TIMESTAMP,
                            check_out TIMESTAMP,
                            status ENUM('PRESENT','ABSENT','LEAVE') DEFAULT 'PRESENT',
                            notes TEXT,
                            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                            FOREIGN KEY (emp_id) REFERENCES employee(emp_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- EMPLOYEES (already defined earlier)
-- ------------------------------------------------------------
-- employee table already exists above

-- ------------------------------------
--------------------------
-- AUDIT LOG (track CRUD changes)
-- ------------------------------------------------------------
CREATE TABLE audit_log (
                           log_id INT PRIMARY KEY AUTO_INCREMENT,
                           user_id INT NULL,
                           action ENUM('CREATE','UPDATE','DELETE','LOGIN','LOGOUT','OTHER') NOT NULL,
                           table_name VARCHAR(100),
                           record_id INT,
                           old_value JSON NULL,
                           new_value JSON NULL,
                           ip_address VARCHAR(50),
                           created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                           FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- PROMOTIONS & DISCOUNTS
-- ------------------------------------------------------------
CREATE TABLE promotion (
                           promotion_id INT PRIMARY KEY AUTO_INCREMENT,
                           promo_name VARCHAR(255),
                           promo_type ENUM('PERCENT','FIXED','BUY_X_GET_Y') DEFAULT 'PERCENT',
                           product_id INT NULL, -- if product-level, otherwise null
                           category_id INT NULL, -- category-level
                           min_qty DECIMAL(18,4) DEFAULT 1,
                           discount_percent DECIMAL(10,4) DEFAULT 0,
                           discount_amount DECIMAL(18,4) DEFAULT 0,
                           free_qty DECIMAL(18,4) DEFAULT 0,
                           start_date DATE,
                           end_date DATE,
                           is_active TINYINT(1) DEFAULT 1,
                           FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE SET NULL,
                           FOREIGN KEY (category_id) REFERENCES category(category_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- LOYALTY POINTS
-- ------------------------------------------------------------
CREATE TABLE loyalty (
                         loyalty_id INT PRIMARY KEY AUTO_INCREMENT,
                         customer_id INT,
                         points DECIMAL(18,4) DEFAULT 0,
                         last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                         FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- NOTIFICATIONS (expiry, low stock, due payments)
-- ------------------------------------------------------------
CREATE TABLE notification (
                              notification_id INT PRIMARY KEY AUTO_INCREMENT,
                              type ENUM('LOW_STOCK','EXPIRY','PAYMENT_DUE','GENERAL'),
                              product_id INT NULL,
                              message TEXT,
                              is_read TINYINT(1) DEFAULT 0,
                              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                              FOREIGN KEY (product_id) REFERENCES product(product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- TAX TABLE (VAT / GST / custom taxes)
-- ------------------------------------------------------------
CREATE TABLE tax_rate (
                          tax_id INT PRIMARY KEY AUTO_INCREMENT,
                          tax_name VARCHAR(255),
                          rate_percent DECIMAL(10,4),
                          is_compound TINYINT(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Product tax mapping (if needed)
CREATE TABLE product_tax (
                             product_tax_id INT PRIMARY KEY AUTO_INCREMENT,
                             product_id INT,
                             tax_id INT,
                             FOREIGN KEY (product_id) REFERENCES product(product_id),
                             FOREIGN KEY (tax_id) REFERENCES tax_rate(tax_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- SERIALS (optional, for serialized products)
-- ------------------------------------------------------------
CREATE TABLE product_serial (
                                serial_id INT PRIMARY KEY AUTO_INCREMENT,
                                product_id INT,
                                serial_no VARCHAR(255) UNIQUE,
                                batch_id INT NULL,
                                status ENUM('IN_STOCK','SOLD','RETURNED','DEFECT') DEFAULT 'IN_STOCK',
                                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                FOREIGN KEY (product_id) REFERENCES product(product_id),
                                FOREIGN KEY (batch_id) REFERENCES product_batch(batch_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Helpful indexes (FK columns)
-- ------------------------------------------------------------
CREATE INDEX idx_goods_supplier ON goods(supplier_id);
CREATE INDEX idx_goods_user ON goods(user_id);
CREATE INDEX idx_goodsitem_product ON goods_item(product_id);
CREATE INDEX idx_billitem_product ON bill_item(product_id);
CREATE INDEX idx_stock_product ON stock(product_id);
CREATE INDEX idx_stock_batch ON stock(batch_id);

-- ------------------------------------------------------------
-- Example seed rows for some master lists (optional)
-- ------------------------------------------------------------
INSERT IGNORE INTO bill_type (bill_type_name) VALUES ('RETAIL'),('WHOLESALE'),('CREDIT');
INSERT IGNORE INTO payment_method (payment_name) VALUES ('CASH'),('CARD'),('CHEQUE'),('MOBILE');

-- ------------------------------------------------------------
-- Final notes:
-- 1) Use transactions when processing GRN / Bill operations:
--    - Insert goods/goods_item -> create product_batch -> update stock -> insert stock_ledger
--    - Insert bill/bill_item -> deduct stock (FIFO logic) -> insert stock_ledger -> record payments
-- 2) Implement FIFO in application layer by reading stock_ledger/stock entries grouped by batch.
-- 3) Audit all critical changes (price updates, stock adjustments) by writing audit_log entries.
-- 4) Add triggers or application code to create notifications for low stock and expiry.
-- 5) Add foreign key ON DELETE rules as needed per business rules (here mostly ON DELETE SET NULL or CASCADE).
-- ------------------------------------------------------------
