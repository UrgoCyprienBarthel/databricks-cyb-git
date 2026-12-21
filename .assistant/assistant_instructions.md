# Databricks Development Standards

Build simple, maintainable data solutions in DEV, following the medallion architecture. Reuse existing assets and create only what is needed. Design for future scalability and deployment without overengineering the current solution.

## 1. Project structure

```text
project_name/
├── README.md
├── .gitignore
├── AGENTS.md              # Optional project instructions
├── requirements.txt      # If needed
├── databricks.yml         # If using Bundles
├── utils/                 # Reusable helpers, incl. the shared params notebook (see §6)
├── 01_ingestion/
├── 02_transformation/
│   ├── silver/
│   └── gold/
├── 03_exposition/
│   ├── dashboards/
│   ├── metric_views/
│   ├── apps/
│   └── agents/
├── 04_orchestration/
│   ├── batch_pipelines/
│   ├── declarative_pipelines/
│   └── compute_params/
├── 05_tests/
├── 06_docs/
└── 90_exploration/
```

- No per-domain folders: the domain is encoded in Unity Catalog schema names (`sales_bronze`, `sales_gold`), not in the folder tree. Add domain subfolders only if the project genuinely covers several domains.
- Use `utils` for reusable helpers (notably the shared `params` notebook, see §6) and `90_exploration` for experiments.

## 2. Data architecture

| Code location | Target layer | Purpose |
| --- | --- | --- |
| `01_ingestion/` | Bronze | Ingest or generate source data, preserving its original granularity and values. |
| `02_transformation/silver/` | Silver | Clean, type, validate, deduplicate and enrich data. |
| `02_transformation/gold/` | Gold | Apply business logic, create facts, dimensions, aggregates and semantic models. |

Place transformation code in its output layer. Dashboards, apps and agents should primarily consume Gold datasets and governed metrics, without duplicating business logic.

When you build a dashboard or any other exposition asset:

- Define its KPIs as Unity Catalog metric views first, in the gold schema of the target environment (e.g. `dev.sales_gold.metric_sales`), and point the dashboard's datasets at them via `asset_name` — never embed local metric-view YAML or SQL inside the dashboard file.
- Keep the source of truth in the repo: each metric view's DDL (`CREATE VIEW ... WITH METRICS LANGUAGE YAML`) as a `.sql` file in `03_exposition/metric_views/` named after the view, and every dashboard definition (`.lvdash.json`) in `03_exposition/dashboards/`. Commit the DDL with the dev catalog prefix and a comment noting to replace the prefix when deploying to qa/prod.
- Grant `SELECT` on the metric views (plus `USE CATALOG`/`USE SCHEMA`) so other people and assets can consume them.

## 3. Unity Catalog and naming

Use `<environment>.<domain>_<layer>.<object_name>` with lowercase English `snake_case` names. Use `dev` or the available authorized development catalog. QA and PROD are future deployment targets. Parameterize the target catalog and use fully qualified names.

Write all project content in English: code comments, notebook titles and markdown cells, table, column and view names, table comments, job, pipeline and dashboard names, documentation, and commit messages.

```text
dev.sales_bronze.orders
dev.sales_silver.orders
dev.sales_gold.fact_sales
dev.common_gold.dim_product
```

- Bronze and Silver: use descriptive entity names (`orders`, `customers`).
- Gold: `fact_<subject>`, `dim_<entity>`, `agg_<subject>_<grain>`.
- Views: `v_<subject>`; metric views: `metric_<subject>`.
- Notebooks and scripts: action-oriented names such as `ingest_orders`, `generate_synthetic_orders`, `clean_orders`, `build_fact_sales`.
- Jobs: `job_<purpose>`; pipelines: `pipeline_<purpose>`.
- Avoid numeric prefixes in data object names.

## 4. Implementation and quality

- Prefer SQL for business transformations, Python for data generation and programmatic tasks, and PySpark when distributed programmatic processing is needed. Use Pandas for small local datasets only.
- Use public or synthetic data; generate reproducible samples and relevant edge cases. Never use confidential data or hardcode secrets.
- Use managed Delta tables for persisted data by default; choose views or other table types when appropriate.
- Define the expected output granularity and join keys. Validate nulls, uniqueness, join cardinality and business results as relevant.
- Review generated code before execution. Prefer scalable Spark operations and avoid unbounded `collect()` or `toPandas()`.
- Make reruns safe; consider incremental processing where useful. Do not overwrite or delete existing data without authorization.
- Keep standalone tests in `05_tests`; keep declarative expectations alongside their dataset definitions.

## 5. Orchestration and deployment

Use Lakeflow Jobs for task dependencies and Lakeflow Spark Declarative Pipelines for declarative data dependencies when appropriate. Keep transformation code separate from orchestration configurations. Folder numbering does not determine execution order.

Design the project to support future deployment with Databricks Declarative Automation Bundles. Add a lightweight `databricks.yml` only when useful, with DEV as the default target and parameterized configurations for future environments. Do not deploy to QA/PROD or implement CI/CD unless explicitly requested.

## 6. Environment parameterization

Select the environment with a single parameter — the target catalog — defaulting to `dev`, with `qa` and `prod` as future deployment targets. Never hardcode a catalog in pipeline code beyond the widget default; derive everything else from naming conventions so there is no environment map to maintain.

- Keep a shared **notebook** `utils/params` (a notebook, not a `.py` file — `%run` targets notebooks). It defines the `catalog` widget with default `dev` and exposes `init_env()` returning the layer locations, e.g. `{"catalog": "dev", "bronze": "dev.sales_bronze", "silver": "dev.sales_silver", "gold": "dev.sales_gold"}`.
- Start every pipeline notebook with `%run ../utils/params` (adjust the relative depth), then `ENV = init_env()` and reference tables as `spark.table(f"{ENV['silver']}.orders")` or equivalent.
- Jobs inject the environment via `base_parameters {"catalog": "<env>"}` on each notebook task; a manual run just changes the widget value in the notebook header. Prefer one job per environment when schedules differ.
- Pipelines only read shared sources (e.g. a common raw/bronze zone) and write exclusively to their own environment's schemas.

## 7. Working approach

Clarify requirements, assumptions and expected results before coding. Build and validate the pipeline in small steps. Document the main architecture and business rules in a concise README. Deliver a working end-to-end solution first, and distinguish implemented features from proposed production improvements (scalability, incremental processing, monitoring and CI/CD).
