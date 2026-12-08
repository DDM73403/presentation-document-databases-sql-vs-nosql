-- Example data and queries for the presentation
-- Run after schema.sql

-- ---------- example data ----------
INSERT INTO category (name, description) VALUES
  ('Books',      'Technical books'),
  ('Laptops',    'Portable computers'),
  ('Headphones', 'Wired and wireless audio'),
  ('Gift Cards', 'Category without products');

INSERT INTO product (name, price, stock, category_id, attributes) VALUES
  ('Data Modelling in Practice', 189.00, 12, 1, '{"author": "A. Kowalska", "pages": 616}'),
  ('Documents and Collections',  159.90,  5, 1, '{"author": "J. Nowak", "pages": 514}'),
  ('UltraBook 14 Pro',          5499.00,  4, 2, '{"cpu": "8-core", "ramGb": 16}'),
  ('StudentBook 13',            2399.00, 15, 2, '{"cpu": "4-core", "ramGb": 8}'),
  ('QuietWave ANC',              899.00, 20, 3, '{"batteryHours": 30, "anc": true}'),
  ('StudioRef Wired',            449.00,  8, 3, '{"impedanceOhm": 80}');

INSERT INTO product_tag (product_id, tag) VALUES
  (1, 'databases'), (1, 'bestseller'), (2, 'databases'), (2, 'nosql'),
  (3, 'laptop'), (3, 'bestseller'), (4, 'laptop'), (4, 'budget'),
  (5, 'audio'), (5, 'wireless'), (6, 'audio');

INSERT INTO review (product_id, author, rating, comment) VALUES
  (1, 'Stacy', 5, 'Clear chapters'),
  (1, 'Tinashe', 4, 'Good examples'),
  (3, 'Tinotenda', 5, 'Fast and quiet'),
  (3, 'Sean', 3, 'Battery could be better'),
  (5, 'Privy', 5, 'Perfect for the library');

-- ---------- Q1: JOIN - products with their category name ----------
SELECT p.name, c.name AS category, p.price

  FROM product p
  JOIN category c ON c.id = p.category_id
 ORDER BY c.name, p.name;

-- ---------- Q2: LEFT JOIN + GROUP BY - statistics per category ----------
-- "Gift Cards" appears with 0 products thanks to LEFT JOIN
SELECT c.name, COUNT(p.id) AS products, ROUND(AVG(p.price), 2) AS avg_price
  FROM category c
  LEFT JOIN product p ON p.category_id = c.id
 GROUP BY c.id, c.name
 ORDER BY c.name;

-- ---------- Q3: products tagged 'bestseller' ----------
SELECT p.name
  FROM product p
 WHERE EXISTS (SELECT 1 FROM product_tag t
                WHERE t.product_id = p.id AND t.tag = 'bestseller');

-- ---------- Q4: average rating per product (3 tables) ----------
SELECT p.name, COUNT(r.id) AS reviews, ROUND(AVG(r.rating), 2) AS avg_rating
  FROM product p
  JOIN review r ON r.product_id = p.id
 GROUP BY p.id, p.name
 ORDER BY avg_rating DESC;

-- ---------- Q5: JSONB - laptops with at least 16 GB RAM ----------
SELECT name, attributes ->> 'ramGb' AS ram_gb
  FROM product
 WHERE (attributes ->> 'ramGb')::int >= 16;

-- ---------- Q6: transaction - all or nothing ----------
BEGIN;

UPDATE product SET stock = stock - 2 WHERE name = 'QuietWave ANC';
UPDATE product SET stock = stock + 2 WHERE name = 'StudioRef Wired';
ROLLBACK;   -- undo both changes

-- ---------- Q7: constraints at work (these are EXPECTED to fail) ----------
INSERT INTO category (name) VALUES ('Books');           -- duplicate name (UNIQUE)
UPDATE product SET price = -1 WHERE id = 1;             -- negative price (CHECK)
DELETE FROM category WHERE name = 'Laptops';            -- still has products (FOREIGN KEY)


-- ---------- Q8: EXPLAIN - does PostgreSQL use the index? ----------
EXPLAIN SELECT name FROM product WHERE category_id = 2;

-- ---------- Q9: build a MongoDB-style document from relational rows ----------
SELECT jsonb_build_object(
         'name',  p.name,
         'price', p.price,
         'category', jsonb_build_object('ref', c.id, 'name', c.name),
         'tags', (SELECT jsonb_agg(t.tag ORDER BY t.tag)
                    FROM product_tag t
                   WHERE t.product_id = p.id)
       ) AS product_document
  FROM product p
  JOIN category c ON c.id = p.category_id
 WHERE p.id = 3;

-- ---------- Q10: rename a category - ONE row changes ----------
UPDATE category SET name = 'Notebooks' WHERE id = 2;
SELECT p.name, c.name AS category FROM product p JOIN category c ON c.id = p.category_id WHERE c.id = 2;
UPDATE category SET name = 'Laptops' WHERE id = 2;   -- rename back
