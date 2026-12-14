# Spec 06 — Découverte automatique des cours (`AssetManifest`), Frontmatter YAML & Gestion enrichie des Labels

## 1. Objectif
Supprimer toute configuration manuelle en dur lors de l'ajout de nouveaux cours `.md` dans `assets/courses/` et fluidifier la gestion des labels :
1. **Découverte automatique des fichiers :** Scanner dynamiquement tous les fichiers `.md` présents dans `assets/courses/` via `AssetManifest` de Flutter.
2. **En-tête YAML Frontmatter :** Extraire automatiquement le `title` et les `labels` définis en tête de chaque fichier `.md` (entre `---` et `---`), tout en retirant ce bloc YAML avant l'affichage dans `CourseReaderScreen`.
3. **Mise à jour des cours existants :** Ajouter un en-tête YAML Frontmatter valide à tous les fichiers `.md` déjà présents dans `assets/courses/`.
4. **Gestion enrichie des labels dans l'UI :**
   - Pré-remplir automatiquement le titre et les labels extraits du frontmatter lors de l'ajout d'un cours à un projet.
   - Proposer un sélecteur visuel sous forme de chips cliquables (labels existants + champ d'ajout rapide de nouveau label) au lieu d'une simple chaîne séparée par des virgules.
   - Permettre de modifier le titre et les labels d'un cours déjà rattaché à un projet.

---

## 2. Format du Frontmatter YAML dans `assets/courses/*.md`

Chaque fichier `.md` dans `assets/courses/` peut débuter par un bloc délimité par `---` sur la première ligne :

```markdown
---
title: Programmation Asynchrone en Dart
labels: [Dart, Async, Flutter]
---

# Programmation Asynchrone en Dart

Contenu du cours...
```

### Règles de rétrocompatibilité (si un fichier `.md` n'a pas de frontmatter)
- **Titre de secours :** Utiliser le premier titre `# Titre` trouvé dans le document, ou à défaut le nom du fichier formaté sans extension (ex: `dart_async.md` $\rightarrow$ `Dart Async`).
- **Labels de secours :** Liste vide `[]`.

---

## 3. Mise à jour des fichiers de cours existants (`assets/courses/`)

Mettre à jour **tous** les fichiers `.md` déjà présents dans `assets/courses/` (notamment `sample_dart.md`, `dart_async.md`, `spring_boot_rest.md`, `sql_joins.md`) en ajoutant en tête de fichier un bloc Frontmatter YAML cohérent avec leur contenu :
- Exemple pour `assets/courses/dart_async.md` :
  ```yaml
  ---
  title: Programmation Asynchrone en Dart
  labels: [Dart, Async, Flutter]
  ---
  ```
- Exemple pour `assets/courses/spring_boot_rest.md` :
  ```yaml
  ---
  title: API REST avec Spring Boot
  labels: [Java, Spring Boot, Backend]
  ---
  ```
- Exemple pour `assets/courses/sql_joins.md` :
  ```yaml
  ---
  title: Les Jointures en SQL
  labels: [SQL, Base de données]
  ---
  ```

---

## 4. Utilitaire de parsing : `lib/utils/markdown_frontmatter_parser.dart`

Créer une classe `ParsedMarkdownAsset` et un parser léger (sans dépendance externe inutile) :

```dart
class ParsedMarkdownAsset {
  final String assetPath;
  final String? title;
  final List<String> labels;
  final String body; // Contenu Markdown débarrassé du bloc frontmatter

  const ParsedMarkdownAsset({
    required this.assetPath,
    this.title,
    required this.labels,
    required this.body,
  });
}
```

### Logique de `MarkdownFrontmatterParser.parse(String assetPath, String rawContent)`
1. Normaliser les retours à la ligne (`\r\n` $\rightarrow$ `\n`).
2. Vérifier si le fichier commence par `---\n`.
3. Chercher la ligne de fermeture `\n---\n` (ou `\n---` en fin de fichier).
4. Si un bloc frontmatter est trouvé :
   - Extraire la valeur de `title:` (en retirant d'éventuels guillemets `"` ou `'`).
   - Extraire les éléments de `labels:` (supporter à la fois le format liste en ligne `labels: [Java, Spring]` et le format liste à puces YAML `- Java`). Nettoyer chaque label avec `.trim()` et ignorer les chaînes vides.
   - `body` = tout le texte situé **après** la ligne de fermeture `---` (avec `.trimLeft()`).
5. Si aucun frontmatter n'est présent :
   - Chercher la première ligne commençant par `# ` pour déduire un `title` par défaut.
   - `labels` = `const []`.
   - `body` = `rawContent`.

---

## 5. Mise à jour de `lib/data/courses_repository.dart`

1. **Suppression de la liste codée en dur :** Remplacer l'ancienne liste statique de cours dans `getAvailableAssetCourses()` par une découverte dynamique via `AssetManifest` :
   ```dart
   Future<List<ParsedMarkdownAsset>> discoverAssetCourses() async {
     final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
     final List<String> mdPaths = manifest
         .listAssets()
         .where((String path) =>
             path.startsWith('assets/courses/') && path.toLowerCase().endsWith('.md'))
         .toList()
       ..sort();

     final List<ParsedMarkdownAsset> results = [];
     for (final String path in mdPaths) {
       final String raw = await rootBundle.loadString(path);
       results.add(MarkdownFrontmatterParser.parse(path, raw));
     }
     return results;
   }
   ```
2. **Nettoyage automatique à la lecture (`loadCourseMarkdown`) :**
   - Modifier `loadCourseMarkdown(String assetPath)` pour qu'il parse le fichier via `MarkdownFrontmatterParser.parse(assetPath, raw)` et retourne **uniquement `parsed.body`** (afin que le bloc `--- title / labels ---` n'apparaisse jamais dans `CourseReaderScreen`).
3. **Édition d'un cours existant dans un projet :**
   - Ajouter `Future<Project> updateCourseInProject(String projectId, Course updatedCourse)` et `Future<Project> removeCourseFromProject(String projectId, String courseId)` pour permettre de modifier les labels/titre ou retirer un cours d'un projet.

---

## 6. Mise à jour de l'interface (`lib/l10n/` & `lib/screens/project_detail_screen.dart`)

### A. Nouvelles clés de traduction (`app_fr.arb` & `app_en.arb` + `flutter gen-l10n`)
- **FR :**
  ```json
  "editCourseDialogTitle": "Modifier le cours",
  "newLabelHint": "Nouveau label...",
  "addLabelTooltip": "Ajouter ce label",
  "save": "Enregistrer"
  ```
- **EN :**
  ```json
  "editCourseDialogTitle": "Edit course",
  "newLabelHint": "New label...",
  "addLabelTooltip": "Add this label",
  "save": "Save"
  ```

### B. Composant de sélection/édition de labels (`lib/widgets/label_selector.dart`)
Créer un widget réutilisable `LabelSelector` permettant de gérer les labels d'un cours sans erreur de saisie :
1. Affiche sous forme de `FilterChip` tous les labels connus (union des labels déjà utilisés dans le projet, des labels extraits du frontmatter des assets et des labels actuellement sélectionnés pour ce cours).
2. Un tap sur un chip coche ou décoche le label immédiatement.
3. Un petit champ texte inline (`newLabelHint`) accompagné d'un bouton `+` (`addLabelTooltip`) permet de créer et sélectionner instantanément un nouveau label personnalisé.

### C. Intégration dans `ProjectDetailScreen`
1. **Dialogue d'ajout d'un cours (`+`) :**
   - Charge automatiquement la liste via `repository.discoverAssetCourses()`.
   - Dès qu'un fichier `.md` est sélectionné dans le menu déroulant, pré-remplit automatiquement le champ titre avec `parsed.title` et active dans `LabelSelector` tous les `parsed.labels` issus du fichier.
2. **Édition des labels d'un cours déjà ajouté :**
   - Ajouter une action discrète (ex: `Icons.edit_outlined` ou appui long sur une ligne de cours) ouvrant le dialogue `editCourseDialogTitle` avec le titre modifiable et le `LabelSelector` pré-coché avec `course.labels`, sauvegardant via `repository.updateCourseInProject(...)`.

---

## 7. Critères d'acceptation (Checklist de validation)

Avant de clôturer la **Spec 06**, l'agent doit valider :
- [ ] Tous les fichiers `.md` existants dans `assets/courses/` contiennent désormais un bloc Frontmatter YAML (`title` et `labels`).
- [ ] Déposer un nouveau fichier `.md` dans `assets/courses/` (déclaré via le dossier `assets/courses/` dans `pubspec.yaml`) le fait apparaître automatiquement dans le sélecteur d'ajout de cours sans modifier une seule ligne de code Dart.
- [ ] Lors de la sélection d'un fichier `.md` à ajouter, son titre et ses labels YAML sont automatiquement pré-remplis et modifiables via des chips interactifs.
- [ ] Les labels d'un cours déjà rattaché à un projet peuvent être modifiés à tout moment.
- [ ] Lors de l'ouverture d'un cours dans `CourseReaderScreen`, le bloc `--- ... ---` du frontmatter est masqué et seul le contenu Markdown propre est rendu.
- [ ] Un test unitaire dans `test/frontmatter_parser_test.dart` vérifie le parsing du titre, des labels (format `[A, B]` et liste `- A`), l'extraction propre du `body` et le comportement sans frontmatter.
- [ ] `flutter gen-l10n`, `flutter test` et `flutter analyze` passent avec **0 erreur** et **0 warning**.