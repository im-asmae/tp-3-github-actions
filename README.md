# TP 3 — Tests automatisés et CI/CD avec GitHub Actions, Jenkins et Docker

## Présentation

Ce TP met en pratique les principes de l'intégration continue et de l'automatisation DevOps à travers une application Python, une suite de tests automatisés et des pipelines GitHub Actions et Jenkins.

L'objectif est d'automatiser la validation du code, de contrôler sa couverture par les tests et de faciliter la construction et la publication d'images Docker.

## Fonctionnalités principales

- Développement d'une application Python organisée en plusieurs modules métier.
- Création de tests unitaires avec **pytest**.
- Utilisation des fixtures, de la paramétrisation et des mocks.
- Mesure de la couverture du code avec **pytest-cov**.
- Automatisation des tests avec **GitHub Actions** et **Jenkins**.
- Configuration d'un seuil minimal de couverture de 98 % dans le pipeline GitHub Actions.
- Conteneurisation de l'environnement de test avec **Docker**.
- Construction et publication d'images Docker sur **Docker Hub** après validation des tests.

## Application développée

L'application regroupe plusieurs modules indépendants couvrant différentes fonctionnalités :

| Module | Fonctionnalité |
|---|---|
| `livraison.py` | Calcul des frais de livraison. |
| `texte.py` | Nettoyage et normalisation de texte. |
| `reservation.py` | Gestion des stocks et réservations. |
| `moderation.py` | Modération de messages à l'aide d'un modèle simulé. |
| `notifications.py` | Structure d'un service de notification. |
| `surveillance.py` | Surveillance du taux d'erreur et déclenchement d'alertes. |
| `web.py` | API Flask pour la modération des messages. |

La suite de tests comprend **31 tests automatisés**, couvrant les fonctionnalités métier, les cas limites, les exceptions et l'API Flask.

## Pipelines CI/CD

**GitHub Actions**

Le workflow principal automatise :
- L'installation des dépendances Python.
- L'exécution des tests avec pytest.
- La vérification d'un seuil minimal de couverture de 98 %.
- La construction et la publication de l'image Docker sur Docker Hub après réussite des tests, uniquement lors d'un `push`.

Un workflow supplémentaire permet de découvrir les fonctionnalités de base de GitHub Actions.

**Jenkins**

Un pipeline déclaratif défini dans un `Jenkinsfile` automatise :
- La préparation de l'environnement Python.
- L'installation des dépendances.
- L'exécution des tests automatisés.
- Le nettoyage de l'environnement après exécution.

## Conteneurisation

L'environnement de test est conteneurisé avec Docker à partir d'une image Python 3.12 Slim. Le conteneur permet d'exécuter les tests dans un environnement isolé et reproductible.

## Technologies utilisées

- **Langage :** Python 3.12
- **Tests :** pytest, pytest-cov
- **Application Web :** Flask
- **CI/CD :** GitHub Actions, Jenkins
- **Conteneurisation :** Docker
- **Publication d'images :** Docker Hub
- **Gestion de versions :** Git, GitHub

## Cadre académique

**Établissement :** ENIAD  
**Cours :** DevOps / MLOps  
**Encadrant :** M. Ali El Habchi  
**Année universitaire :** 2026–2027
