# Databricks – Analyse des ventes (Sales)

Dépôt dédié à l'analyse des ventes, connecté à Databricks (notebooks, requêtes SQL et scripts Python).

> **Statut** : dépôt en cours d'initialisation. La structure et les sections ci-dessous sont à adapter au fur et à mesure.

## Objectifs

- Analyser les ventes (volumes, chiffre d'affaires, évolution dans le temps).
- Segmenter par dimensions utiles (produit, canal, zone géographique, client…) – *à préciser*.
- Produire des tableaux de bord et des extractions reproductibles.

## Prérequis

- Python 3.10+
- Accès à un workspace Databricks (habilitations validées par l'équipe en charge)
- Un SQL Warehouse ou un cluster accessible
- Git

## Installation

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

## Configuration de la connexion Databricks

Les identifiants **ne doivent jamais être committés** (ni token, ni mot de passe, ni clé).

Créer un fichier `.env` local (à ajouter au `.gitignore`) :

```env
DATABRICKS_HOST=https://<votre-workspace>.azuredatabricks.net
DATABRICKS_HTTP_PATH=/sql/1.0/warehouses/<id-warehouse>
DATABRICKS_TOKEN=<token-personnel>
```

Valeurs ci-dessus fictives. Privilégier l'authentification recommandée par la DSI/RSSI (ex. OAuth) plutôt qu'un token personnel si elle est disponible.

## Exemple d'utilisation

```python
import os
from dotenv import load_dotenv
from databricks import sql

load_dotenv()

with sql.connect(
    server_hostname=os.environ["DATABRICKS_HOST"].replace("https://", ""),
    http_path=os.environ["DATABRICKS_HTTP_PATH"],
    access_token=os.environ["DATABRICKS_TOKEN"],
) as conn:
    with conn.cursor() as cursor:
        cursor.execute("SELECT * FROM <catalog>.<schema>.<table_ventes> LIMIT 10")
        df = cursor.fetchall_arrow().to_pandas()

print(df.head())
```

## Structure prévue du dépôt

```
.
├── README.md
├── requirements.txt
├── notebooks/     # Notebooks d'analyse (à créer)
├── sql/           # Requêtes SQL réutilisables (à créer)
├── src/           # Code Python partagé (à créer)
└── tests/         # Tests (à créer)
```

## Bonnes pratiques

- Ne jamais versionner de données (extractions, exports) ni de secrets.
- Ne pas committer les sorties de notebooks contenant des données non publiques.
- Anonymiser / agréger les données clients avant tout partage.
- Faire relire les requêtes et analyses avant diffusion ou décision.

## À compléter

- Tables / schémas sources (catalogue, schéma, dictionnaire de données)
- Définition des indicateurs (CA, marge, périmètre, devise…)
- Contacts / responsables du dépôt
- Processus de déploiement (Databricks Repos, jobs, CI)
