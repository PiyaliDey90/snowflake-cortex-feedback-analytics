-- =====================================================================
--  01_data.sql  •  Create & seed the customer-reviews dataset
--  Output: CORTEX_DEMO.PUBLIC.raw_reviews  (~520 rows)
--  Run on a small (XS) warehouse.
-- =====================================================================

-- Context (idempotent; CREATE DATABASE is free metadata)
USE ROLE ACCOUNTADMIN;
CREATE DATABASE IF NOT EXISTS CORTEX_DEMO;     -- PUBLIC schema auto-created
USE WAREHOUSE first_wh;
USE DATABASE CORTEX_DEMO;
USE SCHEMA PUBLIC;

-- Raw feedback table
CREATE OR REPLACE TABLE raw_reviews (
    review_id    INT AUTOINCREMENT START 1 INCREMENT 1,   -- surrogate key
    review_date  DATE,
    product      STRING,
    rating       INT,                                     -- 1-5 stars
    review_text  STRING                                   -- text Cortex analyzes
);

-- ~20 hand-crafted reviews (mixed sentiment + deliberate star/text mismatches)
INSERT INTO raw_reviews (review_date, product, rating, review_text) VALUES
('2026-01-08','Wireless Headphones',5,'Absolutely love these - incredible sound and the battery easily lasts all week. Best purchase this year.'),
('2026-01-15','Wireless Headphones',2,'Audio is decent but they stopped charging after three weeks. Really disappointed with the build quality.'),
('2026-01-22','Coffee Maker',4,'Makes great coffee and looks sleek on my counter. Only downside is it is a bit loud in the morning.'),
('2026-02-03','Coffee Maker',1,'Arrived leaking water everywhere and customer service took five days to respond. Avoid.'),
('2026-02-10','Running Shoes',5,'Super comfortable right out of the box and my knees feel so much better on long runs.'),
('2026-02-14','Running Shoes',3,'They fit fine but the color faded after a couple of washes. Just okay for the price.'),
('2026-02-21','Smartphone',4,'Fast, great camera, lovely screen. Battery could be better but overall very happy.'),
('2026-02-27','Smartphone',2,'Phone itself is fine but it shipped late and the box was damaged. Frustrating experience.'),
('2026-03-05','Backpack',5,'Tons of pockets, super sturdy, survived a month of travel without a scratch. Highly recommend.'),
('2026-03-11','Backpack',1,'The zipper broke on day two and there is no easy way to return it. Total waste of money.'),
('2026-03-18','Desk Chair',5,'Five stars only because returns were easy - the chair squeaks and the cushion flattened within a week.'),
('2026-03-24','Desk Chair',3,'An average chair. Nothing special but it does the job for the price.'),
('2026-04-02','Blender',5,'Crushes ice like a dream and cleanup is effortless. I use it every single morning.'),
('2026-04-09','Blender',2,'Powerful but incredibly loud, and the lid leaks if you fill it past halfway.'),
('2026-04-16','Smartwatch',4,'Great fitness tracking and the battery lasts days. The app is a little buggy though.'),
('2026-04-23','Smartwatch',1,'Stopped syncing after the latest update and support was useless. Very disappointed.'),
('2026-05-04','Yoga Mat',5,'Perfect grip, no slipping even during hot yoga, and no chemical smell. Love it.'),
('2026-05-12','Yoga Mat',3,'Decent mat but thinner than I expected. Fine for travel, not for home use.'),
('2026-05-20','Laptop Stand',5,'Sturdy, sleek, and it completely fixed my neck pain. Wish I had bought it sooner.'),
('2026-05-28','Laptop Stand',2,'Wobbles a lot when I type and the finish scratched easily. Expected better.');

-- ~500 synthetic reviews (coherent sentiment <-> rating)
-- Pattern: GENERATOR + UNIFORM/RANDOM + ARRAY_CONSTRUCT[index] + CASE
INSERT INTO raw_reviews (review_date, product, rating, review_text)
WITH g AS (
  SELECT
    UNIFORM(1, 3,  RANDOM()) AS s,    -- sentiment bucket: 1=neg, 2=neutral, 3=pos
    UNIFORM(0, 14, RANDOM()) AS p,    -- product index (15 products)
    UNIFORM(0, 4,  RANDOM()) AS oi,   -- opening phrase index
    UNIFORM(0, 4,  RANDOM()) AS ti,   -- topic phrase index
    UNIFORM(0, 180,RANDOM()) AS d     -- day offset from Jan 1
  FROM TABLE(GENERATOR(ROWCOUNT => 500))
),
r AS (
  SELECT
    DATEADD(day, d, DATE '2026-01-01') AS review_date,
    ARRAY_CONSTRUCT('Wireless Headphones','Coffee Maker','Running Shoes','Smartphone','Backpack',
                    'Desk Chair','Blender','Smartwatch','Yoga Mat','Laptop Stand','Bluetooth Speaker',
                    'Standing Desk','Water Bottle','Mechanical Keyboard','Office Lamp')[p]::STRING AS product,
    CASE s WHEN 1 THEN UNIFORM(1,2,RANDOM()) WHEN 2 THEN 3 ELSE UNIFORM(4,5,RANDOM()) END AS rating,
    s, oi, ti
  FROM g
)
SELECT review_date, product, rating,
  product || ': ' ||
  CASE s WHEN 1 THEN ARRAY_CONSTRUCT('Very disappointed','Would not buy again','Total waste of money','Frustrating experience','Stopped working quickly')[oi]
         WHEN 2 THEN ARRAY_CONSTRUCT('It is okay','Does the job','Average at best','Nothing special','Decent for the price')[oi]
         ELSE        ARRAY_CONSTRUCT('Absolutely love it','Exceeded my expectations','Fantastic value','Could not be happier','Works perfectly')[oi] END::STRING
  || ' - ' ||
  CASE s WHEN 1 THEN ARRAY_CONSTRUCT('it broke within a week.','customer service was unhelpful.','it arrived damaged and late.','the quality feels cheap.','it leaks and rattles constantly.')[ti]
         WHEN 2 THEN ARRAY_CONSTRUCT('but nothing stands out.','though shipping was slow.','and the instructions were unclear.','but I expected more.','and it works as described.')[ti]
         ELSE        ARRAY_CONSTRUCT('great quality and fast shipping.','the battery life is amazing.','super comfortable and well made.','setup was effortless.','highly recommend to everyone.')[ti] END::STRING
  AS review_text
FROM r;

-- inspect
SELECT COUNT(*) AS total_reviews FROM raw_reviews;
