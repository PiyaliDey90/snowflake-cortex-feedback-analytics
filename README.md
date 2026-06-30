# ❄️ Snowflake Cortex — AI-Enriched Feedback Analytics

Turn unstructured customer reviews into structured business insight using **Snowflake Cortex** LLM functions — sentiment scoring, zero-shot topic classification, and AI summarization, **entirely in SQL**, with no data ever leaving Snowflake.

![Snowflake](https://img.shields.io/badge/Snowflake-Cortex-29B5E8)
![SQL](https://img.shields.io/badge/AI--in--SQL-blue)
![Status](https://img.shields.io/badge/status-demo-success)

---

## 📌 Overview
Customer reviews are free text, so answering *"are customers happy?"* or *"what are they complaining about?"* normally means reading them all by hand. This project uses Snowflake Cortex to let the AI **read and tag every review**, turning prose into queryable columns — so a simple `GROUP BY` answers those questions instantly.

It's a classic **medallion-style ELT** pipeline where the enrichment step is **AI**:

```
raw_reviews                      -- raw review text + star rating (~520 rows)
   └─►  reviews_enriched         -- + sentiment_score, sentiment_label, category   (Cortex)
          • SENTIMENT(text)        → score (-1 .. +1)
          • CLASSIFY_TEXT(text,[]) → zero-shot issue category
   └─►  insights                 -- sentiment by category/product (SQL) + AI_AGG complaint summaries
```

## 🧠 Cortex functions used
| Function | Family | Purpose |
|---|---|---|
| `SENTIMENT` | LLM · task-specific | mood score, −1 … +1 (e.g. *"broke in a week"* → −0.7) |
| `CLASSIFY_TEXT` | LLM · task-specific | zero-shot topic tagging → quality / shipping / service / price / performance |
| `AI_AGG` | LLM · AISQL aggregate | reads all negative reviews per product → summarizes the top complaints |

## 🗂️ Structure
```
sql/
  01_data.sql       -- create + seed CORTEX_DEMO.PUBLIC.raw_reviews (~520 rows)
  02_enrich.sql     -- Cortex enrichment -> reviews_enriched (sentiment + category)
  03_insights.sql   -- mismatch, sentiment-by-category/product, AI_AGG complaint summaries
```

## ▶️ How to run
1. A Snowflake account with Cortex enabled (a role with `SNOWFLAKE.CORTEX_USER`, granted to `PUBLIC` by default).
2. Open a **Snowflake Notebook** on a small (XS) warehouse — *Run on warehouse*.
3. Run the files in order:
   - `sql/01_data.sql` → creates `CORTEX_DEMO.PUBLIC.raw_reviews`
   - `sql/02_enrich.sql` → builds `reviews_enriched` with AI-generated columns
   - `sql/03_insights.sql` → sentiment-by-product / by-topic analytics + AI complaint summaries

## 📊 Example insights
- **Hidden negativity:** Cortex flags negative sentiment inside **high-star reviews** — signal that star ratings alone miss.
- **Ranked problem areas:** average sentiment and `% negative` per **category** and per **product**.
- **Auto-summarized complaints:** `AI_AGG` extracts the top recurring complaints per product in plain English (e.g. *"charging fails within weeks"*).

## 💡 Engineering notes (why this design)
- **Compute once, reuse:** each Cortex function is called **once per row** inside a CTE and materialized into `reviews_enriched`; all downstream slicing is free SQL — no repeated LLM calls.
- **Cost-aware:** per-token billing; logic proven on a `LIMIT` sample before the full run; `AI_AGG` runs only on negative reviews, grouped (a handful of calls).
- **Governed:** runs inside Snowflake's security boundary — RBAC + masking still apply, and **no data leaves the account**.

## 💵 Cost & governance
- Cortex LLM functions bill **per token** — this demo (~520 short reviews) costs **pennies**.
- **One-shot** calls — nothing keeps running or billing afterward (no tasks/streams).
- Text **never leaves Snowflake**, isn't used to train models, and stays under existing RBAC/masking.

## 🛠️ Tech stack
Snowflake · Snowflake Cortex (`SENTIMENT`, `CLASSIFY_TEXT`, `AI_AGG`) · SQL · Snowflake Notebooks

## 👤 About
Built as a hands-on demonstration of **AI-enabled data engineering** on Snowflake — applied AI inside a governed ELT pipeline, no external APIs.

> Data is synthetically generated for demonstration. Not affiliated with Snowflake.
