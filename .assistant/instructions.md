# Instructions pour Genie Code – Repo d'analyse des ventes (Sales)

Ce repo est utilisé uniquement depuis l'UI Databricks. Il sert à analyser des ventes. Respecte toujours les règles ci-dessous.

## 1. Structure du repo (obligatoire)

Ne crée jamais de notebook à la racine. Place chaque notebook dans le dossier correspondant à son étape :

```
.
├── notebooks/
│   ├── 00_setup/          # Paramètres, config, création de schémas/tables
│   ├── 01_ingestion/      # Lecture des sources brutes (couche bronze)
│   ├── 02_transformation/ # Nettoyage, typage, jointures (couche silver)
│   ├── 03_analysis/       # Agrégations et KPI métier (couche gold)
│   ├── 04_visualization/  # Graphiques, tableaux de bord
│   └── 99_exploration/    # Brouillons ad hoc, jamais en production
├── src/                   # Fonctions Python réutilisables (.py)
├── sql/                   # Requêtes SQL réutilisables
├── tests/                 # Tests des fonctions de src/
└── docs/                  # Dictionnaire de données, définitions des KPI
```

- Crée les dossiers manquants plutôt que de déroger à la structure.
- Nom des notebooks : `NN_verbe_objet` en snake_case (ex. `01_ingest_sales_orders`).

## 2. Séparation des étapes

- **Un notebook = une étape = une responsabilité.** Ne mélange jamais ingestion, transformation, analyse et visualisation dans le même notebook.
- Chaque étape lit la sortie de la précédente via une table (Unity Catalog), pas via une variable ou un fichier temporaire.
- Couches : bronze (brut, non modifié) → silver (nettoyé, typé) → gold (agrégé, prêt pour l'analyse).
- Ne modifie jamais les données brutes. Les transformations vont dans une nouvelle table.
- Extrais la logique réutilisable dans `src/` et importe-la, au lieu de copier-coller entre notebooks.

## 3. Structure interne d'un notebook

1. Cellule markdown : titre, objectif, tables en entrée, tables en sortie.
2. Paramètres via widgets (`dbutils.widgets`) : catalogue, schéma, dates. Aucune valeur en dur dans le code.
3. Imports et configuration.
4. Étapes numérotées, chacune introduite par un titre markdown.
5. Contrôles de qualité simples (comptage de lignes, valeurs nulles, doublons).
6. Écriture du résultat dans une table, puis résumé final.

## 4. Conventions de code

- Privilégie SQL ou PySpark pour les volumes importants. N'utilise pandas que sur des données déjà agrégées et de petite taille.
- Nommage des tables : `<catalog>.<schema>.<couche>_<objet>` (ex. `bronze_sales_orders`, `silver_sales_orders`, `gold_sales_monthly`).
- Colonnes en snake_case. Types explicites. Aucun `SELECT *` hors exploration.
- Commente le « pourquoi », pas le « quoi ». Écris les fonctions avec docstring.
- Code idempotent : relancer un notebook ne doit pas dupliquer les données (`overwrite` ou `MERGE`).

## 5. Données et sécurité

- Aucun secret, token ou mot de passe dans le code. Utilise les Databricks secrets.
- Ne committe pas de sorties de cellules contenant des données non publiques : nettoie-les avant commit.
- N'écris pas de données personnelles ou clients en clair dans les notebooks, les commentaires ou les exemples. Agrège ou anonymise.
- N'invente ni table, ni colonne, ni définition de KPI. Si une information manque, pose la question ou indique-la clairement comme hypothèse.

## 6. Façon de répondre

- Avant de créer des notebooks, annonce brièvement le plan (étapes, dossiers, tables d'entrée et de sortie).
- Réponds en français.
- Signale les hypothèses et les points à valider. Les analyses et chiffres produits doivent être relus par un humain avant toute diffusion ou décision.
