-- =====================================================================
--  02_enrich.sql  •  Cortex enrichment: sentiment + topic category
--  Output: CORTEX_DEMO.PUBLIC.reviews_enriched
--  Each Cortex function is called ONCE per row (cost-efficient);
--  sentiment_label is derived downstream with no extra LLM call.
-- =====================================================================

USE WAREHOUSE first_wh;
USE DATABASE CORTEX_DEMO;
USE SCHEMA PUBLIC;

-- (optional) cost-aware sanity check: prove Cortex works on a few rows first
SELECT review_id, rating, review_text,
       SNOWFLAKE.CORTEX.SENTIMENT(review_text) AS sentiment_score   -- FLOAT, -1..+1
FROM raw_reviews
LIMIT 10;

-- Enrich ALL reviews -> sentiment score + zero-shot topic category
CREATE OR REPLACE TABLE reviews_enriched AS
WITH scored AS (
  SELECT
    review_id, review_date, product, rating, review_text,
    SNOWFLAKE.CORTEX.SENTIMENT(review_text) AS sentiment_score,
    SNOWFLAKE.CORTEX.CLASSIFY_TEXT(
      review_text,
      ['Product Quality','Shipping & Delivery','Customer Service','Price & Value','Performance & Features']
    ):label::STRING AS category                                    -- extract clean label from {"label":...}
  FROM raw_reviews
)
SELECT *,
       CASE WHEN sentiment_score >  0.3 THEN 'Positive'
            WHEN sentiment_score < -0.3 THEN 'Negative'
            ELSE 'Neutral' END AS sentiment_label
FROM scored;

-- inspect
SELECT * FROM reviews_enriched LIMIT 20;
