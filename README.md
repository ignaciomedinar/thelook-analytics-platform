# thelook analytics platform

An analytics warehouse built on BigQuery's public `thelook_ecommerce` dataset, run like a team repo:
layered dbt models, tests, documented standards, and (coming next) a semantic layer, CI/CD and orchestration.

## Architecture

```
bigquery-public-data.thelook_ecommerce
        │
        ▼
 staging        7 views, one per source table: renamed, typed, personal data removed
        │
        ▼
 intermediate   business logic defined once (net revenue, order rollups)
        │
        ▼
 marts          fct_orders, fct_order_items, fct_sessions (incremental), dim_customers, dim_products
```

The rules behind this layout are in [docs/modeling-standard.md](docs/modeling-standard.md).

## Key decisions
- **Personal data is dropped in staging.** No downstream model needs names, emails or IP addresses, so they never leave the source.
- **Net revenue is defined in one model.** It excludes cancelled and returned items, and every mart and metric reuses it.
- **`fct_sessions` is the only incremental model.** Events is the largest source and only grows. Each run reprocesses sessions touched in the last 3 days, selected by session so long sessions are never split.
- **Marts exclude future-dated rows.** The dataset is synthetic and contains timestamps a few days ahead.

## Run it locally

Requires Python 3.11 and the Google Cloud CLI.

```bash
gcloud auth application-default login
python -m venv .venv && source .venv/Scripts/activate   # Windows Git Bash
pip install -r requirements.txt
dbt debug
dbt build --full-refresh
```

The profile uses your own Google login, so no keys are stored in the repo.
Set `GCP_PROJECT` to use a project other than the default.

## Roadmap
- [x] Weekend 1: staging, intermediate and marts, one incremental model, modeling standard
- [ ] Weekend 2: MetricFlow metrics, unit tests, contracts, source freshness
- [ ] Weekend 3: GitHub Actions with slim CI, SQLFluff, pre-commit, docs on GitHub Pages
- [ ] Weekend 4: Docker and Airflow with Cosmos

## Lessons learned
- **The BigQuery sandbox blocks incremental models.** It rejects MERGE statements and expires partitions after 60 days. I found this when the second incremental run failed and the table held only 60 days of sessions.
