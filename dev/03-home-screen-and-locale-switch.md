# Spec 03 — Écran d'accueil (`HomeScreen`), Logo et Switcher de langue (`FR / EN`)

## 1. Objectif
Implémenter l'écran d'accueil complet d'**Assistearn** conformément aux maquettes (`ui-wireframes.md`) et aux règles d'internationalisation (`localization.md`) :
1. Mettre en place la gestion réactive de la `Locale` (`fr` / `en`) dans `lib/main.dart` avec persistance via `CoursesRepository`.
2. Construire `lib/screens/home_screen.dart` divisé en 3 zones verticales :
   - **Haut :** Sélecteur de langue `FR | EN` aligné à droite et logo `assets/images/logo.png` centré.
   - **Milieu / Corps :**
     - **Si au moins 1 projet existe :** Titre `PROJETS` / `PROJECTS`, liste verticale des projets existants et bouton d'action flottant rond `+` en bas à droite.
     - **Si aucun projet n'existe (état vide) :** Bouton rond `+` suivi horizontalement du texte localisé `"Nouveau projet"` / `"New project"` centré dans l'espace principal.
3. Ajouter la boîte de dialogue de création d'un nouveau projet (et la possibilité de supprimer un projet).
4. Préparer la navigation vers `ProjectDetailScreen` (qui sera implémenté dans la **Spec 04**, utiliser un écran placeholder temporaire si nécessaire pour que le code compile sans erreur).

---

## 2. Gestion de la langue dans `lib/main.dart`

Mettre à jour `lib/main.dart` :
1. Charger la langue sauvegardée au démarrage via `CoursesRepository.loadSavedLocaleCode()` (avec repli sur la langue du système si `fr` ou `en`, sinon `fr`).
2. Exposer un mécanisme propre de changement de langue à chaud (ex: `ValueNotifier<Locale>` passé à `HomeScreen`, ou callback `onLocaleChanged(Locale newLocale)`).
3. Lorsqu'un changement de langue est déclenché :
   - Mettre à jour immédiatement l'état de `MaterialApp(locale: _locale, ...)`.
   - Sauvegarder le nouveau code (`'fr'` ou `'en'`) via `CoursesRepository.saveLocaleCode(...)`.

---

## 3. Architecture de l'écran d'accueil (`lib/screens/home_screen.dart`)

Créer `HomeScreen` (`StatefulWidget`) recevant `CoursesRepository`, la `Locale` active et le callback `onLocaleChanged` :

### A. Zone 1 — En-tête (Logo + Switch `FR / EN`)
- Utiliser un `SafeArea` en haut de l'écran.
- **Barre supérieure :** Aligner à droite (`Alignment.centerRight`) un sélecteur compact permettant de basculer en un clic entre **FR** et **EN** (ex: `SegmentedButton<String>` ou paire de boutons/chips compacts `FR` / `EN` indiquant clairement la langue active, avec le `tooltip` localisé `languageSwitchTooltip`).
- **Logo :** Afficher juste en dessous, centré horizontalement (`Center`), l'image `Image.asset('assets/images/logo.png', height: 72, fit: BoxFit.contain)` avec un `errorBuilder` de secours affichant `appTitle` si le fichier image est absent lors des tests.

### B. Zone 2 & 3 — Corps selon l'état des projets

#### Cas 1 : Liste vide (`projects.isEmpty`)
- Ne **pas** afficher le titre `PROJETS` ni le `FloatingActionButton` en bas à droite.
- Centrer dans l'espace restant (`Expanded` -> `Center`) un bouton interactif (`InkWell` ou `TextButton` personnalisé) composé d'une `Row(mainAxisSize: MainAxisSize.min)` contenant :
  1. Un conteneur circulaire (`Container` avec `BoxShape.circle`, couleur primaire du thème, diamètre `48.0`) contenant l'icône `Icons.add` blanche/contrastée.
  2. Un espacement horizontal (`SizedBox(width: 12)`).
  3. Le texte localisé `AppLocalizations.of(context)!.newProject` (`"Nouveau projet"` / `"New project"`) avec une typographie lisible (`titleMedium` ou `titleLarge`).
- Le tap déclenche l'ouverture de la boîte de dialogue de création de projet.

#### Cas 2 : Au moins un projet existe (`projects.isNotEmpty`)
- **Titre de section :** Afficher `AppLocalizations.of(context)!.projectsTitle` (`"PROJETS"` / `"PROJECTS"`) aligné à gauche avec un padding horizontal (`16.0`) et un style affirmé (`titleLarge` en gras).
- **Liste des projets :** `Expanded` contenant un `ListView.separated` (ou `ListView.builder`) affichant chaque `Project` sous forme de carte ou `ListTile` épurée :
  - Nom du projet (`project.name`).
  - Indication discrète du nombre de cours associés (ex: `"${project.courses.length} .md"`).
  - Action de suppression discrète (`IconButton` avec `Icons.delete_outline` ou appui long) avec confirmation, appelant `repository.deleteProject(project.id)`.
  - Le tap sur un projet navigue vers `ProjectDetailScreen(project: project, repository: repository)` et rafraîchit la liste au retour (`await Navigator.push(...)`).
- **Bouton d'ajout :** Placer un `FloatingActionButton` circulaire (`shape: const CircleBorder()`) avec l'icône `Icons.add` en bas à droite du `Scaffold`.

---

## 4. Boîte de dialogue de création de projet

Lors du clic sur le bouton `+` (état vide ou `FloatingActionButton`) :
1. Ouvrir un `AlertDialog` entièrement localisé (`AppLocalizations`) :
   - **Titre :** `createProjectDialogTitle` (`"Créer un projet"` / `"Create a project"`).
   - **Champ texte (`TextFormField`) :** `autofocus: true`, `hintText: projectNameHint` (`"Nom du projet (ex: Air France)"`), validation non vide (`projectNameRequired`).
   - **Actions :** Bouton `cancel` (`"Annuler"` / `"Cancel"`) et bouton `create` (`"Créer"` / `"Create"`).
2. À la validation :
   - Appeler `await repository.createProject(trimmedName)`.
   - Recharger la liste des projets et mettre à jour l'interface (`setState`).

---

## 5. Critères d'acceptation (Checklist de validation)

Avant de passer à la **Spec 04** (Écran détail d'un projet, recherche et multi-select de labels), l'agent doit valider :
- [ ] Aucun texte d'interface n'est écrit en dur dans `home_screen.dart` ni `main.dart` (tout passe par `AppLocalizations`).
- [ ] Le switch `FR | EN` bascule instantanément tous les libellés de l'accueil (`PROJETS` $\leftrightarrow$ `PROJECTS`, `Nouveau projet` $\leftrightarrow$ `New project`, dialogues) et conserve le choix après un Hot Restart.
- [ ] L'état vide affiche exactement le logo en haut, puis au centre le bouton rond `+` suivi du texte `"Nouveau projet"` / `"New project"`.
- [ ] Dès qu'un projet est créé, l'écran bascule sur l'affichage avec le titre `PROJETS` / `PROJECTS`, la liste des projets et le bouton rond `+` en bas à droite.
- [ ] Un test widget dans `test/home_screen_test.dart` vérifie le basculement entre l'état vide et la liste après création d'un projet, ainsi que le changement de langue `FR` $\rightarrow$ `EN`.
- [ ] `flutter test` et `flutter analyze` passent avec **0 erreur** et **0 warning**.