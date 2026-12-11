-- =========================================
-- shop.sql —— 商城测试库
-- 用途：W4 数据库练习 + 商城测试数据 + 数据校验
-- 环境：MySQL 8.0（Docker: mysql-test）
-- 更新：2026-12-01
-- =========================================

CREATE DATABASE IF NOT EXISTS shop_test CHARACTER SET utf8mb4;
USE shop_test;

-- ===== 1. 商品表 =====
CREATE TABLE IF NOT EXISTS product (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  status TINYINT DEFAULT 1,
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ===== 2. 购物车表 =====
CREATE TABLE IF NOT EXISTS cart (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ===== 3. 订单表 =====
CREATE TABLE IF NOT EXISTS orders (
  id INT PRIMARY KEY AUTO_INCREMENT,
  order_no VARCHAR(32) NOT NULL UNIQUE,
  user_id INT NOT NULL,
  total_amount DECIMAL(10,2) NOT NULL,
  status TINYINT DEFAULT 0,
  address VARCHAR(200),
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =========================================
-- 测试数据
-- 重跑前先清空：TRUNCATE TABLE cart; TRUNCATE TABLE orders; TRUNCATE TABLE product;
-- =========================================

INSERT INTO product (name, price, stock) VALUES
('earphone', 99.00, 10),
('phone case', 19.90, 50),
('charger', 49.50, 30);

INSERT INTO cart (user_id, product_id, quantity) VALUES
(1001, 1, 2),
(1001, 2, 1),
(1002, 1, 1);

INSERT INTO orders (order_no, user_id, total_amount, status, address) VALUES
('202611300001', 1001, 198.00, 0, 'Beijing Chaoyang'),
('202611300002', 1001, 19.90, 0, 'Beijing Chaoyang'),
('202611300003', 1002, 99.00, 1, 'Shanghai Pudong');

-- =========================================
-- 一、基础查询（D2 练习）
-- =========================================

-- 1. 查全部商品
SELECT * FROM product;

-- 2. 按价格过滤
SELECT name, price FROM product WHERE price > 50;

-- 3. 按价格降序
SELECT * FROM product ORDER BY price DESC;

-- 4. 取前 2
SELECT * FROM product ORDER BY price DESC LIMIT 2;

-- 5. 组合条件
SELECT * FROM product
WHERE price > 20 AND stock > 10
ORDER BY price ASC
LIMIT 1;

-- =========================================
-- 二、多表查询与聚合（D3 练习）
-- =========================================

-- 6. 购物车明细（JOIN + 小计）
SELECT c.user_id, p.name, p.price, c.quantity,
       p.price * c.quantity AS subtotal
FROM cart c
JOIN product p ON c.product_id = p.id;

-- 7. 每个用户购物车商品数（GROUP BY + COUNT/SUM）
SELECT user_id,
       COUNT(*) AS item_count,
       SUM(quantity) AS total_quantity
FROM cart
GROUP BY user_id;

-- 8. 订单总金额
SELECT SUM(total_amount) AS total_sales,
       COUNT(*) AS order_count
FROM orders;

-- 9. 按用户统计订单
SELECT user_id,
       COUNT(*) AS order_count,
       SUM(total_amount) AS user_total
FROM orders
GROUP BY user_id;

-- 10. HAVING：总件数 > 2 的用户
SELECT user_id, SUM(quantity) AS total_quantity
FROM cart
GROUP BY user_id
HAVING total_quantity > 2;

-- =========================================
-- 三、数据校验 SQL（测试时最常用）
-- =========================================

-- 11. 查库存（下单前/后对比）
SELECT id, name, stock FROM product WHERE id = 1;

-- 12. 查订单状态
SELECT order_no, status, total_amount FROM orders WHERE order_no = '202611300001';

-- 13. 找脏数据：购物车引用了不存在的商品
SELECT c.* FROM cart c
LEFT JOIN product p ON c.product_id = p.id
WHERE p.id IS NULL;

-- 14. 金额是否一致：购物车小计合计 vs 订单金额
SELECT c.user_id,
       SUM(p.price * c.quantity) AS cart_total
FROM cart c
JOIN product p ON c.product_id = p.id
GROUP BY c.user_id;

-- 15. 库存为 0 的商品（造"库存不足"测试场景）
SELECT id, name, stock FROM product WHERE stock = 0;

-- =========================================
-- 四、造测试数据的常用操作
-- =========================================

-- 16. 把商品 1 库存改为 0（测库存不足）
-- UPDATE product SET stock = 0 WHERE id = 1;

-- 17. 恢复库存
-- UPDATE product SET stock = 10 WHERE id = 1;

-- 18. 改订单状态（测状态流转）
-- UPDATE orders SET status = 4 WHERE order_no = '202611300001';

-- =========================================
-- 五、清理（测试结束）
-- =========================================
-- DELETE FROM cart;
-- DELETE FROM orders;
-- DELETE FROM product;
-- 或者整库重建：DROP DATABASE shop_test;
