# CampusTask

Application mobile Flutter de gestion de tâches académiques construite selon l'architecture **MVVM** couplée au pattern **Repository**, avec persistance locale **SQLite** (`sqflite`), synchronisation distante **HTTP** (`jsonplaceholder`) et suite de tests automatisés (`flutter_test`).

## Fonctionnalités

- **CRUD complet sur les tâches :** ajout d'une tâche via un formulaire dédié, marquage *terminée / à faire* au clic, et suppression par glissement (`Dismissible`).
- **Double source de données :** stockage local persistant dans `campus.db` et synchronisation avec l'API REST distante (`GET`, `POST`, `PUT`, `DELETE`).
- **Améliorations UX :**
  - Compteur de progression en direct (`X / Y terminées`).
  - Filtrage rapide par statut (*Toutes*, *À faire*, *Terminées*) via `SegmentedButton`.
  - Annulation de suppression via `SnackBar` (**Annuler**) avec restauration en mémoire et dans SQLite.
- **Tests automatisés :** tests unitaires et de widgets avec dépôt simulé en mémoire sans dépendance réseau ou SQLite.

## Architecture (MVVM + Repository)

- `lib/models/` : modèle immuable `Task` (`toggle`, `copyWith`, `fromJson`, `toJson`).
- `lib/services/` : `LocalTaskDatabase` (`sqflite`) et `RemoteTaskService` (`http` avec gestion d'erreurs et `timeout`).
- `lib/repositories/` : `TaskRepository` (orchestration local/distant, `seedIfEmpty`, `syncFromRemote`).
- `lib/viewmodels/` : `TaskViewModel` (`ChangeNotifier`, état UI, filtres, gestion d'erreurs, annulation de suppression).
- `lib/views/` : `TaskListScreen` (`Scaffold`, `SafeArea`, `ListenableBuilder`) et `AddTaskPage`.
- `test/` : tests du modèle, du `ViewModel` et des widgets.

## Installation et exécution

flutter pub get
flutter test
flutter run
