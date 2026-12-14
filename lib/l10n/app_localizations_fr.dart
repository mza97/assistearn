// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Assistearn';

  @override
  String get projectsTitle => 'PROJETS';

  @override
  String get newProject => 'Nouveau projet';

  @override
  String get createProjectDialogTitle => 'Créer un projet';

  @override
  String get projectNameHint => 'Nom du projet (ex: Air France)';

  @override
  String get projectNameRequired => 'Veuillez saisir un nom de projet';

  @override
  String get cancel => 'Annuler';

  @override
  String get create => 'Créer';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteProjectDialogTitle => 'Supprimer le projet';

  @override
  String deleteProjectConfirmation(String projectName) {
    return 'Voulez-vous vraiment supprimer « $projectName » ?';
  }

  @override
  String courseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours .md',
      one: '1 cours .md',
      zero: '0 cours .md',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'Rechercher...';

  @override
  String get clearSearchTooltip => 'Effacer la recherche';

  @override
  String get labelsFilter => 'Labels';

  @override
  String get clearFilters => 'Réinitialiser';

  @override
  String get apply => 'Appliquer';

  @override
  String get noCoursesFound => 'Aucun cours trouvé';

  @override
  String get noAssetCoursesAvailable => 'Aucun fichier Markdown disponible.';

  @override
  String get addCourse => 'Ajouter un cours';

  @override
  String get addCourseDialogTitle => 'Ajouter un cours au projet';

  @override
  String get editCourseDialogTitle => 'Modifier le cours';

  @override
  String get selectMarkdownFile => 'Fichier Markdown (.md)';

  @override
  String get courseTitleHint => 'Titre du cours (ex: Architecture Spring)';

  @override
  String get courseTitleRequired => 'Veuillez saisir un titre';

  @override
  String get courseLabelsHint =>
      'Labels séparés par des virgules (ex: Java, Spring)';

  @override
  String get newLabelHint => 'Nouveau label...';

  @override
  String get addLabelTooltip => 'Ajouter ce label';

  @override
  String get add => 'Ajouter';

  @override
  String get save => 'Enregistrer';

  @override
  String get allLabelsSelected => 'Tous les labels';

  @override
  String selectedLabelsCount(int count) {
    return '$count label(s)';
  }

  @override
  String get copiedToClipboard => 'Code copié dans le presse-papiers';

  @override
  String get copyCodeTooltip => 'Copier le code';

  @override
  String get codeCopied => 'Code copié';

  @override
  String get courseLoadError => 'Impossible de charger le contenu du cours.';

  @override
  String get decreaseFontSize => 'Réduire la taille du texte';

  @override
  String get increaseFontSize => 'Augmenter la taille du texte';

  @override
  String get languageSwitchTooltip => 'Changer de langue';

  @override
  String get languageCodeFr => 'FR';

  @override
  String get languageCodeEn => 'EN';

  @override
  String get languageFrenchName => 'Français';

  @override
  String get languageEnglishName => 'Anglais';
}
