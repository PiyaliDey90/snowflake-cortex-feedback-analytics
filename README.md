# snowflake-cortex-feedback-analytics
AI-enriched customer-feedback analytics pipeline in Snowflake Cortex — sentiment, topic classification &amp; summarization in pure SQL.
# ❄️ Snowflake Cortex — AI-Enriched Feedback Analytics

Turn unstructured customer reviews into structured business insight using **Snowflake Cortex** LLM functions — **sentiment analysis, zero-shot topic classification, and summarization, entirely in SQL** — with no data ever leaving Snowflake.

## 📌 Overview
Customer reviews are free text, so answering *"are customers happy?"* or *"what are they complaining about?"* normally means reading them all by hand. This project uses Snowflake Cortex to let the **AI read and tag every review**, turning prose into queryable data — so a simple `GROUP BY` answers those questions instantly.

It's a classic **medallion ELT pipeline** where the enrichment step is AI:

```mermaid
flowchart LR
  A[raw_reviews] --> B[Cortex enrich: SENTIMENT, CLASSIFY_TEXT, SUMMARIZE]
  B --> C[reviews_enriched]
  C --> D[Insights and charts]
```

## 🧠 Cortex functions used
| Function | Purpose | Example |
|---|---|---|
| `SENTIMENT` | Mood score (−1 … +1) | *"broke in a week"* → **−0.7** |
| `CLASSIFY_TEXT` | Zero-shot topic tagging | → `quality` / `shipping` / `price` / `support` |
| `SUMMARIZE` (+ `AI_AGG`) | Condense / summarize complaints | *"Customers report frequent shipping delays"* |

## 🗂️ Structure
```
sql/
  01_data.sql       -- create the reviews dataset
  02_enrich.sql     -- Cortex enrichment (sentiment, category, summary)
  03_insights.sql   -- aggregate insight queries
```

## ▶️ How to run
1. `sql/01_data.sql` → creates `CORTEX_DEMO.PUBLIC.raw_reviews`.
2. `sql/02_enrich.sql` → builds `reviews_enriched` with AI-generated columns.
3. `sql/03_insights.sql` → sentiment-by-product / by-topic analytics.

> Requires the `SNOWFLAKE.CORTEX_USER` database role (granted to `PUBLIC` by default).

## 📊 Example insights
- Average sentiment per product and per topic
- % of negative reviews and the top complaint categories
- The most-negative reviews to action first

*(screenshots below)*

## 💵 Cost & governance
- Cortex LLM functions bill **per token** — this demo (~20 short reviews) costs **pennies**.
- **One-shot** function calls — nothing keeps running or billing afterward.
- Text **never leaves Snowflake**, isn't used to train models, and stays under the same RBAC/masking governance.

## 🛠️ Tech stack
**Snowflake · Snowflake Cortex (LLM functions) · SQL**

## 👤 About
Built as a hands-on demonstration of **AI-enabled data engineering** on Snowflake — applied AI inside a governed ELT pipeline, no external APIs.
