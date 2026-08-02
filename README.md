# ❄️ Snowflake Cortex — AI-Enriched Feedback Analytics

Turn unstructured customer reviews into structured business insight using **Snowflake Cortex** LLM functions — sentiment scoring, zero-shot topic classification, and AI summarization, **entirely in SQL**, with no data ever leaving Snowflake.

![Snowflake](https://img.shields.io/badge/Snowflake-Cortex-29B5E8)
![AI in SQL](https://img.shields.io/badge/AI--in--SQL-blue)
![Architecture](https://img.shields.io/badge/pattern-Medallion%20ELT-brightgreen)

---

## Architecture

A Medallion (Bronze → Silver → Gold) ELT pipeline where the **enrichment layer is AI** — every transform is a Snowflake Cortex function, run in SQL.

```mermaid
flowchart LR
    A["Raw reviews<br/>Bronze · ~520 rows"] -->|"SENTIMENT()<br/>CLASSIFY_TEXT()"| B["Enriched reviews<br/>Silver"]
    B -->|"AI_AGG()"| C["Insights &amp; summaries<br/>Gold"]
    C --> D["BI / Analytics"]
```

## The problem

Customer reviews are free text, so answering *"are customers happy?"* or *"what are they complaining about?"* normally means reading them all by hand — or standing up external NLP infra, moving data out, and managing another system. For a governed dataset, that's cost, latency, and a compliance headache.

## The approach

A medallion-style ELT pipeline where the enrichment step is **AI**, all in Snowflake SQL:

- **Bronze** — raw review text + star rating (~520 synthetic rows)
- **Silver** — Cortex enrichment: `SENTIMENT` (−1 … +1 mood score) and `CLASSIFY_TEXT` (zero-shot topic tagging: quality / shipping / service / price / performance), each called once per row and materialized into `reviews_enriched`
- **Gold** — SQL aggregates (sentiment by product/topic) plus `AI_AGG`, which reads all negative reviews per product and summarizes the top complaints in plain English

## Cortex functions used

| Function | Family | Purpose |
|---|---|---|
| `SENTIMENT` | LLM · task-specific | mood score, −1 … +1 (e.g. *"broke in a week"* → −0.7) |
| `CLASSIFY_TEXT` | LLM · task-specific | zero-shot topic tagging → quality / shipping / service / price / performance |
| `AI_AGG` | LLM · AISQL aggregate | reads all negative reviews per product → summarizes the top complaints |

## Tradeoffs (why this design)

- **In-database Cortex vs. external NLP** — chose AI inside Snowflake to keep data governed and skip ML infra + data egress; the tradeoff is less model control than a custom fine-tune.
- **Materialize enrichment once** — Cortex bills per token, so each function runs **once per row** into `reviews_enriched` rather than live in dashboards. Cheaper and faster reads, at the cost of a refresh step.
- **Zero-shot classification** — fast to build and flexible when categories change, but a labeled fine-tune would win on edge-case accuracy.
- **`AI_AGG` on negatives only** — summarize just the complaints (grouped, a handful of calls) instead of every review, to keep token cost down.

## Example insights

- **Hidden negativity** — Cortex flags negative sentiment inside **high-star reviews**, signal that star ratings alone miss.
- **Ranked problem areas** — average sentiment and `% negative` per **category** and per **product**.
- **Auto-summarized complaints** — `AI_AGG` extracts the top recurring complaints per product in plain English (e.g. *"charging fails within weeks"*).

## Cost & governance

- Cortex LLM functions bill **per token** — this project (~520 short reviews) costs **pennies**.
- **One-shot** calls — nothing keeps running or billing afterward (no tasks/streams).
- Text **never leaves Snowflake**, isn't used to train models, and stays under existing RBAC + masking.

## Structure

```
sql/
  01_data.sql       -- create + seed CORTEX_DEMO.PUBLIC.raw_reviews (~520 rows)
  02_enrich.sql     -- Cortex enrichment -> reviews_enriched (sentiment + category)
  03_insights.sql   -- sentiment by category/product + AI_AGG complaint summaries
```

## Run it

1. A Snowflake account with Cortex enabled (a role with `SNOWFLAKE.CORTEX_USER`, granted to `PUBLIC` by default).
2. Open a **Snowflake Notebook** on an XS warehouse.
3. Run the files in order:
   - `sql/01_data.sql` → creates `CORTEX_DEMO.PUBLIC.raw_reviews`
   - `sql/02_enrich.sql` → builds `reviews_enriched` with the AI-generated columns
   - `sql/03_insights.sql` → sentiment-by-product / by-topic analytics + AI complaint summaries

## Tech stack

Snowflake · Snowflake Cortex (`SENTIMENT`, `CLASSIFY_TEXT`, `AI_AGG`) · SQL · Medallion architecture · Snowflake Notebooks

---

> Data is synthetically generated for demonstration. Not affiliated with Snowflake.
