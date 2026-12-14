# Spec 02 — Modèles de données (`Project`, `Course`) et Persistance locale (`CoursesRepository`)

## 1. Objectif
Construire la couche métier et données d'**Assistearn** :
1. Finaliser la déclaration de `assets/images/` dans `pubspec.yaml` (pour le logo PNG).
2. Créer les modèles immuables `Course` et `Project` avec sérialisation JSON (`toJson` / `fromJson`).
3. Créer `CoursesRepository` pour gérer :
   - La persistance locale des projets créés par l'utilisateur via `shared_preferences`.
   - L'association entre un projet et ses cours Markdown embarqués dans `assets/courses/`.
   - La lecture du contenu brut `.md` depuis `rootBundle`.
   - L'extraction dynamique des labels disponibles dans un projet.
4. Prévoir un jeu de cours d'exemple dans `assets/courses/` afin de pouvoir tester l'application dès les prochains écrans.

---

## 2. Préparation des Assets (`pubspec.yaml` & `assets/courses/`)

1. Vérifier dans `pubspec.yaml` que les deux dossiers d'assets sont déclarés :
   ```yaml
   flutter:
     uses-material-design: true
     generate: true
     assets:
       - assets/courses/
       - assets/images/
   ```
2. S'assurer qu'au moins 3 fichiers `.md` de cours de programmation existent dans `assets/courses/` (en plus de `sample_dart.md`) pour tester la recherche et les labels :
   - `assets/courses/dart_async.md` (ex: programmation asynchrone `Future` / `async-await`)
   - `assets/courses/spring_boot_rest.md` (ex: création d'un contrôleur REST en Java/Spring Boot)
   - `assets/courses/sql_joins.md` (ex: jointures `INNER JOIN` et `LEFT JOIN` en SQL)
   - Chaque fichier doit contenir un titre `#` et au moins un bloc de code typé (` ```dart `, ` ```java `, ` ```sql `).

---

## 3. Modèles de données (`lib/models/`)

### A. `lib/models/course.dart`
Créer la classe `Course` représentant un fichier de cours Markdown rattaché à un projet :
- **Champs :**
  - `final String id;`
  - `final String title;` (ex: `"Programmation Asynchrone"`)
  - `final List<String> labels;` (ex: `["Dart", "Async", "Flutter"]`)
  - `final String assetPath;` (ex: `"assets/courses/dart_async.md"`)
- **Méthodes :**
  - Constructeur `const Course(...)`
  - `Map<String, dynamic> toJson()`
  - `factory Course.fromJson(Map<String, dynamic> json)`
  - `Course copyWith({...})`

### B. `lib/models/project.dart`
Créer la classe `Project` représentant un dossier/projet regroupant plusieurs cours :
- **Champs :**
  - `final String id;`
  - `final String name;` (ex: `"Air France"`, `"Mobile Flutter"`)
  - `final List<Course> courses;`
- **Méthodes :**
  - Constructeur `const Project(...)`
  - `Map<String, dynamic> toJson()`
  - `factory Project.fromJson(Map<String, dynamic> json)`
  - `Project copyWith({...})`
  - Getter utilitaire `Set<String> get availableLabels` qui retourne l'ensemble trié et sans doublons de tous les labels présents dans `courses`.

---

## 4. Couche Données & Persistance (`lib/data/courses_repository.dart`)

Créer la classe `CoursesRepository` (utilisant `SharedPreferences`) avec les responsabilités suivantes :

1. **Catalogue des cours embarqués (`getAvailableAssetCourses()`) :**
   - Retourne la liste des cours `.md` disponibles dans `assets/courses/` avec leurs métadonnées par défaut (titre et labels suggérés) afin que l'utilisateur puisse rattacher des cours existants lors de la création ou de l'édition d'un projet.
   - Doit aussi permettre de rattacher un cours avec un titre personnalisé et des labels personnalisés pointant vers un fichier `assets/courses/*.md`.

2. **Gestion des projets (`shared_preferences`, clé `'assistearn_projects_v1'`) :**
   - `Future<List<Project>> loadProjects()` : Charge et désérialise la liste des projets sauvegardés. Retourne une liste vide `[]` au premier lancement (pour permettre de tester l'état vide de l'écran d'accueil).
   - `Future<void> saveProjects(List<Project> projects)` : Sérialise en JSON et sauvegarde la liste complète.
   - `Future<Project> createProject(String name, {List<Course> initialCourses = const []})` : Génère un `id` unique (ex: timestamp ou `DateTime.now().microsecondsSinceEpoch.toString()`), crée le projet, le persiste et le retourne.
   - `Future<void> deleteProject(String projectId)` : Supprime le projet correspondant et met à jour le stockage local.
   - `Future<Project> addCourseToProject(String projectId, Course course)` : Ajoute un cours (avec son titre, ses labels et son `assetPath`) à un projet existant et sauvegarde.

3. **Lecture du contenu Markdown :**
   - `Future<String> loadCourseMarkdown(String assetPath)` : Charge le texte brut du fichier `.md` via `rootBundle.loadString(assetPath)` avec gestion d'erreur propre si le fichier est introuvable.

4. **Préférence de langue (`Locale`) :**
   - `Future<String?> loadSavedLocaleCode()` : Lit la clé `'assistearn_locale'` (`'fr'` ou `'en'`).
   - `Future<void> saveLocaleCode(String languageCode)` : Sauvegarde `'fr'` ou `'en'`.

---

## 5. Critères d'acceptation (Checklist de validation)

Avant de passer à la **Spec 03** (Écran d'accueil & Switch FR/EN), l'agent doit valider :
- [ ] `pubspec.yaml` déclare bien `assets/courses/` et `assets/images/`.
- [ ] Les fichiers `lib/models/course.dart`, `lib/models/project.dart` et `lib/data/courses_repository.dart` existent et sont typés strictement (aucun `dynamic` non maîtrisé).
- [ ] Au moins 3 fichiers `.md` de cours avec blocs de code sont présents dans `assets/courses/`.
- [ ] Un test unitaire simple dans `test/repository_test.dart` vérifie la sérialisation `Project.toJson()` / `Project.fromJson()` et l'extraction de `availableLabels`.
- [ ] `flutter test` et `flutter analyze` passent avec **0 erreur** et **0 warning**.