-- Example product catalogue: 4 tables

-- 1. Categories, for example "Books" or "Laptops"
CREATE TABLE category (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(60) NOT NULL UNIQUE,
    description VARCHAR(500)
);

-- 2. Products: each product belongs to one category
CREATE TABLE product (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(120) NOT NULL,
    price       NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock       INTEGER NOT NULL CHECK (stock >= 0),
    category_id INTEGER NOT NULL REFERENCES category(id),
    attributes  JSONB
);

-- 3. Tags: one product can have many tags
CREATE TABLE product_tag (
    product_id INTEGER NOT NULL REFERENCES product(id) ON DELETE CASCADE,
    tag        VARCHAR(30) NOT NULL,
    PRIMARY KEY (product_id, tag)
);

-- 4. Reviews: one product can have many reviews
CREATE TABLE review (
    id         SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES product(id) ON DELETE CASCADE,
    author     VARCHAR(60) NOT NULL,
    rating     SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment    VARCHAR(1000)
);


-- Indexes for the columns we filter and join on
-- (PostgreSQL indexes primary keys and UNIQUE automatically, but not foreign keys)
CREATE INDEX ix_product_category ON product (category_id);
CREATE INDEX ix_product_price    ON product (price);
CREATE INDEX ix_product_tag_tag  ON product_tag (tag);
CREATE INDEX ix_product_attributes ON product USING GIN (attributes);
