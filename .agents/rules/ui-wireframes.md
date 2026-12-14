---
trigger: glob
globs: "**/lib/screens/**/*.dart, **/lib/widgets/**/*.dart"
description: "Maquettes et ergonomie des écrans Assistearn."
---

# Spécifications des écrans (Wireframes Assistearn)

## 1. Écran d'accueil (`home_screen.dart`)
- **En-tête :**
  - Placer un sélecteur compact de langue (`FR | EN`, ex: `SegmentedButton` ou bouton pill discret) en haut à droite de l'écran d'accueil.
  - Afficher le logo `assets\images\logo.png`  centré en haut de l'écran.
- **Cas A — Au moins un projet existe :**
  - Afficher le titre de section localisé (`PROJETS` / `PROJECTS`) sous le logo.
  - Afficher la liste verticale des projets existants.
  - Placer un bouton rond `+` (`FloatingActionButton`) en bas à droite.
- **Cas B — Aucun projet (État vide) :**
  - Afficher au centre de l'écran une rangée (`Row`) composée d'un bouton circulaire `+` suivi du texte localisé (`"Nouveau projet"` / `"New project"`).

## 2. Écran d'un projet (`project_detail_screen.dart`)
- **En-tête :** Afficher le nom du projet tout en haut (ex: `Projet Air France`).
- **Barre de recherche et filtres (sur une seule ligne `Row`) :**
  - **À gauche (`Expanded`) :** Champ texte (`TextField`) `Search` filtrant les fichiers par titre en temps réel (insensible à la casse).
  - **À droite :** Bouton/menu `Multi-select` permettant de sélectionner un ou plusieurs labels.
- **Liste des fichiers :**
  - Chaque élément de la liste est une ligne (`Row` ou `ListTile`) affichant **le titre du fichier à gauche** et **ses labels associés à droite** (sous forme de badges/chips compacts).
  - Le tap sur une ligne ouvre `course_reader_screen.dart`.