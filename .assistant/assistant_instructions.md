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
├── utils/
├── 01_ingestion/
│   └── <domain>/
│       └── source_params/
├── 02_transformation/
│   └── <domain>/
│       ├── silver/
│       └── gold/
│           └── semantic_models/
├── 03_exposition/
│   └── <domain>/
│       ├── dashboards/
│       ├── apps/
│       └── agents/
├── 04_orchestration/
│   └── <domain>/
│       ├── batch_pipelines/
│       ├── declarative_pipelines/
│       └── compute_params/
├── 05_tests/
│   └── <domain>/
├── 06_docs/
└── 90_exploration/
```

- Replace `<domain>` with the business domain (`sales`, `inventory`, `finance`, etc.) or `common` for shared data and transformations.
- Use `utils` for reusable technical functions and `90_exploration` for experiments.

## 2. Data architecture

| Code location | Target layer | Purpose |
| --- | --- | --- |
| `01_ingestion/<domain>/` | Bronze | Ingest or generate source data, preserving its original granularity and values. |
| `02_transformation/<domain>/silver/` | Silver | Clean, type, validate, deduplicate and enrich data. |
| `02_transformation/<domain>/gold/` | Gold | Apply business logic, create facts, dimensions, aggregates and semantic models. |

Place transformation code in its output layer. Dashboards, apps and agents should primarily consume Gold datasets and governed metrics, without duplicating business logic.

## 3. Unity Catalog and naming

Use `<environment>.<domain>_<layer>.<object_name>` with lowercase English `snake_case` names. Use `dev` or the available authorized development catalog. QA and PROD are future deployment targets. Parameterize the target catalog and use fully qualified names.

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
- Jobs: `job_<domain>_<purpose>`; pipelines: `pipeline_<domain>_<purpose>`.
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

## 6. Working approach

Clarify requirements, assumptions and expected results before coding. Build and validate the pipeline in small steps. Document the main architecture and business rules in a concise README. Deliver a working end-to-end solution first, and distinguish implemented features from proposed production improvements (scalability, incremental processing, monitoring and CI/CD).
