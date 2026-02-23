CREATE TABLE orders (
    order_id TEXT PRIMARY KEY,
    product_id TEXT,
    product_category TEXT,
    quantity INT,
    unit_price NUMERIC,
    total_price NUMERIC,
    order_date DATE,
    customer_id TEXT,
    payment_type TEXT,
    order_status TEXT
);

CREATE TABLE ads (
    date DATE,
    platform TEXT,
    campaign_type TEXT,
    industry TEXT,
    country TEXT,
    impressions INT,
    clicks INT,
    ad_spend NUMERIC,
    conversions INT,
    revenue NUMERIC
);

CREATE TABLE costs (
    product_id TEXT PRIMARY KEY,
    product_cost NUMERIC,
    shipping_cost NUMERIC,
    packaging_cost NUMERIC
);

CREATE TABLE logistics (
    order_id TEXT PRIMARY KEY,
    ship_date DATE,
    delivery_date DATE,
    delivery_status TEXT
);
