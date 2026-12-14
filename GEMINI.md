# Projet : Assistearn (Application Android Flutter)

## Présentation
Assistearn est une application Android développée en Flutter permettant de classer, rechercher, filtrer et lire des cours de programmation au format Markdown (`.md`) embarqués dans l'application.

## Stack Technique & Internationalisation
- **Framework :** Flutter (Dart) — Material 3 (avec support natif du mode sombre).
- **Rendu Markdown :** `flutter_markdown` + `flutter_highlight` (coloration syntaxique).
- **Internationalisation (i18n) :** `flutter_localizations` + `intl` (fichiers `.arb` dans `lib/l10n/` pour `fr` et `en`).
- **Persistance locale :** `shared_preferences` (sauvegarde des projets créés par l'utilisateur et de la langue active `fr`/`en`).

## Modèle de données
- **Project (`Projet`)** : Contient un `id`, un `name` (ex: `"Air France"`) et une liste de cours associés.
- **Course (`Cours / Fichier`)** : Rattaché à un projet. Contient un `id`, un `title`, une liste de `labels` (ex: `["Java", "Spring"]`) et un `assetPath` pointant vers un fichier `.md` dans `assets/courses/`.

## Architecture des fichiers
```text
assistearn/
├── GEMINI.md                     # Instructions globales du projet (ce fichier)
├── l10n.yaml                     # Configuration de génération des traductions
├── pubspec.yaml                  # Dépendances et déclaration des assets/courses/
├── .agent/
│   └── rules/                    # Règles modulaires Antigravity
│       ├── ui-wireframes.md      # Maquettes et ergonomie des écrans
│       ├── markdown-rendering.md # Règles d'affichage du code et du Markdown
│       ├── data-and-search.md    # Persistance locale et filtrage combiné
│       └── localization.md       # Gestion bilingue FR/EN de l'interface
├── assets/
│   ├── courses/                  # Fichiers .md des cours de programmation
│   └── images/                   # Fichiers images dont le logo
└── lib/
    ├── main.dart                 # Point d'entrée, thème et gestionnaire de Locale
    ├── l10n/
    │   ├── app_fr.arb            # Traductions françaises (template par défaut)
    │   └── app_en.arb            # Traductions anglaises
    ├── models/
    │   ├── project.dart          # Modèle Projet
    │   └── course.dart           # Modèle Cours
    ├── data/
    │   └── courses_repository.dart   # Chargement des assets .md et stockage local
    ├── screens/
    │   ├── home_screen.dart          # Accueil (Switch FR/EN, Projets ou état vide)
    │   ├── project_detail_screen.dart# Liste des cours + recherche titre & labels
    │   └── course_reader_screen.dart # Lecteur de cours Markdown interprété
    └── widgets/
        ├── code_block_builder.dart   # Coloration syntaxique + scroll horizontal + copier
        └── label_chip.dart           # Badge visuel pour les labels
```

## Directives générales pour l'agent
1. **Respect des règles modulaires :** Toujours consulter et appliquer les consignes situées dans `.agents/rules/` avant de créer ou modifier un fichier.
2. **Respect des maquettes :** Suivre strictement l'agencement visuel défini dans `.agents/rules/ui-wireframes.md` (accueil avec/sans projets, barre de recherche + multi-select de labels, ligne fichier + labels).
3. **Bilinguisme strict (UI uniquement) :** Ne jamais écrire de texte d'interface en dur dans les widgets (`lib/screens/`, `lib/widgets/`). Toujours passer par `AppLocalizations` et maintenir `app_fr.arb` et `app_en.arb` synchronisés. Ne jamais traduire le contenu des fichiers `.md` ni les noms/labels saisis par l'utilisateur.
4. **Lisibilité du code sur mobile :** Garantir que chaque bloc de code dans un cours `.md` dispose d'un défilement horizontal (`SingleChildScrollView`), d'une police monospace et d'un bouton de copie.
5. **Vérification :** Exécuter `flutter analyze` après toute modification structurelle pour garantir l'absence d'erreurs de compilation ou de typage.