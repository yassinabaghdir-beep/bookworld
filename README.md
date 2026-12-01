# BookWorld – Pipeline de données et API des ventes par pays

Projet final du bootcamp Data Analyst DataBird (RNCP37827 – Bloc 01) – Yassin Abaghdir, 2026.

---

## Présentation

BookWorld est une librairie en ligne fictive qui vend des livres dans plusieurs pays. L'objectif du projet est de calculer **le chiffre d'affaires réalisé dans chaque pays**, en livres sterling (£) et en euros (€).

Les données nécessaires sont réparties entre 4 sources. Le projet est donc composé de deux parties :

1. **Une pipeline de données** (`pipeline.py`), qui fonctionne en 3 étapes, appelées **ETL** :
   - **Extract** : récupérer les données des 4 sources ;
   - **Transform** : les nettoyer, les relier entre elles et calculer le chiffre d'affaires par pays ;
   - **Load** : enregistrer le résultat dans une base de données SQLite (`bookworld_final.db`).
2. **Une API** (`api.py`), qui permet de consulter ces résultats. Elle est protégée par une **clé** (un mot de passe) : sans la bonne clé, l'accès est refusé.

### Les 4 sources de données

| Source | Contenu |
|---|---|
| `sales_raw.csv` | Les 240 ventes brutes (date, livre, pays, canal de vente, quantité, remise, nom du client) |
| `bookworld_reference.db` | Les données de référence de l'entreprise (pays, canaux de vente, catégories) |
| Site books.toscrape.com | Le prix de chaque livre, récupéré automatiquement sur le site (*scraping*) |
| API Frankfurter | Le taux de change £ → € à la date de chaque vente (service gratuit, sans inscription) |

### Protection des données personnelles (RGPD)

Le fichier des ventes contient le prénom et le nom des clients. La pipeline **supprime ces colonnes** avant d'enregistrer les données : la base finale, et donc l'API, ne contiennent aucune information permettant d'identifier un client.

---

## Rôle de chaque fichier

| Fichier | Rôle |
|---|---|
| `pipeline.py` | La pipeline ETL : récupère les 4 sources, calcule et crée la base finale |
| `api.py` | L'API qui donne accès aux résultats, protégée par une clé |
| `sales_raw.csv` | Source : les ventes brutes |
| `bookworld_reference.db` | Source : les données de référence (pays, canaux, catégories) |
| `bookworld_final.db` | La base finale créée par la pipeline (sans noms ni prénoms) |
| `schema_final.sql` | La structure de la base finale : ses tables et les liens entre elles |
| `queries.sql` | Les requêtes SQL d'extraction utilisées par la pipeline sur `bookworld_reference.db` : un filtre (pays du référentiel dont le code et le nom sont renseignés) et un enrichissement (canaux de vente). En bonus, deux requêtes d'analyse sur la base finale |
| `schema_final.png` | Le schéma de la base finale (modèle en étoile) |
| `BookWorld_Rapport_Yassin_Abaghdir.docx` | Le rapport du projet (démarche, choix, résultats et limites) |
| `requirements.txt` | La liste des librairies Python à installer |
| `.env.example` | Un modèle pour créer le fichier `.env` qui contient la clé de l'API |
| `.gitignore` | La liste des fichiers à ne pas publier sur GitHub (notamment `.env`, qui contient la clé) |

### Contenu de la base finale

La base `bookworld_final.db` suit un modèle en étoile (voir `schema_final.sql` et `schema_final.png`) :

| Table | Lignes | Contenu |
|---|---|---|
| `sales` | 240 | Table de faits : une ligne par vente, avec le prix du livre (`price_gbp`), le taux de change du jour (`taux_gbp_eur`) et le chiffre d'affaires en £ et en € |
| `books` | 20 | Les livres vendus : identifiant, titre, prix en £ |
| `countries` | 11 | Les 10 pays du référentiel (seules les lignes sans code ou sans nom seraient écartées) + les Pays-Bas (NL), absents du référentiel et ajoutés par la pipeline. Aucun pays n'est exclu par zone géographique : une future vente aux États-Unis ou au Canada sera prise en compte |
| `channels` | 4 | Les canaux de vente |
| `sales_by_country` | 8 | Le résultat : le chiffre d'affaires par pays, lu par l'API |

La table `category_rules` du référentiel n'est pas reprise dans la base finale : aucune source ne relie un livre à une catégorie, et elle n'est pas nécessaire au calcul du chiffre d'affaires par pays.

> **Note :** les fichiers `.db` sont des bases de données SQLite. GitHub ne peut pas afficher leur contenu ; pour les consulter, il faut un logiciel comme [DB Browser for SQLite](https://sqlitebrowser.org/) (gratuit).

---

## Prérequis

- **Une connexion Internet** : la pipeline en a besoin pour récupérer les prix et les taux de change.
- **Python 3** installé sur l'ordinateur.
  - Pour vérifier, ouvrez un terminal (voir ci-dessous) et tapez `python --version`. Un numéro de version doit s'afficher (par exemple `Python 3.12.0`).
  - Sinon, téléchargez Python sur [python.org](https://www.python.org/downloads/). **Sur Windows, cochez la case « Add Python to PATH »** pendant l'installation.

### Ouvrir un terminal

Le terminal est la fenêtre dans laquelle on tape les commandes de ce guide. On tape la commande, puis on appuie sur **Entrée**.

- **Windows** : touche Windows → tapez `PowerShell` → Entrée.
- **Mac** : Cmd + Espace → tapez `Terminal` → Entrée.

---

## Étape 1 – Télécharger le projet

**Sans Git (méthode la plus simple) :**

1. Sur la page GitHub du projet, cliquez sur le bouton vert **`<> Code`**, puis sur **`Download ZIP`**.
2. Dans votre dossier Téléchargements, faites un clic droit sur le fichier ZIP → **Extraire tout**.
3. Vous obtenez un dossier `bookworld` (ou `bookworld-main`).

**Avec Git :**

```bash
git clone https://github.com/yassinabaghdir-beep/bookworld.git
```

Ou en SSH, si une clé SSH est associée à votre compte GitHub :

```bash
git clone git@github.com:yassinabaghdir-beep/bookworld.git
```

---

## Étape 2 – Se placer dans le dossier du projet

Les commandes suivantes doivent **obligatoirement** être lancées **depuis le dossier du projet**.

> **Important :** `pipeline.py` et `api.py` cherchent leurs fichiers (`sales_raw.csv`, `bookworld_reference.db`, `bookworld_final.db`) **dans le dossier où se trouve le terminal**, et non dans le dossier où se trouvent les scripts. Si le terminal est placé ailleurs, les fichiers sont introuvables et la pipeline s'arrête, ou une base vide est créée au mauvais endroit.

- **Windows** : ouvrez le dossier du projet dans l'Explorateur de fichiers, faites un clic droit dans une zone vide → **Ouvrir dans le Terminal**.
- **Ou**, dans un terminal déjà ouvert, utilisez la commande `cd` (« changer de dossier ») suivie du chemin du dossier, par exemple :

```bash
cd Downloads/bookworld
```

> Si vous avez téléchargé le ZIP, le dossier s'appelle sans doute `bookworld-main` : adaptez la commande (`cd Downloads/bookworld-main`).

Pour vérifier que vous êtes au bon endroit, tapez `ls` : la liste doit contenir `pipeline.py`, `api.py`, `sales_raw.csv` et `bookworld_reference.db`.

**Ne lancez pas** les scripts en indiquant leur chemin depuis un autre dossier (par exemple `python Downloads/bookworld/pipeline.py`) : placez-vous d'abord dans le dossier, puis tapez `python pipeline.py`.

---

## Étape 3 – Installer les librairies

```bash
pip install -r requirements.txt
```

Cette commande installe toutes les librairies listées dans `requirements.txt` (pandas, requests, beautifulsoup4, flask, python-dotenv). L'installation peut prendre une minute.

---

## Étape 4 – Lancer la pipeline

```bash
python pipeline.py
```

Le terminal affiche le déroulement de chaque étape. À la fin, vous devez notamment voir :
- **240 ventes** lues ;
- **0** vente sans prix, sans taux de change ou sans pays ;
- **8 pays** dans le résultat.

Le fichier `bookworld_final.db` est alors créé (ou mis à jour) dans le dossier où se trouve le terminal, c'est-à-dire le dossier du projet si l'étape 2 a été suivie. La pipeline peut être relancée autant de fois que nécessaire : la base est recréée à chaque fois.

En cas de problème sur une source (fichier absent, site ou API inaccessible), la pipeline s'arrête et affiche un message qui indique la source en cause.

---

## Étape 5 – Créer la clé de l'API

L'API est protégée par une clé que vous choisissez vous-même. Elle est stockée dans un fichier `.env`, qui n'est jamais publié sur GitHub.

1. Dans le dossier du projet, faites une **copie** du fichier `.env.example`.
2. Renommez la copie en **`.env`** (exactement ce nom, sans rien avant le point).
3. Ouvrez `.env` avec le Bloc-notes. Il contient :
   ```
   API_KEY=saisir_votre_cle
   ```
4. Remplacez `saisir_votre_cle` par la clé de votre choix, sans espace. Par exemple :
   ```
   API_KEY=MaCle2026
   ```
5. Enregistrez le fichier.

> Sur Windows, si l'extension des fichiers est masquée, vérifiez que le fichier ne s'appelle pas `.env.txt`.

---

## Étape 6 – Lancer l'API

Toujours **depuis le dossier du projet** (voir l'étape 2) :

```bash
python api.py
```

Le terminal affiche l'adresse `http://127.0.0.1:5000`. `127.0.0.1` désigne votre propre ordinateur : l'API fonctionne en local.

**Laissez ce terminal ouvert** : le fermer arrête l'API.

---

## Étape 7 – Interroger l'API

Ouvrez **un deuxième terminal** dans le dossier du projet (le premier doit continuer à faire tourner l'API).

Chaque demande doit contenir la clé dans un **en-tête** (une information envoyée avec la demande) nommé `X-API-Key`. Dans les commandes ci-dessous, remplacez `MaCle2026` par la clé inscrite dans votre fichier `.env`.

**Windows (PowerShell) :**

```powershell
Invoke-RestMethod http://127.0.0.1:5000/health -Headers @{"X-API-Key"="MaCle2026"}
```

```powershell
Invoke-RestMethod http://127.0.0.1:5000/sales-by-country -Headers @{"X-API-Key"="MaCle2026"}
```

**Mac / Linux :**

```bash
curl -H "X-API-Key: MaCle2026" http://127.0.0.1:5000/health
```

```bash
curl -H "X-API-Key: MaCle2026" http://127.0.0.1:5000/sales-by-country
```

Le détail des réponses est décrit plus bas, dans la [documentation de l'API](#documentation-de-lapi).

### Vérifier la protection

Sans clé (ou avec une mauvaise clé), l'API refuse l'accès :

```powershell
Invoke-RestMethod http://127.0.0.1:5000/health
```

Réponse : `Cle API invalide ou absente` avec le code d'erreur **401** (accès non autorisé). C'est le comportement attendu.

> **Pourquoi l'API ne s'ouvre-t-elle pas dans un navigateur ?** Un navigateur (Chrome, Edge…) n'envoie pas l'en-tête `X-API-Key`. L'API refuse donc l'accès : c'est voulu. Elle s'utilise depuis un terminal, ou depuis un autre programme (tableau de bord, application…).

### Arrêter l'API

Dans le terminal où tourne l'API, appuyez sur **Ctrl + C**.

---

## Documentation de l'API

L'API est développée avec Flask. Elle lit la base `bookworld_final.db` et renvoie les résultats au format JSON.

- **Adresse de base** : `http://127.0.0.1:5000` (une fois `python api.py` lancé)
- **Authentification** : chaque requête doit contenir l'en-tête `X-API-Key` avec la clé définie dans le fichier `.env` (`API_KEY=...`)

### Résumé des routes

| Route | Méthode | Entrée attendue | Sortie | Erreurs possibles |
|---|---|---|---|---|
| `/health` | GET | En-tête `X-API-Key` | `{"status": "ok"}` : l'API fonctionne | 401, 404, 405 |
| `/sales-by-country` | GET | En-tête `X-API-Key` | Les ventes agrégées par pays (JSON) | 401, 404, 405 |

### GET /health

Vérifie que l'API fonctionne.

Réponse (200) :

```json
{"status": "ok"}
```

### GET /sales-by-country

Renvoie le contenu de la table `sales_by_country` : les 8 pays, triés du chiffre d'affaires en euros le plus élevé au plus faible.

Champs renvoyés pour chaque pays :

| Champ | Description |
|---|---|
| `country_code` | Code du pays (ex. FR) |
| `country_name` | Nom du pays |
| `total_orders` | Nombre de commandes |
| `total_quantity` | Nombre de livres vendus |
| `total_revenue_gbp` | Chiffre d'affaires en livres sterling |
| `total_revenue_eur` | Chiffre d'affaires en euros (taux à la date de chaque vente) |

Exemple de réponse (200), limité à un pays :

```json
[
  {
    "country_code": "FR",
    "country_name": "France",
    "total_orders": 56,
    "total_quantity": 130,
    "total_revenue_gbp": 3979.2,
    "total_revenue_eur": 4718.74
  }
]
```

### Codes d'erreur

| Code | Signification |
|---|---|
| 401 | Clé API absente ou invalide : `{"error": "Cle API invalide ou absente"}` |
| 404 | Route inexistante (ex. `/sales_by_country` avec des underscores au lieu de tirets) |
| 405 | Méthode non autorisée (ex. une requête POST au lieu de GET) |

---

## Problèmes fréquents

| Message | Cause | Solution |
|---|---|---|
| `python n'est pas reconnu…` | Python n'est pas installé, ou la case « Add Python to PATH » n'a pas été cochée | Réinstaller Python en cochant la case |
| `No such file or directory` / fichier introuvable | Le terminal n'est pas dans le dossier du projet | Refaire l'étape 2, puis relancer la commande |
| `no such table` (l'API répond par une erreur) | L'API a été lancée hors du dossier du projet : elle a créé une base vide à cet endroit | Supprimer ce `bookworld_final.db` vide, refaire l'étape 2, puis relancer `python api.py` |
| `ModuleNotFoundError` | Les librairies ne sont pas installées | Refaire l'étape 3 |
| `KeyError: 'API_KEY'` | Le fichier `.env` est absent ou mal nommé | Refaire l'étape 5 |
| `Cle API invalide ou absente` | La clé envoyée est différente de celle du fichier `.env` | Vérifier que les deux clés sont identiques |
| Le deuxième terminal n'obtient pas de réponse | L'API n'est pas lancée | Vérifier que `python api.py` tourne dans le premier terminal |
