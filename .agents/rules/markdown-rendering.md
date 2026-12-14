---
trigger: glob
globs: "**/lib/screens/course_reader_screen.dart, **/lib/widgets/code_block_builder.dart"
description: "Rendu Markdown et blocs de code lisibles sur mobile."
---

# Règles de rendu des cours Markdown

- **Moteur de rendu :** Utiliser `flutter_markdown` couplé à `flutter_highlight` pour la coloration syntaxique.
- **Blocs de code (Critique sur mobile) :**
  - Ne jamais laisser les lignes de code longues se casser à la ligne (`softWrap: false`).
  - Envelopper chaque bloc de code dans un `SingleChildScrollView(scrollDirection: Axis.horizontal)`.
  - Ajouter un bouton "Copier" (`Icons.copy`) discret en haut à droite de chaque bloc de code avec retour visuel (`SnackBar` ou changement d'icône).
  - Utiliser une police à chasse fixe (`monospace`) de taille `13.5` à `14.0`.
- **Marges de lecture :** Appliquer un padding horizontal confortable (`16.0` minimum) et un espacement suffisant entre les titres (`#`, `##`) et les paragraphes.