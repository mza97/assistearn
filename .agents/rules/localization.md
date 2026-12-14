---
trigger: glob
globs: "**/lib/**/*.dart, **/l10n.yaml, **/lib/l10n/**/*.arb"
description: "Règles d'internationalisation FR/EN de l'interface Flutter."
---

# Règles d'internationalisation (i18n — Français / Anglais)

## 1. Périmètre strict
- **Interface utilisateur uniquement :** Tous les textes statiques de l'interface (titres de sections, boutons, placeholders de recherche, boîtes de dialogue, messages vides, tooltips) doivent être traduits en **Français (`fr`)** et **Anglais (`en`)**.
- **Contenu des cours exclu :** Les fichiers `.md` dans `assets/courses/`, les noms des projets créés par l'utilisateur et les labels associés aux cours ne sont **jamais** traduits automatiquement.

## 2. Architecture technique Flutter (`flutter_localizations`)
- Utiliser le package officiel `flutter_localizations` et la génération de code `intl` avec `l10n.yaml` à la racine du projet.
- Stocker les traductions dans `lib/l10n/` :
  - `app_fr.arb` (langue par défaut / template)
  - `app_en.arb`
- **Interdiction de textes codés en dur :** Ne jamais écrire de chaîne UI en dur dans les widgets (ex: interdire `Text("Nouveau projet")`). Toujours utiliser `AppLocalizations.of(context)!.newProject`.

## 3. Changement de langue à chaud (Switcher FR / EN)
- L'utilisateur doit pouvoir basculer entre `FR` et `EN` instantanément sans redémarrer l'application.
- Gérer la `Locale` active via un état global (ex: `ValueNotifier<Locale>` ou `Provider`/`Riverpod`) injecté dans `MaterialApp(locale: ...)`.
- Persister la langue choisie localement (via `shared_preferences`) pour la restaurer au lancement suivant (sinon détecter la langue du système si `fr` ou `en`, avec repli sur `fr`).