CREATE DATABASE IF NOT EXISTS mystore CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mystore;

CREATE TABLE IF NOT EXISTS users (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 full_name VARCHAR(120) NOT NULL,
 email VARCHAR(190) UNIQUE,
 mobile VARCHAR(20) UNIQUE,
 password_hash VARCHAR(255),
 role ENUM('CUSTOMER','SELLER','ADMIN') NOT NULL DEFAULT 'CUSTOMER',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS addresses (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 user_id BIGINT NOT NULL,
 recipient_name VARCHAR(120) NOT NULL,
 phone VARCHAR(20) NOT NULL,
 line1 VARCHAR(255) NOT NULL,
 line2 VARCHAR(255),
 city VARCHAR(100) NOT NULL,
 state VARCHAR(100) NOT NULL,
 postal_code VARCHAR(12) NOT NULL,
 FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_address_user(user_id)
);

CREATE TABLE IF NOT EXISTS categories (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 name VARCHAR(100) NOT NULL UNIQUE,
 slug VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS sellers (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 user_id BIGINT NOT NULL UNIQUE,
 business_name VARCHAR(160) NOT NULL,
 status ENUM('PENDING','APPROVED','REJECTED') DEFAULT 'PENDING',
 FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS products (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 seller_id BIGINT NULL,
 category_id BIGINT NULL,
 name VARCHAR(220) NOT NULL,
 brand VARCHAR(120),
 description TEXT,
 image_url VARCHAR(1000),
 price DECIMAL(12,2) NOT NULL,
 sale_price DECIMAL(12,2) NOT NULL,
 stock INT NOT NULL DEFAULT 0,
 rating DECIMAL(2,1) DEFAULT 0,
 active BOOLEAN DEFAULT TRUE,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (seller_id) REFERENCES sellers(id),
 FOREIGN KEY (category_id) REFERENCES categories(id),
 INDEX idx_product_category(category_id),
 INDEX idx_product_name(name),
 CHECK (price >= 0 AND sale_price >= 0 AND stock >= 0)
);

CREATE TABLE IF NOT EXISTS product_images (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 product_id BIGINT NOT NULL,
 image_url VARCHAR(1000) NOT NULL,
 sort_order INT DEFAULT 0,
 FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS carts (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 user_id BIGINT NOT NULL UNIQUE,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS cart_items (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 cart_id BIGINT NOT NULL,
 product_id BIGINT NOT NULL,
 quantity INT NOT NULL,
 UNIQUE KEY uq_cart_product(cart_id, product_id),
 FOREIGN KEY (cart_id) REFERENCES carts(id) ON DELETE CASCADE,
 FOREIGN KEY (product_id) REFERENCES products(id),
 CHECK (quantity > 0)
);

CREATE TABLE IF NOT EXISTS wishlists (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 user_id BIGINT NOT NULL,
 product_id BIGINT NOT NULL,
 UNIQUE KEY uq_wishlist(user_id, product_id),
 FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
 FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS orders (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 user_id BIGINT NULL,
 customer_name VARCHAR(120) NOT NULL,
 phone VARCHAR(20) NOT NULL,
 delivery_address TEXT NOT NULL,
 subtotal DECIMAL(12,2) NOT NULL,
 delivery_fee DECIMAL(12,2) NOT NULL DEFAULT 0,
 total DECIMAL(12,2) NOT NULL,
 payment_method VARCHAR(30) NOT NULL,
 payment_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
 order_status VARCHAR(30) NOT NULL DEFAULT 'ORDER_PLACED',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (user_id) REFERENCES users(id),
 INDEX idx_order_user(user_id),
 INDEX idx_order_status(order_status)
);

CREATE TABLE IF NOT EXISTS order_items (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 order_id BIGINT NOT NULL,
 product_id BIGINT NULL,
 product_name VARCHAR(220) NOT NULL,
 unit_price DECIMAL(12,2) NOT NULL,
 quantity INT NOT NULL,
 FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
 FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TABLE IF NOT EXISTS payments (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 order_id BIGINT NOT NULL,
 provider VARCHAR(40),
 provider_payment_id VARCHAR(190),
 amount DECIMAL(12,2) NOT NULL,
 status VARCHAR(30) NOT NULL,
 FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE TABLE IF NOT EXISTS reviews (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 product_id BIGINT NOT NULL,
 user_id BIGINT NOT NULL,
 rating INT NOT NULL,
 review_text TEXT,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (product_id) REFERENCES products(id),
 FOREIGN KEY (user_id) REFERENCES users(id),
 CHECK (rating BETWEEN 1 AND 5)
);

CREATE TABLE IF NOT EXISTS coupons (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 code VARCHAR(40) NOT NULL UNIQUE,
 discount_percent INT NOT NULL,
 min_order DECIMAL(12,2) DEFAULT 0,
 active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS inventory (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 product_id BIGINT NOT NULL UNIQUE,
 available_quantity INT NOT NULL DEFAULT 0,
 FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS shipments (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 order_id BIGINT NOT NULL,
 courier VARCHAR(100),
 tracking_number VARCHAR(120),
 status VARCHAR(40) NOT NULL DEFAULT 'PENDING',
 FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE TABLE IF NOT EXISTS returns (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 order_id BIGINT NOT NULL,
 reason TEXT NOT NULL,
 status VARCHAR(40) NOT NULL DEFAULT 'REQUESTED',
 refund_amount DECIMAL(12,2),
 FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE TABLE IF NOT EXISTS notifications (
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 user_id BIGINT NOT NULL,
 title VARCHAR(180) NOT NULL,
 message TEXT NOT NULL,
 is_read BOOLEAN DEFAULT FALSE,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

INSERT IGNORE INTO categories(name,slug) VALUES
('Electronics','electronics'),('Mobiles','mobiles'),('Fashion','fashion'),
('Home & Kitchen','home-kitchen'),('Beauty','beauty'),('Grocery','grocery'),
('Books','books'),('Sports','sports'),('Toys','toys'),('Accessories','accessories');

INSERT INTO products(name,brand,description,image_url,price,sale_price,stock,rating,category_id)
SELECT 'Wireless Bluetooth Headphones','SoundBeat','Over-ear wireless headphones with comfortable cushions.',
'https://images.unsplash.com/photo-150572度?auto=format&fit=crop&w=800&q=80',2499,1499,35,4.3,id FROM categories WHERE slug='electronics'
ON DUPLICATE KEY UPDATE name=VALUES(name);
INSERT INTO products(name,brand,description,image_url,price,sale_price,stock,rating,category_id)
SELECT 'Everyday Running Shoes','Stride','Lightweight everyday running shoes.',
'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',2999,1899,22,4.1,id FROM categories WHERE slug='fashion';
INSERT INTO products(name,brand,description,image_url,price,sale_price,stock,rating,category_id)
SELECT 'Insulated Water Bottle','HydroGo','Reusable stainless steel bottle for daily use.',
'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=800&q=80',999,599,50,4.5,id FROM categories WHERE slug='accessories';
