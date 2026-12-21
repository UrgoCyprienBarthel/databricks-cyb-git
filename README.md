# WWW Company — Sales project (Databricks)

Sales & stock data pipeline, organized per the standards in [.assistant/assistant_instructions.md](.assistant/assistant_instructions.md): step-based folder structure, Unity Catalog naming `<environment>.<domain>_<layer>.<object>`, idempotent writes, dedicated tests.

## Data flow (catalog `dev`)

| Step | Notebook / asset | Unity Catalog outputs |
| --- | --- | --- |
| Ingestion (bronze) | `01_ingestion/generate_test_data` | `dev.sales_bronze.{product,geography,sales,stock}` |
| Cleaning (silver) | `02_transformation/silver/clean_sales_stock` | `dev.sales_silver.{product,geography,sales,stock}` |
| Business model (gold) | `02_transformation/gold/build_gold_sales_stock` | `dev.sales_gold.{dim_product,dim_geography,fact_sales,fact_stock,agg_*,v_sales,v_stock}` |
| Exposition | `03_exposition/dashboards/sales_stock_overview.lvdash.json` | AI/BI dashboard on the gold views |
| Orchestration | `04_orchestration/batch_pipelines/job_sales_etl.dbjob.json` | Lakeflow job: ingest → clean_silver → build_gold, every 3 hours |
| Tests | `05_tests/test_sales_stock` | 15 assertions (volumes, uniqueness, integrity, silver = gold revenue consistency) |

Reference volumes: bronze 6,005 sales (incl. 5 dirty rows: duplicate, orphans, future date), 3,600 stock snapshots, 20 products, 10 locations; silver 6,001 sales; total revenue 8,567,762.08 EUR.

## Environments

Catalogs `dev`, `qa`, `prod`, each with schemas `sales_bronze` / `sales_silver` / `sales_gold`. Only `dev` is used today; `qa` and `prod` are ready for future deployment. The pipeline targets the environment through the `catalog` widget (default `dev`), defined in `utils/params` (shared notebook invoked via `%run`, `init_env()` function).

## Main business rules (silver)

- Sales deduplicated by `sale_id` (first occurrence by `sale_ts`).
- Inner joins with dimensions: orphan sales are excluded.
- No future sale dates.
- Stock statuses: `OK`, `LOW` (< 50), `OUT` (= 0), `OVER` (> 400).
- Silver stock grain: product × warehouse × day (full history); `fact_stock` keeps the latest snapshot per product × warehouse.

## Miscellaneous

- `06_docs/architecture.md`: detailed architecture documentation.
- `90_exploration/explore_sales_stock`: read-only profiling notebook.
- Delta `MANAGED` tables, idempotent writes (overwrite + `CREATE OR REPLACE VIEW`).
- `requirements.txt`: only for running outside Databricks.