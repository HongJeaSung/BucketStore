-- schema.sql (MySQL 8.x)
SET NAMES utf8mb4;
SET time_zone = '+09:00';

-- =========================
-- 1) 상품 옵션(=SKU) : product_code + color + size 별 독립 재고
-- =========================
CREATE TABLE IF NOT EXISTS product_option (
    id BIGINT NOT NULL AUTO_INCREMENT,
    product_code VARCHAR(32) NOT NULL,
    color VARCHAR(16) NOT NULL,
    option_size VARCHAR(16) NOT NULL,
    stock_qty INT NOT NULL DEFAULT 0,
    last_valid_order_at DATETIME NULL,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    CONSTRAINT uk_product_option UNIQUE (product_code, color, option_size),
    CONSTRAINT ck_product_option_stock CHECK (stock_qty >= 0)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_product_option_product_code ON product_option (product_code);
CREATE INDEX idx_product_option_last_order ON product_option (last_valid_order_at);

-- =========================
-- 2) 주문 : orders
-- =========================
CREATE TABLE IF NOT EXISTS orders (
    id BIGINT NOT NULL AUTO_INCREMENT,
    user_id VARCHAR(64) NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'CREATED',

    -- (선택) 멱등성 키(클라이언트가 보내는 request id / Idempotency-Key)
    idempotency_key VARCHAR(128) NULL,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    CONSTRAINT uk_orders_idempotency UNIQUE (user_id, idempotency_key)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_orders_user_created ON orders (user_id, created_at DESC);

-- =========================
-- 3) 주문 항목 : order_item
-- =========================
CREATE TABLE IF NOT EXISTS order_item (
    id BIGINT NOT NULL AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    product_option_id BIGINT NOT NULL,

    ordered_qty INT NOT NULL,
    canceled_qty INT NOT NULL DEFAULT 0,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    CONSTRAINT fk_order_item_order
    FOREIGN KEY (order_id) REFERENCES orders (id)
    ON DELETE CASCADE,

    CONSTRAINT fk_order_item_product_option
    FOREIGN KEY (product_option_id) REFERENCES product_option (id)
    ON DELETE RESTRICT,

    CONSTRAINT uk_order_item UNIQUE (order_id, product_option_id),

    CONSTRAINT ck_order_item_qty CHECK (ordered_qty > 0),
    CONSTRAINT ck_order_item_canceled CHECK (canceled_qty >= 0 AND canceled_qty <= ordered_qty)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_order_item_order ON order_item (order_id);
CREATE INDEX idx_order_item_option ON order_item (product_option_id);

-- =========================
-- 4) 부분취소 이력 : order_item_cancel
-- =========================
CREATE TABLE IF NOT EXISTS order_item_cancel (
    id BIGINT NOT NULL AUTO_INCREMENT,
    order_item_id BIGINT NOT NULL,
    cancel_qty INT NOT NULL,
    canceled_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    CONSTRAINT fk_order_item_cancel_item
    FOREIGN KEY (order_item_id) REFERENCES order_item (id)
    ON DELETE CASCADE,

    CONSTRAINT ck_order_item_cancel_qty CHECK (cancel_qty > 0)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_order_item_cancel_item ON order_item_cancel (order_item_id, canceled_at DESC);

-- =========================
-- 5) (선택 가산점) API 호출 로그 : api_call_log
-- =========================
CREATE TABLE IF NOT EXISTS api_call_log (
    id BIGINT NOT NULL AUTO_INCREMENT,
    user_id VARCHAR(64) NULL,
    http_method VARCHAR(16) NOT NULL,
    path VARCHAR(256) NOT NULL,
    success TINYINT(1) NOT NULL,
    http_status INT NOT NULL,
    reason VARCHAR(512) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_api_call_log_created ON api_call_log (created_at DESC);
CREATE INDEX idx_api_call_log_user ON api_call_log (user_id, created_at DESC);