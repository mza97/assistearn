# Spec 04 — Écran Détail d'un Projet (`ProjectDetailScreen`), Recherche & Multi-Select de Labels

## 1. Objectif
Implémenter l'écran de gestion et de consultation des cours d'un projet dans **Assistearn**, conformément aux maquettes (`ui-wireframes.md`), aux règles de filtrage (`data-and-search.md`) et à l'internationalisation (`localization.md`) :
1. Afficher le nom du projet tout en haut de l'écran (ex: `Air France`).
2. Implémenter la barre de filtrage combiné sur une seule ligne :
   - **À gauche :** Champ de recherche texte filtrant les cours par titre en temps réel.
   - **À droite :** Sélecteur multiple (*Multi-select*) permettant de filtrer les cours par labels.
3. Afficher la liste des cours filtrés avec **le titre du fichier à gauche** et **ses labels associés à droite** (via un widget réutilisable `LabelChip`).
4. Permettre d'associer un nouveau cours `.md` (issu de `assets/courses/`) au projet courant via un dialogue d'ajout (avec titre personnalisé et labels).
5. Naviguer vers `CourseReaderScreen` au clic sur un cours (avec un écran placeholder temporaire si `CourseReaderScreen` n'est pas encore implémenté dans la **Spec 05**).

---

## 2. Mise à jour des traductions (`lib/l10n/`)

Ajouter les nouvelles clés nécessaires pour l'ajout et la gestion des cours dans les deux fichiers `.arb`, puis exécuter `flutter gen-l10n` :

### A. Ajouts dans `lib/l10n/app_fr.arb`
```json
  "addCourseDialogTitle": "Ajouter un cours au projet",
  "selectMarkdownFile": "Fichier Markdown (.md)",
  "courseTitleHint": "Titre du cours (ex: Architecture Spring)",
  "courseTitleRequired": "Veuillez saisir un titre",
  "courseLabelsHint": "Labels séparés par des virgules (ex: Java, Spring)",
  "add": "Ajouter",
  "allLabelsSelected": "Tous les labels",
  "selectedLabelsCount": "{count} label(s)",
  "@selectedLabelsCount": {
    "placeholders": {
      "count": {
        "type": "int"
      }
    }
  }
```

### B. Ajouts dans `lib/l10n/app_en.arb`
```json
  "addCourseDialogTitle": "Add a course to project",
  "selectMarkdownFile": "Markdown file (.md)",
  "courseTitleHint": "Course title (e.g. Spring Architecture)",
  "courseTitleRequired": "Please enter a title",
  "courseLabelsHint": "Comma-separated labels (e.g. Java, Spring)",
  "add": "Add",
  "allLabelsSelected": "All labels",
  "selectedLabelsCount": "{count} label(s)",
  "@selectedLabelsCount": {
    "placeholders": {
      "count": {
        "type": "int"
      }
    }
  }
```

---

## 3. Widget réutilisable : `lib/widgets/label_chip.dart`

Créer un widget `LabelChip` compact et esthétique pour afficher un label sur chaque ligne de cours sans provoquer de débordement (`RenderFlex overflow`) :
- **Propriétés :** `final String label;`, `final bool selected;` (défaut `false`), `final VoidCallback? onTap;`.
- **Style :** Pill arrondie (`BorderRadius.circular(12)`), padding compact (`horizontal: 8, vertical: 2`), couleur douce dérivée de `Theme.of(context).colorScheme.secondaryContainer`, texte `labelSmall` avec `maxLines: 1` et `overflow: TextOverflow.ellipsis`.

---

## 4. Architecture de `lib/screens/project_detail_screen.dart`

Créer `ProjectDetailScreen` (`StatefulWidget`) recevant `Project initialProject` et `CoursesRepository repository` :

### A. État local du composant
- `late Project _project;` (mis à jour après chaque ajout ou suppression de cours).
- `String _searchQuery = '';`
- `Set<String> _selectedLabels = {};`
- `final TextEditingController _searchController = TextEditingController();`

### B. En-tête (`AppBar`)
- Bouton retour natif vers `HomeScreen`.
- Titre : `_project.name` affiché clairement en haut (ex: `Air France`), avec `overflow: TextOverflow.ellipsis`.

### C. Barre de filtrage sur une ligne (`Padding` + `Row`)
Juste en dessous de l'en-tête, placer une `Row` horizontale (`padding: EdgeInsets.fromLTRB(16, 12, 16, 8)`) :
1. **À gauche (`Expanded`) — Input de recherche par titre :**
   - `TextField` connecté à `_searchController`.
   - `hintText: AppLocalizations.of(context)!.searchHint` (`"Rechercher..."` / `"Search..."`).
   - Icône de préfixe `Icons.search`, et bouton suffixe `Icons.clear` visible uniquement lorsque `_searchQuery.isNotEmpty` pour effacer la recherche en un clic.
   - Met à jour `_searchQuery` via `setState` à chaque saisie (`onChanged`).
2. **Espacement :** `SizedBox(width: 10)`.
3. **À droite — Bouton Multi-Select de labels :**
   - Bouton compact (`OutlinedButton.icon` ou `FilterChip` interactif) avec icône `Icons.label_outline` (ou `Icons.filter_list`).
   - Libellé dynamique :
     - Si `_selectedLabels.isEmpty` : `AppLocalizations.of(context)!.labelsFilter` (`"Labels"`).
     - Sinon : `AppLocalizations.of(context)!.selectedLabelsCount(_selectedLabels.length)`.
   - Désactivé (`onPressed: null`) si `_project.availableLabels.isEmpty`.
   - **Ouverture du Multi-Select :** Au tap, ouvrir un menu contextuel, un `AlertDialog` ou un `showModalBottomSheet` listant tous les labels uniques du projet (`_project.availableLabels`) avec une `CheckboxListTile` par label permettant de cocher/décocher plusieurs labels simultanément, ainsi qu'un bouton `clearFilters` (`"Réinitialiser"` / `"Reset"`) pour tout décocher.

### D. Logique de filtrage combiné (`_filteredCourses`)
Calculer la liste filtrée à partir de `_project.courses` :
1. **Filtre par titre :** Si `_searchQuery.trim().isNotEmpty`, conserver les cours dont `course.title.toLowerCase()` contient `_searchQuery.trim().toLowerCase()`.
2. **Filtre par labels :** Si `_selectedLabels.isNotEmpty`, conserver les cours dont `course.labels` contient **au moins un** des labels présents dans `_selectedLabels` (`course.labels.any((l) => _selectedLabels.contains(l))`).
3. Les deux conditions s'appliquent **conjointement** (`ET`).

### E. Liste des cours (`Expanded`)
- **Si `_filteredCourses.isEmpty` :** Afficher au centre un message localisé `AppLocalizations.of(context)!.noCoursesFound` (`"Aucun cours trouvé"` / `"No courses found"`).
- **Si `_filteredCourses.isNotEmpty` :** Afficher un `ListView.separated` où chaque ligne (`InkWell` / `ListTile`) respecte strictement le croquis :
  - **À gauche (`Expanded`) :** Le titre du cours (`course.title`) en gras léger (`titleMedium`), limité à 1 ou 2 lignes avec `TextOverflow.ellipsis`.
  - **Espacement :** `SizedBox(width: 8)`.
  - **À droite (`Flexible` ou `ConstrainedBox`) :** Les badges `LabelChip` des labels du cours alignés à droite (`Wrap(alignment: WrapAlignment.end, spacing: 4, runSpacing: 4)`).
  - **Action au tap :** Ouvrir `CourseReaderScreen(course: course, repository: widget.repository)`.

### F. Bouton d'ajout de cours (`FloatingActionButton`)
- Placer un `FloatingActionButton` circulaire (`+`) en bas à droite permettant d'ajouter un cours `.md` au projet courant :
  1. Ouvrir un dialogue (`AlertDialog`) localisé (`addCourseDialogTitle`) contenant :
     - Un `DropdownButtonFormField<String>` listant les fichiers disponibles depuis `repository.getAvailableAssetCourses()` (affichant le nom du fichier `.md` / titre suggéré).
     - Un `TextFormField` pour le **titre du cours** (pré-rempli avec le titre suggéré lors de la sélection du fichier, modifiable par l'utilisateur).
     - Un `TextFormField` pour les **labels** séparés par des virgules (pré-rempli avec les labels suggérés, ex: `"Dart, Async"`, parsé en `List<String>` nettoyée avec `.trim()`).
  2. À la validation :
     - Créer l'objet `Course` avec un `id` unique.
     - Appeler `final updatedProject = await widget.repository.addCourseToProject(_project.id, newCourse);`.
     - Mettre à jour `_project = updatedProject` via `setState`.

---

## 5. Critères d'acceptation (Checklist de validation)

Avant de passer à la **Spec 05** (Lecteur Markdown avec coloration syntaxique), l'agent doit valider :
- [ ] `flutter gen-l10n` s'exécute sans erreur après l'ajout des clés dans `app_fr.arb` et `app_en.arb`.
- [ ] L'écran affiche le titre du projet en haut, la ligne `Search` (gauche) + `Multi-select Labels` (droite), puis la liste des fichiers avec titre à gauche et labels à droite.
- [ ] La recherche par titre filtre instantanément la liste sans tenir compte de la casse.
- [ ] Le multi-select permet de cocher plusieurs labels et se combine avec la recherche par titre (sans aucun `RenderFlex overflow` sur petit écran).
- [ ] L'ajout d'un cours `.md` au projet le persiste localement et met immédiatement à jour la liste et les labels disponibles dans le filtre.
- [ ] Un test widget dans `test/project_detail_screen_test.dart` vérifie le filtrage par titre, le filtrage multi-select par labels et l'affichage de chaque ligne (titre + labels).
- [ ] `flutter test` et `flutter analyze` passent avec **0 erreur** et **0 warning**.