---
trigger: glob
globs: "**/lib/data/**/*.dart, **/lib/models/**/*.dart, **/lib/screens/project_detail_screen.dart"
description: "Persistance locale des projets et logique de filtrage combiné."
---

# Gestion des données, projets et filtrage

- **Persistance locale des projets :**
  - Les fichiers `.md` sont lus depuis `rootBundle` (`assets/courses/`).
  - Les projets créés par l'utilisateur et l'association `Projet <-> Cours` doivent être persistés localement sur Android (via `shared_preferences` ou une base locale légère comme `hive` / `sqflite`) afin d'être conservés au redémarrage de l'application.
- **Logique de filtrage dans `project_detail_screen.dart` :**
  - Le filtre par titre (`searchQuery`) et le filtre par labels (`selectedLabels`) doivent fonctionner **conjointement** (opérateur logique `ET`).
  - Si `selectedLabels` est vide, afficher tous les fichiers correspondant à `searchQuery`.
  - Si `selectedLabels` contient un ou plusieurs labels, n'afficher que les fichiers possédant au moins un (ou tous, selon configuration) des labels sélectionnés.
  - Les options disponibles dans le multi-select de labels doivent être extraites dynamiquement des labels présents dans les fichiers du projet courant.