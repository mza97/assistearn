# Spec 05 — Lecteur de Cours Markdown (`CourseReaderScreen`) & Coloration Syntaxique

## 1. Objectif
Implémenter le lecteur de cours d'**Assistearn** (`lib/screens/course_reader_screen.dart`) et son moteur de rendu de code (`lib/widgets/code_block_builder.dart`) conformément aux règles de rendu (`markdown-rendering.md`) et à l'internationalisation (`localization.md`) :
1. Charger le contenu brut du fichier `.md` associé au cours via `CoursesRepository.loadCourseMarkdown(course.assetPath)`.
2. Afficher le contenu Markdown interprété de manière fluide et lisible sur mobile (`Markdown` de `flutter_markdown`), accompagné des labels du cours en en-tête.
3. Remplacer le rendu par défaut des blocs de code (`pre` / `code`) par un `MarkdownElementBuilder` personnalisé (`CodeBlockBuilder`) offrant :
   - La détection automatique du langage depuis la classe CSS (`language-dart`, `language-java`, `language-sql`, etc.).
   - La coloration syntaxique via `flutter_highlight` adaptée au thème actif (clair ou sombre).
   - Le défilement horizontal (`SingleChildScrollView`) sans retour à la ligne forcé (`softWrap: false`).
   - Un badge discret indiquant le langage et un bouton **Copier** avec retour visuel (`SnackBar` localisé + changement temporaire d'icône).
4. Permettre à l'utilisateur d'ajuster rapidement la taille de police de lecture (`A-` / `A+`) dans l'`AppBar` pour un confort optimal sur smartphone.

---

## 2. Mise à jour des traductions (`lib/l10n/`)

Ajouter les clés suivantes dans les deux fichiers `.arb`, puis exécuter `flutter gen-l10n` :

### A. Ajouts dans `lib/l10n/app_fr.arb`
```json
  "copyCodeTooltip": "Copier le code",
  "codeCopied": "Code copié",
  "courseLoadError": "Impossible de charger le contenu du cours.",
  "decreaseFontSize": "Réduire la taille du texte",
  "increaseFontSize": "Augmenter la taille du texte"
```

### B. Ajouts dans `lib/l10n/app_en.arb`
```json
  "copyCodeTooltip": "Copy code",
  "codeCopied": "Code copied",
  "courseLoadError": "Unable to load course content.",
  "decreaseFontSize": "Decrease text size",
  "increaseFontSize": "Increase text size"
```

---

## 3. Constructeur de Blocs de Code : `lib/widgets/code_block_builder.dart`

Créer `CodeBlockBuilder extends MarkdownElementBuilder` pour personnaliser le rendu des blocs de code multi-lignes (` ```lang ... ``` `) tout en distinguant le code inline (` `code` `) :

### A. Distinction Bloc de code vs Code inline
- Dans `visitElementAfter(md.Element element, TextStyle? preferredStyle)` :
  - Extraire le texte brut `final String code = element.textContent;` (en retirant uniquement l'éventuel saut de ligne final superflus `trimRight()`).
  - Détecter si l'élément est un bloc de code multi-ligne (présence de `class="language-..."` dans `element.attributes['class']` ou présence d'un saut de ligne `\n` dans `code`).
  - **Si code inline simple :** Retourner `null` (ou un `Text` stylisé) afin que `flutter_markdown` le rende naturellement au fil du paragraphe.

### B. Rendu d'un bloc de code complet (`Widget`)
Pour un bloc de code :
1. **Extraction du langage :**
   - Lire `final String? classAttr = element.attributes['class'];`.
   - Si `classAttr != null && classAttr.startsWith('language-')`, extraire `final String language = classAttr.replaceFirst('language-', '').trim();` (sinon `'plaintext'`).
2. **Thème de coloration (`flutter_highlight/themes/`) :**
   - Détecter le mode sombre via `final bool isDark = Theme.of(context).brightness == Brightness.dark;`.
   - Utiliser `atomOneDarkTheme` (ou `draculaTheme`) en mode sombre et `atomOneLightTheme` (ou `githubTheme`) en mode clair.
   - Surcharger le fond du thème (`'root': TextStyle(backgroundColor: Colors.transparent, ...)`) pour l'intégrer harmonieusement dans un `Container` arrondi (`BorderRadius.circular(10)`) avec bordure subtile (`Theme.of(context).colorScheme.outlineVariant`).
3. **Barre supérieure du bloc de code :**
   - `Row` affichant à gauche le nom du langage en majuscules discrètes (`language.toUpperCase()`, `labelSmall`) et à droite un bouton compact de copie (`IconButton` ou `TextButton.icon` avec `Icons.copy_rounded`).
   - **Action au clic sur Copier :**
     - Copier `code` dans le presse-papiers via `Clipboard.setData(ClipboardData(text: code))`.
     - Afficher un `ScaffoldMessenger.of(context).showSnackBar(...)` avec le message localisé `AppLocalizations.of(context)!.copiedToClipboard` (durée `2 secondes`) et basculer brièvement l'icône vers `Icons.check_rounded`.
4. **Zone de code scrollable horizontalement (Critique sur mobile) :**
   - Envelopper le widget `HighlightView` dans :
     ```dart
     SingleChildScrollView(
       scrollDirection: Axis.horizontal,
       padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
       child: HighlightView(
         code,
         language: language,
         theme: syntaxTheme,
         textStyle: const TextStyle(
           fontFamily: 'monospace',
           fontSize: 13.5,
           height: 1.45,
         ),
       ),
     )
     ```
   - Garantir qu'aucune ligne longue ne soit coupée ou renvoyée à la ligne automatiquement.

---

## 4. Architecture de `lib/screens/course_reader_screen.dart`

Créer `CourseReaderScreen` (`StatefulWidget`) recevant `final Course course;` et `final CoursesRepository repository;` :

### A. État et chargement asynchrone
- Charger le contenu Markdown dans `initState()` via `Future<String> _markdownFuture = widget.repository.loadCourseMarkdown(widget.course.assetPath);`.
- Gérer un multiplicateur de taille de texte `double _fontScale = 1.0;` (borné entre `0.85` et `1.4`, ajustable par pas de `0.1`).

### B. En-tête (`AppBar`)
- **Titre :** `widget.course.title` (`overflow: TextOverflow.ellipsis`).
- **Actions :** Deux boutons compacts `IconButton` (`Icons.text_decrease` et `Icons.text_increase`) avec leurs tooltips localisés (`decreaseFontSize`, `increaseFontSize`) pour adapter la taille de lecture du cours.

### C. Corps de l'écran (`FutureBuilder<String>`)
- **En cours de chargement :** `Center(child: CircularProgressIndicator())`.
- **En cas d'erreur ou contenu vide :** Afficher un message d'erreur localisé (`courseLoadError`) centré.
- **Une fois chargé :**
  - Utiliser un `SingleChildScrollView` vertical (`padding: const EdgeInsets.all(16.0)`) contenant :
    1. **Bandeau de métadonnées (si `course.labels.isNotEmpty`) :** Une `Wrap(spacing: 6, runSpacing: 6)` affichant les `LabelChip` du cours en haut du document, suivie d'un `Divider(height: 24)`.
    2. **Rendu Markdown :** Utiliser `MarkdownBody` (puisque le scroll vertical est géré par le parent `SingleChildScrollView`) avec :
       - `data: markdownContent`
       - `selectable: true` (permet de sélectionner/copier du texte librement)
       - `builders: {'code': CodeBlockBuilder(context: context)}`
       - `styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(...)` appliquant `_fontScale` aux paragraphes (`p`), titres (`h1`, `h2`, `h3`), listes (`listBullet`) et tableaux (`tableBody`), avec des espacements verticaux confortables (`h1Padding`, `h2Padding`, `blockSpacing: 12.0`).

---

## 5. Critères d'acceptation (Checklist de validation)

Avant de considérer le socle MVP d'**Assistearn** terminé, l'agent doit valider :
- [ ] `flutter gen-l10n` s'exécute sans erreur avec les nouvelles clés FR et EN.
- [ ] Le clic sur un cours dans `ProjectDetailScreen` ouvre `CourseReaderScreen` et affiche le fichier `.md` interprété (titres, listes, gras, tableaux, citations).
- [ ] Les blocs de code sont colorés syntaxiquement selon leur langage (`dart`, `java`, `sql`, etc.), défilent horizontalement sans casser les lignes sur petit écran, et possèdent un bouton **Copier** fonctionnel.
- [ ] Les boutons `A-` / `A+` ajustent dynamiquement la taille du texte du cours sans casser la mise en page.
- [ ] Le rendu s'adapte proprement aux thèmes clair et sombre d'Android.
- [ ] Un test widget dans `test/course_reader_screen_test.dart` vérifie le chargement d'un cours Markdown, l'affichage des labels, la présence du bouton de copie sur un bloc de code et l'action de copie dans le presse-papiers.
- [ ] `flutter test` et `flutter analyze` passent avec **0 erreur** et **0 warning**.