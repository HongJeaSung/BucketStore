-- seed.sql (MySQL 8.x)
SET NAMES utf8mb4;
SET time_zone = '+09:00';

-- 혹시 재적재 시 중복 방지
-- (docker 볼륨을 유지하면 init은 1회만 실행되지만, 안전하게 작성)
INSERT INTO product_option (product_code, color, option_size, stock_qty, last_valid_order_at)
VALUES
-- 11101JS505 / WH,BK / 95,100,105
('11101JS505', 'WH', '95',  20, NULL),
('11101JS505', 'WH', '100', 20, NULL),
('11101JS505', 'WH', '105', 20, NULL),
('11101JS505', 'BK', '95',  20, NULL),
('11101JS505', 'BK', '100', 20, NULL),
('11101JS505', 'BK', '105', 20, NULL),

-- 82193SRK52 / BK,GY / 1,2,3,4
('82193SRK52', 'BK', '1', 20, NULL),
('82193SRK52', 'BK', '2', 20, NULL),
('82193SRK52', 'BK', '3', 20, NULL),
('82193SRK52', 'BK', '4', 20, NULL),
('82193SRK52', 'GY', '1', 20, NULL),
('82193SRK52', 'GY', '2', 20, NULL),
('82193SRK52', 'GY', '3', 20, NULL),
('82193SRK52', 'GY', '4', 20, NULL),

-- M31E5AC014 / OR,IV / FREE
('M31E5AC014', 'OR', 'FREE', 20, NULL),
('M31E5AC014', 'IV', 'FREE', 20, NULL)

ON DUPLICATE KEY UPDATE
stock_qty = VALUES(stock_qty);