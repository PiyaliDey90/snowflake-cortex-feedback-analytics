-- =====================================================================
--  03_insights.sql  •  Analytics on the AI-enriched reviews
--  Queries A-C are pure SQL ($0 AI). Query D uses AI_AGG (a few LLM calls).
-- =====================================================================

USE WAREHOUSE first_wh;
USE DATABASE CORTEX_DEMO;
USE SCHEMA PUBLIC;

-- A) Where the star rating disagrees with the text sentiment
SELECT product, rating, sentiment_label, sentiment_score, review_text
FROM reviews_enriched
WHERE (rating >= 4 AND sentiment_label = 'Negative')   -- high stars, angry text
   OR (rating <= 2 AND sentiment_label = 'Positive')   -- low stars, happy text
ORDER BY rating DESC;

-- B) Sentiment by issue category (worst first)
SELECT category,
       COUNT(*)                                                     AS reviews,
       ROUND(AVG(sentiment_score), 3)                              AS avg_sentiment,
       SUM(CASE WHEN sentiment_label = 'Negative' THEN 1 ELSE 0 END) AS negative_count
FROM reviews_enriched
GROUP BY category
ORDER BY avg_sentiment ASC;

-- C) Worst products (text sentiment vs average stars)
SELECT product,
       COUNT(*)                       AS reviews,
       ROUND(AVG(sentiment_score), 3) AS avg_sentiment,
       ROUND(AVG(rating), 2)          AS avg_stars
FROM reviews_enriched
GROUP BY product
ORDER BY avg_sentiment ASC
LIMIT 10;

-- D) AI summary: top complaints per product (AI_AGG reads every negative review)
SELECT product,
       COUNT(*) AS negative_reviews,
       AI_AGG(
         review_text,
         'You are a product analyst. Summarize the top 3 recurring complaints in these customer reviews as 3 short bullet points.'
       ) AS top_complaints
FROM reviews_enriched
WHERE sentiment_label = 'Negative'
GROUP BY product
ORDER BY negative_reviews DESC
LIMIT 5;
