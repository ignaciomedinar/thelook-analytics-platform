# Modeling standard

This document defines how models in this project are layered, named, tested and reviewed.
Every pull request is checked against it. If a rule gets in the way, change the rule in a
pull request instead of breaking it quietly.

## 1. Layers

Data flows in one direction: **sources → staging → intermediate → marts**.
A model may only reference its own layer or the layer directly before it,
except that marts may also reference staging when no intermediate step adds value.

| Layer | Purpose | Materialization | Schema |
|---|---|---|---|
| Staging | One clean copy of each source table | view | `<target>_staging` |
| Intermediate | Reusable business logic and joins | view | `<target>_intermediate` |
| Marts | Tables people and tools query | table, or incremental when large | `<target>_marts` |

### Staging rules
- Exactly one staging model per source table. Only staging models call `source()`.
- Allowed: renaming, casting, lowercasing categories, and dropping columns.
- Not allowed: joins, filters, aggregations or business rules.
- Personal data is dropped here unless a documented use case needs it.
  Today that covers names, email, street address and IP address.

### Intermediate rules
- Each business definition lives in exactly one place. For example, net revenue
  is defined only in `int_order_items__enriched`.
- Intermediate models are not exposed to BI tools.

### Mart rules
- Each mart states its grain in the first line of its description: "Grain: one row per …".
- Facts are prefixed `fct_` and record events. Dimensions are prefixed `dim_` and describe entities.
- Marts exclude rows dated in the future with the `is_not_future()` macro,
  so every metric means "as of now". The source is synthetic and contains forward-dated rows.

## 2. Naming

| Object | Pattern | Example |
|---|---|---|
| Staging model | `stg_<source>__<table>` | `stg_thelook__orders` |
| Intermediate model | `int_<entity>__<verb or purpose>` | `int_order_items__enriched` |
| Fact | `fct_<event>` | `fct_orders` |
| Dimension | `dim_<entity>` | `dim_customers` |
| Properties file | `_<folder>__models.yml` | `_core__models.yml` |

Columns follow these patterns:
- **Primary keys** are `<entity>_id`, never a bare `id`.
- **Timestamps** end in `_at` and are UTC. **Dates** end in `_date`.
- **Booleans** start with `is_` or `has_`, or use a past-tense verb, such as `purchased`.
- **Money** is `NUMERIC`, never `FLOAT64`, so sums are exact.
- **Names** are lowercase `snake_case`, with no abbreviations a new hire wouldn't understand.

## 3. SQL style
- Use CTEs, not subqueries. Start with one import CTE per `ref()`, and end with `select * from <final_cte>`.
- Use explicit join types and qualified column names in every join.
- Write lowercase keywords and use 4-space indents. SQLFluff will enforce this once CI is added.

## 4. Testing

| Where | Required tests |
|---|---|
| Every model | `unique` and `not_null` on the primary key |
| Foreign keys in staging and marts | `relationships` to the parent model |
| Categorical columns with a fixed set of values | `accepted_values` |
| Business logic with edge cases | A dbt unit test |
| Marts used by BI or metrics | A model contract |

A pull request that adds a model without its primary key tests is not ready to merge.

## 5. Incremental models

Use `table` by default. A model becomes incremental only when all of these are true:
1. Its source is large and append-heavy, such as an event log.
2. A full rebuild is slow or expensive enough to matter.
3. Late-arriving data can be handled with a defined lookback window.

Every incremental model must document its lookback window and why that window is enough,
use a `unique_key` so reprocessed rows replace old ones, and be safe to `--full-refresh` at any time.

Reference example: `fct_sessions` reprocesses every session with an event in the last 3 days,
selected by session rather than by date. A session that started earlier but received
new events is rebuilt in full, not partially.

## 6. Documentation
- Every model has a description. Every primary key and every non-obvious column has one too.
- Known data quirks are written down where they occur, not left as tribal knowledge.

## 7. Environment constraints
Dev runs in the BigQuery sandbox, which has no billing. The sandbox blocks DML,
so incremental runs fail after the first build. It also expires partitions after 60 days.
Use `dbt build --full-refresh` in dev until billing is enabled.
