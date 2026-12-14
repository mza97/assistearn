# Spec 01 — Configuration des dépendances, des assets et de l'internationalisation (FR / EN)

## 1. Objectif
Mettre en place les fondations techniques d'**Assistearn** avant l'écriture de la logique métier et des écrans :
1. Installer les packages Flutter requis pour le rendu Markdown, la coloration syntaxique, la persistance locale et l'internationalisation.
2. Configurer `pubspec.yaml` pour activer la génération de code `l10n` et déclarer le dossier `assets/courses/`.
3. Créer la configuration `l10n.yaml` et les dictionnaires de traduction Français (`fr`) et Anglais (`en`).
4. Générer les classes `AppLocalizations` et valider la compilation avec `flutter analyze`.

---

## 2. Dépendances et Configuration (`pubspec.yaml`)

### Packages à installer via CLI
Exécuter les commandes suivantes à la racine du projet :
```bash
flutter pub add flutter_markdown flutter_highlight shared_preferences intl
flutter pub add --dev flutter_lints
```

### Ajustements manuels requis dans `pubspec.yaml`
1. **SDK Flutter Localizations :** Ajouter `flutter_localizations` sous `dependencies:` :
   ```yaml
   dependencies:
     flutter:
       sdk: flutter
     flutter_localizations:
       sdk: flutter
   ```
2. **Génération automatique des traductions :** Activer `generate: true` sous la section `flutter:` :
   ```yaml
   flutter:
     uses-material-design: true
     generate: true
     assets:
       - assets/courses/
   ```
3. **Dossier des cours :** Créer le dossier physique `assets/courses/` à la racine et y placer un fichier de test `assets/courses/sample_dart.md` contenant un titre `#` et un bloc de code ` ```dart ` afin d'éviter toute erreur de build liée à un dossier d'assets vide.

---

## 3. Configuration de l'internationalisation (`l10n.yaml`)

Créer le fichier `l10n.yaml` à la racine du projet avec le contenu exact suivant :
```yaml
arb-dir: lib/l10n
template-arb-file: app_fr.arb
output-localization-file: app_localizations.dart
```

---

## 4. Dictionnaires de traduction (`lib/l10n/`)

Créer le dossier `lib/l10n/` contenant les deux fichiers `.arb` suivants (strictement synchronisés sur les mêmes clés) :

### A. `lib/l10n/app_fr.arb` (Langue modèle par défaut)
```json
{
  "@@locale": "fr",
  "appTitle": "Assistearn",
  "projectsTitle": "PROJETS",
  "newProject": "Nouveau projet",
  "createProjectDialogTitle": "Créer un projet",
  "projectNameHint": "Nom du projet (ex: Air France)",
  "projectNameRequired": "Veuillez saisir un nom de projet",
  "cancel": "Annuler",
  "create": "Créer",
  "delete": "Supprimer",
  "searchHint": "Rechercher...",
  "labelsFilter": "Labels",
  "clearFilters": "Réinitialiser",
  "noCoursesFound": "Aucun cours trouvé",
  "addCourse": "Ajouter un cours",
  "copiedToClipboard": "Code copié dans le presse-papiers",
  "languageSwitchTooltip": "Changer de langue"
}
```

### B. `lib/l10n/app_en.arb` (Traduction anglaise)
```json
{
  "@@locale": "en",
  "appTitle": "Assistearn",
  "projectsTitle": "PROJECTS",
  "newProject": "New project",
  "createProjectDialogTitle": "Create a project",
  "projectNameHint": "Project name (e.g. Air France)",
  "projectNameRequired": "Please enter a project name",
  "cancel": "Cancel",
  "create": "Create",
  "delete": "Delete",
  "searchHint": "Search...",
  "labelsFilter": "Labels",
  "clearFilters": "Reset",
  "noCoursesFound": "No courses found",
  "addCourse": "Add a course",
  "copiedToClipboard": "Code copied to clipboard",
  "languageSwitchTooltip": "Switch language"
}
```

---

## 5. Point d'entrée minimal (`lib/main.dart`)

Mettre à jour `lib/main.dart` pour vérifier que l'application démarre avec `AppLocalizations` configuré :
- Déclarer `localizationsDelegates: AppLocalizations.localizationsDelegates` et `supportedLocales: AppLocalizations.supportedLocales`.
- Configurer un `ThemeData` Material 3 supportant les modes clair et sombre (`ThemeMode.system`).
- Afficher temporairement un `Scaffold` basique affichant `AppLocalizations.of(context)!.projectsTitle` en attendant la Brique 3.

---

## 6. Critères d'acceptation (Checklist de validation)

Avant de passer à la **Spec 02**, l'agent doit exécuter et valider :
- [ ] `flutter pub get` s'exécute sans conflit de dépendances.
- [ ] `flutter gen-l10n` génère `app_localizations.dart` sans avertissement ni clé manquante.
- [ ] Le dossier `assets/courses/` existe et contient `sample_dart.md`.
- [ ] `flutter analyze` retourne **0 erreur** et **0 warning**.