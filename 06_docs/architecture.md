# Architecture — Domaine sales (WWW Company)

## Vue d'ensemble

Pipeline batch médallion (bronze → silver → gold) sur données synthétiques de ventes et de stock, orchestré par un Lakeflow Job, exposé via un dashboard AI/BI consommant la couche gold.

## Unity Catalog — nommage `<environnement>.<domaine>_<couche>.<objet>`

| Catalogue | Rôle |
| --- | --- |
| `dev` | Environnement de développement (courant) |
| `qa`, `prod` | Cibles de déploiement futures, créées mais non utilisées |

| Schéma | Couche | Contenu |
| --- | --- | --- |
| `dev.sales_bronze` | Bronze | Données source brutes, granularité d'origine : `product`, `geography`, `sales`, `stock` |
| `dev.sales_silver` | Silver | Données nettoyées, typées, validées, dédoublonnées : `product`, `geography`, `sales`, `stock` |
| `dev.sales_gold` | Gold | Modèle en étoile et agrégats : `fact_sales`, `fact_stock`, `dim_product`, `dim_geography`, `agg_sales_monthly`, `agg_sales_category`, `agg_sales_city`, `agg_stock_warehouse`, `agg_stock_status`, vues BI `v_sales`, `v_stock` |

## Flux de données

```text
01_ingestion/sales/generate_test_data     02_transformation/sales/silver/clean_sales_stock     02_transformation/sales/gold/build_gold_sales_stock
(bronze : source synthétique)     -->     (silver : dédoublonnage, intégrité     -->     (gold : faits, dimensions,
                                                   référentielle, grain préservé)               agrégats, vues BI)
```

- Bronze : ~6 005 ventes (dont 5 lignes volontairement sales pour l'exercice), 3 600 snapshots de stock (20 produits × 3 entrepôts × 60 jours), 20 produits, 10 localisations.
- Silver : ~6 001 ventes propres (grain : vente), stock historique complet (grain : produit × entrepôt × jour).
- Gold : `fact_sales` (grain : vente), `fact_stock` (dernier snapshot par produit × entrepôt), dimensions SCD2-ready, 5 agrégats, 2 vues d'exposition.

## Règles métier (nettoyage silver)

- Un doublon de `sale_id` : on garde la première occurrence (par `sale_ts`).
- Ventes avec FK produit ou géographie inconnue : exclues (jointures internes).
- Ventes datées dans le futur : exclues.
- Stock : `stock_status` ∈ {OK, LOW (< 50), OUT (= 0), OVER (> 400)} ; grain unique produit × entrepôt × jour.

## Exposition

- Dashboard `03_exposition/sales/dashboards/sales_stock_overview.lvdash.json` : consomme `dev.sales_gold.v_sales` / `v_stock` (aucune logique métier dupliquée).
- Exploration : `90_exploration/explore_sales_stock` en lecture seule.

## Orchestration

- Job `job_sales_etl` (Lakeflow Jobs) : `ingest` → `clean_silver` → `build_gold`, paramètre `catalog` (défaut `dev`), périodicité 3 h, `max_concurrent_runs` = 1. Chaque run régénère les données de test (voulu : le dashboard reflète le dernier run).

## Améliorations proposées (non implémentées)

- Source réelle : remplacer la génération synthétique par Auto Loader / Lakeflow Connect, déclencheur sur arrivée de fichiers.
- Incremental : MERGE sur `fact_sales` au lieu d'overwrite ; SCD Type 2 effectif sur `dim_product`.
- Déploiement : Declarative Automation Bundle multi-cibles (dev/qa/prod) + CI/CD.