# WWW Company — Projet sales (Databricks)

Pipeline de données ventes &amp; stock, organisé selon les standards de [.assistant/assistant_instructions.md](.assistant/assistant_instructions.md) : structure de dossiers par étape, naming Unity Catalog `<environnement>.<domaine>_<couche>.<objet>`, SQL pour le métier, idempotence, tests dédiés.

## Flux de données (catalogue `dev`)

| Étape | Notebook / asset | Sorties Unity Catalog |
| --- | --- | --- |
| Ingestion (bronze) | `01_ingestion/sales/generate_test_data` | `dev.sales_bronze.{product,geography,sales,stock}` |
| Nettoyage (silver) | `02_transformation/sales/silver/clean_sales_stock` | `dev.sales_silver.{product,geography,sales,stock}` |
| Modèle métier (gold) | `02_transformation/sales/gold/build_gold_sales_stock` | `dev.sales_gold.{dim_product,dim_geography,fact_sales,fact_stock,agg_*,v_sales,v_stock}` |
| Exposition | `03_exposition/sales/dashboards/sales_stock_overview.lvdash.json` | Dashboard AI/BI sur les vues gold |
| Orchestration | `04_orchestration/sales/batch_pipelines/job_sales_etl.dbjob.json` | Job Lakeflow : ingest → clean_silver → build_gold, toutes les 3 h |
| Tests | `05_tests/sales/test_sales_stock` | 15 assertions (volumétrie, unicité, intégrité, cohérence CA silver = gold) |

Volumétries de référence : bronze 6 005 ventes (dont 5 lignes sales : doublon, orphelines, date future), 3 600 snapshots stock, 20 produits, 10 localisations ; silver 6 001 ventes ; CA total 8 567 762,08 EUR.

## Environnements

Catalogs `dev`, `qa`, `prod`, chacun avec les schémas `sales_bronze` / `sales_silver` / `sales_gold`. Seul `dev` est utilisé aujourd'hui ; `qa` et `prod` sont prêts pour un futur déploiement. Le pipeline se cible via le widget `catalog` (défaut `dev`), défini dans `utils/params` (notebook partagé via `%run`, fonction `init_env()`).

## Règles métier principales (silver)

- Dédoublonnage des ventes par `sale_id` (première occurrence par `sale_ts`).
- Jointures inner avec les dimensions : les ventes orphelines sont exclues.
- Pas de date de vente future.
- Statuts stock : `OK`, `LOW` (&lt; 50), `OUT` (= 0), `OVER` (&gt; 400).
- Grain stock silver : produit × entrepôt × jour (historique complet) ; `fact_stock` garde le dernier snapshot par produit × entrepôt.

## Divers

- `06_docs/architecture.md` : documentation d'architecture détaillée.
- `90_exploration/explore_sales_stock` : notebook de profilage (lecture seule).
- Tables Delta `MANAGED`, écritures idempotentes (overwrite + `CREATE OR REPLACE VIEW`).
- `requirements.txt` : uniquement pour une exécution hors Databricks.