# Architecture — Sales domain (WWW Company)

## Overview

Batch medallion pipeline (bronze → silver → gold) on synthetic sales and stock data, orchestrated by a Lakeflow Job, exposed through an AI/BI dashboard consuming the gold layer.

## Unity Catalog — naming `<environment>.<domain>_<layer>.<object>`

| Catalog | Role |
| --- | --- |
| `dev` | Development environment (current) |
| `qa`, `prod` | Future deployment targets, created but unused |

| Schema | Layer | Content |
| --- | --- | --- |
| `dev.sales_bronze` | Bronze | Raw source data, original granularity: `product`, `geography`, `sales`, `stock` |
| `dev.sales_silver` | Silver | Cleaned, typed, validated, deduplicated data: `product`, `geography`, `sales`, `stock` |
| `dev.sales_gold` | Gold | Star schema and aggregates: `fact_sales`, `fact_stock`, `dim_product`, `dim_geography`, `agg_sales_monthly`, `agg_sales_category`, `agg_sales_city`, `agg_stock_warehouse`, `agg_stock_status`, BI views `v_sales`, `v_stock` |

## Data flow

```text
01_ingestion/generate_test_data     02_transformation/silver/clean_sales_stock     02_transformation/gold/build_gold_sales_stock
(bronze: synthetic source)   -->   (silver: dedup, referential        -->   (gold: facts, dimensions,
                                          integrity, preserved grain)             aggregates, BI views)
```

- Bronze: ~6,005 sales (incl. 5 deliberately dirty rows for the exercise), 3,600 stock snapshots (20 products × 3 warehouses × 60 days), 20 products, 10 locations.
- Silver: ~6,001 clean sales (grain: one sale), full stock history (grain: product × warehouse × day).
- Gold: `fact_sales` (grain: one sale), `fact_stock` (latest snapshot per product × warehouse), SCD2-ready dimensions, 5 aggregates, 2 exposure views.

## Business rules (silver cleaning)

- Duplicate `sale_id`: keep the first occurrence (by `sale_ts`).
- Sales with an unknown product or geography FK: excluded (inner joins).
- Future-dated sales: excluded.
- Stock: `stock_status` ∈ {OK, LOW (< 50), OUT (= 0), OVER (> 400)}; unique grain product × warehouse × day.

## Exposition

- Dashboard `03_exposition/dashboards/sales_stock_overview.lvdash.json`: consumes `dev.sales_gold.v_sales` / `v_stock` (no duplicated business logic).
- Exploration: `90_exploration/explore_sales_stock`, read-only.

## Orchestration

- Job `job_sales_etl` (Lakeflow Jobs): `ingest` → `clean_silver` → `build_gold`, `catalog` parameter (default `dev`), 3-hour schedule, `max_concurrent_runs` = 1. Each run regenerates the test data (intended: the dashboard reflects the latest run).

## Proposed improvements (not implemented)

- Real source: replace the synthetic generation with Auto Loader / Lakeflow Connect, triggered on file arrival.
- Incremental: MERGE on `fact_sales` instead of overwrite; effective SCD Type 2 on `dim_product`.
- Deployment: multi-target Declarative Automation Bundle (dev/qa/prod) + CI/CD.