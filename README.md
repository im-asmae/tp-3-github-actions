# TP 3 — Automatisation des tests et CI/CD avec GitHub Actions, Jenkins et Docker

Ce projet met en pratique les principes de l'intégration continue (CI) et de l'automatisation des processus DevOps à travers une application Python, une suite de tests automatisés, des pipelines GitHub Actions et Jenkins, ainsi que la conteneurisation avec Docker.

L'objectif est d'automatiser la vérification de la qualité du code, de contrôler la couverture des tests et de faciliter la construction et la publication d'images Docker.

## Objectifs du TP

- Développer une application Python composée de plusieurs modules métier.
- Écrire et exécuter des tests unitaires avec **pytest**.
- Utiliser les fixtures, la paramétrisation et les mocks pour tester différents scénarios.
- Mesurer la couverture du code avec **pytest-cov**.
- Automatiser l'exécution des tests avec **GitHub Actions** et **Jenkins**.
- Définir un seuil minimal de couverture de 98 % dans le pipeline GitHub Actions.
- Conteneuriser l'environnement de test avec **Docker**.
- Automatiser la construction et la publication d'une image Docker sur Docker Hub.

## Fonctionnalités de l'application

L'application Python est organisée en plusieurs modules indépendants regroupant différentes fonctionnalités métier.

| Module             | Fonctionnalité                                                       |
| ------------------ | -------------------------------------------------------------------- |
| `livraison.py`     | Calcul des frais de livraison selon le montant de la commande.       |
| `texte.py`         | Nettoyage et normalisation de chaînes de caractères.                 |
| `reservation.py`   | Gestion du stock et traitement des réservations.                     |
| `moderation.py`    | Décision de modération de messages à partir d'un modèle simulé.      |
| `notifications.py` | Structure d'un service de notification, actuellement non implémenté. |
| `surveillance.py`  | Surveillance du taux d'erreur et déclenchement d'une alerte.         |
| `web.py`           | Exposition d'une API Flask pour la modération des messages.          |

### API Flask

Le module `web.py` expose un endpoint REST :

`POST /moderate`

Il reçoit un message au format JSON et renvoie une décision de modération.

Les entrées invalides sont également prises en compte, avec des réponses HTTP adaptées.

## Tests automatisés

Les tests sont développés avec **pytest** et regroupés dans le dossier `tp_tests/tests/`.

Ils couvrent les différents modules de l'application et vérifient notamment :

- Les cas nominaux et les valeurs limites.
- La gestion des entrées invalides et des exceptions.
- Le comportement des réservations selon le stock disponible.
- Les décisions de modération.
- Le déclenchement des alertes selon le taux d'erreur.
- Les réponses de l'API Flask et la validation des données reçues.

Les tests utilisent différentes fonctionnalités de pytest :

- **Fixtures :** préparation et réutilisation des données de test.
- **Paramétrisation :** exécution d'un même test avec plusieurs jeux de données.
- **Mocks :** simulation de dépendances externes et de services non disponibles.

La suite comporte **31 tests automatisés**.

### Couverture du code

La couverture est mesurée avec `pytest-cov`.

Le pipeline GitHub Actions impose un seuil minimal de **98 %** :

```bash
pytest -v --cov=app --cov-report=term-missing --cov-fail-under=98
```

Si la couverture est inférieure à ce seuil, l'étape de validation échoue et empêche la poursuite du pipeline.

Un rapport HTML peut également être généré pour visualiser les lignes exécutées et celles qui ne sont pas couvertes.

## Intégration continue avec GitHub Actions

Le dépôt utilise deux workflows définis dans `.github/workflows/`.

### 1. Workflow `hello.yml`

Workflow d'initiation permettant de découvrir le fonctionnement de GitHub Actions.

Il est déclenché lors :

- D'un `push`.
- D'un lancement manuel (`workflow_dispatch`).

Il exécute des commandes simples pour afficher un message, vérifier la version de Python et consulter des informations sur l'environnement d'exécution et le dépôt Git.

### 2. Workflow `ci.yml`

Workflow principal chargé de l'automatisation des tests et de la construction de l'image Docker.

Il est déclenché lors :

- D'un `push`.
- D'une `pull_request`.

Le pipeline est organisé en deux jobs :

**Job 1 — Tests Python (`ex3`)**

1. Récupération du code source avec `actions/checkout`.
2. Configuration de Python 3.12 avec `actions/setup-python`.
3. Installation des dépendances depuis `requirements-dev.txt`.
4. Exécution des tests automatisés avec pytest.
5. Vérification de la couverture du code avec un seuil minimal de 98 %.

**Job 2 — Construction Docker (`build`)**

Ce job dépend de la réussite du job de tests (`needs: ex3`).

Il utilise un workflow Docker réutilisable pour construire et publier l'image du projet sur Docker Hub.

La publication est conditionnée au type d'événement : elle est effectuée lors des `push`, et non lors des `pull_request`.

### Schéma simplifié du pipeline

```text
        Push / Pull Request
                 |
                 v
        GitHub Actions
                 |
                 v
       Configuration Python
                 |
                 v
       Installation des outils
                 |
                 v
        Exécution des tests
                 |
                 v
     Vérification couverture >= 98 %
                 |
                 v
          Tests réussis ?
                 |
            Oui  |
                 v
          Build Docker
                 |
                 v
      Publication sur Docker Hub
          (uniquement push)
```

### Configuration des secrets GitHub

Le workflow utilise les éléments suivants :

| Nom                  | Type            | Rôle                                 |
| -------------------- | --------------- | ------------------------------------ |
| `DOCKERHUB_USERNAME` | Variable GitHub | Identifiant Docker Hub.              |
| `DOCKERHUB_TOKEN`    | Secret GitHub   | Jeton d'authentification Docker Hub. |

Ces éléments doivent être configurés dans les paramètres du dépôt GitHub, dans la section dédiée aux variables et secrets des Actions.

## Intégration continue avec Jenkins

Le projet contient également un `Jenkinsfile` définissant un pipeline déclaratif.

Ce pipeline s'exécute sur un agent Jenkins disponible (`agent any`) et comporte les étapes suivantes :

| Étape                | Description                                                                               |
| -------------------- | ----------------------------------------------------------------------------------------- |
| Hello                | Affichage d'un message de bienvenue.                                                      |
| Infos environnement  | Affichage des informations de l'environnement Jenkins, notamment le nœud et le workspace. |
| Install requirements | Création d'un environnement virtuel Python et installation des dépendances.               |
| Run des tests        | Exécution des tests pytest et génération des informations de couverture.                  |

Une étape de nettoyage (`post / always`) supprime l'environnement virtuel après l'exécution du pipeline.

**Remarque :** le Jenkinsfile utilise des commandes Windows (`bat`). L'agent Jenkins doit donc disposer d'un environnement Windows compatible. Contrairement au pipeline GitHub Actions, le pipeline Jenkins ne définit pas de seuil minimal de couverture de 98 %.

## Conteneurisation avec Docker

Le projet contient un `Dockerfile` basé sur l'image officielle `python:3.12-slim`.

L'image permet de préparer un environnement isolé pour installer les dépendances et exécuter automatiquement les tests.

Les principales étapes sont :

1. Sélection de l'image Python 3.12 Slim.
2. Définition du répertoire de travail.
3. Installation des dépendances.
4. Copie du code source et des tests.
5. Configuration de pytest comme commande par défaut du conteneur.

### Construire l'image Docker

Depuis la racine du dépôt :

```bash
docker build -t tp3-tests .
```

### Exécuter les tests dans un conteneur

```bash
docker run --rm tp3-tests
```

### Exécuter les tests avec couverture

```bash
docker run --rm tp3-tests python -m pytest -v --cov=app --cov-report=term-missing
```

## Installation et exécution en local

### Prérequis

- Python 3.12
- Git
- Docker (pour l'exécution conteneurisée)
- Jenkins (pour reproduire le pipeline Jenkins)

### 1. Cloner le dépôt

```bash
git clone https://github.com/im-asmae/tp-3-github-actions.git
cd tp-3-github-actions
```

### 2. Créer un environnement virtuel

```bash
cd tp_tests
python -m venv venv
```

**Windows :**

```powershell
venv\Scripts\activate
```

**Linux / macOS :**

```bash
source venv/bin/activate
```

### 3. Installer les dépendances

```bash
pip install --upgrade pip
pip install -r ../requirements-dev.txt
```

### 4. Exécuter les tests

```bash
pytest -v
```

### 5. Mesurer la couverture

```bash
python -m pytest -v --cov=app --cov-report=term-missing --cov-fail-under=98
```

### 6. Générer le rapport HTML

```bash
python -m pytest --cov=app --cov-report=html
```

Le rapport est généré dans le dossier `htmlcov/`.

Pour le consulter, ouvrir le fichier `htmlcov/index.html` dans un navigateur.

## Technologies utilisées

| Catégorie            | Technologies            |
| -------------------- | ----------------------- |
| Langage              | Python 3.12             |
| Tests automatisés    | pytest                  |
| Couverture de code   | pytest-cov              |
| Application Web      | Flask                   |
| Intégration continue | GitHub Actions, Jenkins |
| Conteneurisation     | Docker                  |
| Publication d'images | Docker Hub              |
| Gestion de versions  | Git, GitHub             |

## Structure du projet

```text
tp-3-github-actions/
│
├── .github/
│   └── workflows/
│       ├── ci.yml                 # Pipeline CI principal
│       └── hello.yml              # Workflow de découverte
│
├── tp_tests/
│   ├── app/                       # Modules de l'application
│   │   ├── livraison.py
│   │   ├── texte.py
│   │   ├── reservation.py
│   │   ├── moderation.py
│   │   ├── notifications.py
│   │   ├── surveillance.py
│   │   └── web.py
│   │
│   ├── tests/                     # Tests unitaires
│   ├── conftest.py                # Configuration pytest
│   └── pytest.ini                 # Configuration des tests
│
├── Dockerfile                     # Image Docker de test
├── Jenkinsfile                    # Pipeline Jenkins
├── requirements-dev.txt           # Dépendances de développement
└── README.md
```

## Résultats et apprentissages

Ce TP a permis de mettre en pratique plusieurs concepts essentiels du DevOps :

- Organisation d'une application Python en modules indépendants.
- Écriture de tests unitaires avec pytest.
- Utilisation des fixtures, des mocks et de la paramétrisation.
- Mesure et contrôle de la couverture du code.
- Automatisation des tests à chaque modification du dépôt.
- Mise en place de pipelines CI avec GitHub Actions et Jenkins.
- Construction et publication d'images Docker.
- Utilisation de conteneurs pour isoler l'environnement d'exécution.

## Cadre académique

**Établissement :** ENIAD  
**Cours :** DevOps / MLOps
**Encadrant :** M. Ali El Habchi  
**Année universitaire :** 2026–2027
