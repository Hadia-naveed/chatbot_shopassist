CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS products (
    id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT,
    category TEXT,
    brand TEXT,
    price NUMERIC(10,2) NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    rating REAL,
    thumbnail TEXT,
    embedding vector(1536)
);
CREATE INDEX IF NOT EXISTS products_category_idx ON products (category);
CREATE INDEX IF NOT EXISTS products_vec_idx ON products USING hnsw (embedding vector_cosine_ops);

CREATE TABLE IF NOT EXISTS kb_chunks (
    id SERIAL PRIMARY KEY,
    store_id TEXT NOT NULL DEFAULT 'brightcart',
    source TEXT NOT NULL,
    heading TEXT,
    content TEXT NOT NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    embedding vector(1536),
    content_tsv tsvector GENERATED ALWAYS AS (
        to_tsvector('english', coalesce(heading,'') || ' ' || content)
    ) STORED
);
CREATE INDEX IF NOT EXISTS kb_store_idx ON kb_chunks (store_id);
CREATE INDEX IF NOT EXISTS kb_meta_idx  ON kb_chunks USING gin (metadata);
CREATE INDEX IF NOT EXISTS kb_tsv_idx   ON kb_chunks USING gin (content_tsv);
CREATE INDEX IF NOT EXISTS kb_vec_idx   ON kb_chunks USING hnsw (embedding vector_cosine_ops);

CREATE TABLE IF NOT EXISTS orders (
    order_number TEXT PRIMARY KEY,
    customer_email TEXT NOT NULL,
    status TEXT NOT NULL,
    tracking_number TEXT,
    placed_at TIMESTAMPTZ DEFAULT now()
);

INSERT INTO orders (order_number, customer_email, status, tracking_number) VALUES
 ('BC-10001', 'alex@example.com',   'shipped',    '1Z999AA10123456784'),
 ('BC-10002', 'sam@example.com',    'processing', NULL),
 ('BC-10003', 'jordan@example.com', 'delivered',  '1Z999AA10123456785')
ON CONFLICT DO NOTHING;