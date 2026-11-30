# SportTrack

SportTrack est une application Flutter de suivi sportif permettant
d’enregistrer, consulter, modifier et supprimer des séances d’activité
physique. Elle centralise la durée, les calories, l’intensité et le lieu des
séances, puis présente un tableau de bord synthétique.

## Présentation du projet

L’application vise à offrir un espace simple pour suivre une pratique sportive
locale. Chaque séance peut être créée avec son activité, sa date, sa durée,
ses calories, son intensité, son lieu et ses notes personnelles.

SportTrack est conçu comme une application mobile hors ligne : les données
sont conservées sur l’appareil et ne nécessitent aucun compte utilisateur ni
serveur.

## Contexte académique

Ce projet est réalisé dans un contexte pédagogique autour du développement
d’applications mobiles avec Flutter. Il reprend une architecture progressive
démontrée par Piste afin de mettre en pratique :

- la séparation des responsabilités ;
- la gestion d’état avec `ChangeNotifier` ;
- le Repository Pattern ;
- le stockage local avec SQLite ;
- les tests unitaires et widgets ;
- les états de chargement, de succès, vide et d’erreur.

## Fonctionnalités

- Créer une séance sportive.
- Consulter le détail d’une séance.
- Modifier une séance existante.
- Supprimer une séance avec confirmation.
- Rechercher une séance par activité ou lieu.
- Filtrer les séances par activité.
- Consulter les informations suivantes :
  - nombre total de séances ;
  - durée totale ;
  - calories totales ;
  - activité la plus pratiquée.
- Conserver les données localement avec SQLite.
- Utiliser un repository mémoire pour les tests ou les modes pédagogiques.
- Afficher les états `loading`, `success`, `empty` et `error`.

Les activités disponibles sont : Course, Marche, Cyclisme, Natation,
Musculation, Yoga, Football, Basketball, Boxe et Autre.

Les niveaux d’intensité disponibles sont : Faible, Modérée et Élevée.

## Architecture

SportTrack utilise une architecture en couches :

- **Modèle** : représente une séance sportive et assure la conversion SQLite.
- **Repository** : expose les opérations CRUD et abstrait le stockage.
- **Controller** : gère l’état applicatif, la recherche, les filtres et les
  statistiques.
- **UI** : présente la liste, le formulaire, le détail et le tableau de bord.

Le lancement peut utiliser un repository mémoire ou SQLite. Les écrans
dépendent du controller et non directement de l’implémentation du stockage.

## Technologies utilisées

- Flutter
- Dart
- Material 3
- ChangeNotifier
- Repository Pattern
- SQLite avec `sqflite`
- `sqflite_common_ffi` pour les tests
- `flutter_test`

## Installation

### Prérequis

- Flutter installé et disponible dans le `PATH`
- Dart compatible avec le SDK déclaré dans `pubspec.yaml`
- Android Studio ou les outils de la plateforme cible

Depuis le dossier contenant `pubspec.yaml` :

```shell
flutter pub get
```

Pour générer une plateforme native si nécessaire :

```shell
flutter create --platforms=android --project-name sport_track .
```

## Lancement

### Mode SQLite par défaut

```shell
flutter run
```

Les données sont enregistrées dans `sport_track.db`, dans la base locale de
l’application.

### Mode mémoire

```shell
flutter run --dart-define=USE_MEMORY_REPOSITORY=true
```

Les données restent disponibles uniquement pendant l’exécution de
l’application.

### Mode démonstration

```shell
flutter run --dart-define=DEMO_TP1=true
```

Ce mode charge deux séances d’exemple.

## Tests

Analyser le code :

```shell
flutter analyze
```

Exécuter tous les tests :

```shell
flutter test
```

Exécuter les tests de la couche controller :

```shell
flutter test test/seance_controller_test.dart
```

Exécuter les tests repository :

```shell
flutter test test/seance_repository_test.dart
```

Les tests couvrent notamment le chargement, les états, les opérations CRUD,
la recherche, les filtres, les statistiques, les dépôts mémoire et SQLite.

## Structure du projet

```text
lib/
  main.dart
  models/
    seance_sportive.dart
  data/
    seance_repository.dart
  state/
    seance_controller.dart
  ui/
    accueil_page.dart
    seance_detail_page.dart
    seance_form_page.dart
test/
  accueil_page_test.dart
  seance_controller_test.dart
  seance_repository_test.dart
  fake_repository.dart
```

Les anciens fichiers Piste peuvent rester présents temporairement pour
conserver la compatibilité avec les tests ou les étapes précédentes.

## Captures d'écran

> Section réservée aux captures d’écran finales de l’application.

- Écran principal avec la liste des séances
- Formulaire de création
- Formulaire de modification
- Détail d’une séance
- Tableau de bord statistique
- États vide et d’erreur

## Perspectives d'évolution

Les évolutions futures possibles, hors périmètre de la version actuelle,
pourraient inclure :

- objectifs sportifs ;
- calendrier des séances ;
- graphiques ;
- notifications ;
- thèmes clair et sombre ;
- export de données ;
- import de données ;
- synchronisation cloud ;
- suivi GPS ;
- badges et gamification.
=======
# Final_flutter_project
