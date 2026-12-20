# Databricks – Analyse des ventes (Sales)

Dépôt d'analyse des ventes, utilisé **depuis l'UI Databricks** (Repos / Git folders). VS Code sert uniquement à éditer la documentation et la configuration : aucune connexion à Databricks n'est nécessaire en local.

> **Statut** : dépôt en cours d'initialisation. Les sections sont à adapter au fur et à mesure.

## Objectifs

- Analyser les ventes (volumes, chiffre d'affaires, évolution dans le temps).
- Segmenter par dimensions utiles (produit, canal, zone géographique, client…) – *à préciser*.
- Produire des analyses et tableaux de bord reproductibles.

## Structure du repo

```
.
├── .assistant/
│   └── instructions.md    # Instructions pour Genie Code
├── notebooks/
│   ├── 00_setup/          # Paramètres, config, création de schémas/tables
│   ├── 01_ingestion/      # Sources brutes (bronze)
│   ├── 02_transformation/ # Nettoyage, typage, jointures (silver)
│   ├── 03_analysis/       # Agrégations et KPI (gold)
│   ├── 04_visualization/  # Graphiques, tableaux de bord
│   └── 99_exploration/    # Brouillons, jamais en production
├── src/                   # Code Python réutilisable
├── sql/                   # Requêtes SQL réutilisables
├── tests/
└── docs/                  # Dictionnaire de données, définitions des KPI
```

Les dossiers sont créés au fil de l'eau depuis Databricks. Les règles détaillées suivies par Genie Code sont dans [.assistant/instructions.md](.assistant/instructions.md).

## Utilisation avec Genie Code

Le fichier [.assistant/instructions.md](.assistant/instructions.md) décrit comment organiser les notebooks (un dossier et un notebook par étape, couches bronze/silver/gold, paramètres via widgets, etc.). Il doit être pris en compte par Genie Code ; voir la documentation Databricks pour l'emplacement exact attendu selon votre workspace (instructions utilisateur ou workspace).

## Dépendances

Les notebooks s'exécutent sur le runtime Databricks, qui fournit déjà pandas, numpy, matplotlib, plotly, etc. Le fichier [requirements.txt](requirements.txt) liste uniquement ce qui serait nécessaire en cas d'exécution hors Databricks.

## Bonnes pratiques

- Ne jamais versionner de données (extractions, exports) ni de secrets ; utiliser les Databricks secrets.
- Nettoyer les sorties de notebooks contenant des données non publiques avant commit.
- Anonymiser / agréger les données clients avant tout partage.
- Faire relire les requêtes et analyses avant diffusion ou décision.

## À compléter

- Tables / schémas sources (catalogue, schéma, dictionnaire de données)
- Définition des indicateurs (CA, marge, périmètre, devise…)
- Contacts / responsables du dépôt
- Processus de déploiement (jobs, CI)
