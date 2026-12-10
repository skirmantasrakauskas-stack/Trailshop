BEGIN;

CREATE TABLE IF NOT EXISTS categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE IF NOT EXISTS customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(20),
    street VARCHAR(100),
    city VARCHAR(50),
    postal_code VARCHAR(10),
    country VARCHAR(50) NOT NULL DEFAULT 'Finland',
    registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price NUMERIC(10,2) NOT NULL
        CONSTRAINT products_price_positive CHECK (price > 0),
    weight_kg NUMERIC(6,2)
        CONSTRAINT products_weight_positive CHECK (weight_kg > 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0
        CONSTRAINT products_stock_non_negative CHECK (stock_quantity >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS product_categories (
    product_id INTEGER NOT NULL
        REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    category_id INTEGER NOT NULL
        REFERENCES categories(category_id) ON DELETE CASCADE ON UPDATE CASCADE,
    PRIMARY KEY (product_id, category_id)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL
        REFERENCES customers(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    order_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'processing', 'shipped', 'delivered', 'cancelled')),
    shipping_street VARCHAR(100),
    shipping_city VARCHAR(50),
    shipping_postal_code VARCHAR(10),
    shipping_country VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS order_items (
    order_id INTEGER NOT NULL
        REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    product_id INTEGER NOT NULL
        REFERENCES products(product_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL UNIQUE
        REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_method VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('pending', 'paid', 'refunded', 'failed')),
    paid_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS reviews (
    review_id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL
        REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    customer_id INTEGER NOT NULL
        REFERENCES customers(customer_id) ON DELETE CASCADE ON UPDATE CASCADE,
    rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    title VARCHAR(200),
    body TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (product_id, customer_id)
);

COMMIT;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ts_analyst') THEN
        CREATE ROLE ts_analyst LOGIN PASSWORD 'analyst_pass';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ts_warehouse') THEN
        CREATE ROLE ts_warehouse LOGIN PASSWORD 'warehouse_pass';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ts_app') THEN
        CREATE ROLE ts_app LOGIN PASSWORD 'app_pass';
    END IF;
END
$$;

GRANT USAGE ON SCHEMA public TO ts_analyst;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO ts_analyst;

GRANT USAGE ON SCHEMA public TO ts_warehouse;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO ts_warehouse;
GRANT UPDATE (stock_quantity) ON products TO ts_warehouse;

GRANT USAGE ON SCHEMA public TO ts_app;
GRANT SELECT, INSERT, UPDATE ON products TO ts_app;
GRANT SELECT, INSERT, UPDATE ON orders TO ts_app;
GRANT SELECT, INSERT, UPDATE ON order_items TO ts_app;
GRANT SELECT, INSERT, UPDATE ON customers TO ts_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO ts_app;
