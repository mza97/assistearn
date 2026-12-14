// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Assistearn';

  @override
  String get projectsTitle => 'PROJECTS';

  @override
  String get newProject => 'New project';

  @override
  String get createProjectDialogTitle => 'Create a project';

  @override
  String get projectNameHint => 'Project name (e.g. Air France)';

  @override
  String get projectNameRequired => 'Please enter a project name';

  @override
  String get cancel => 'Cancel';

  @override
  String get create => 'Create';

  @override
  String get delete => 'Delete';

  @override
  String get deleteProjectDialogTitle => 'Delete project';

  @override
  String deleteProjectConfirmation(String projectName) {
    return 'Are you sure you want to delete \"$projectName\"?';
  }

  @override
  String courseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count .md courses',
      one: '1 .md course',
      zero: '0 .md courses',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'Search...';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String get labelsFilter => 'Labels';

  @override
  String get clearFilters => 'Reset';

  @override
  String get apply => 'Apply';

  @override
  String get noCoursesFound => 'No courses found';

  @override
  String get noAssetCoursesAvailable => 'No Markdown files available.';

  @override
  String get addCourse => 'Add a course';

  @override
  String get addCourseDialogTitle => 'Add a course to project';

  @override
  String get editCourseDialogTitle => 'Edit course';

  @override
  String get selectMarkdownFile => 'Markdown file (.md)';

  @override
  String get courseTitleHint => 'Course title (e.g. Spring Architecture)';

  @override
  String get courseTitleRequired => 'Please enter a title';

  @override
  String get courseLabelsHint => 'Comma-separated labels (e.g. Java, Spring)';

  @override
  String get newLabelHint => 'New label...';

  @override
  String get addLabelTooltip => 'Add this label';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get allLabelsSelected => 'All labels';

  @override
  String selectedLabelsCount(int count) {
    return '$count label(s)';
  }

  @override
  String get copiedToClipboard => 'Code copied to clipboard';

  @override
  String get copyCodeTooltip => 'Copy code';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get courseLoadError => 'Unable to load course content.';

  @override
  String get decreaseFontSize => 'Decrease text size';

  @override
  String get increaseFontSize => 'Increase text size';

  @override
  String get languageSwitchTooltip => 'Switch language';

  @override
  String get languageCodeFr => 'FR';

  @override
  String get languageCodeEn => 'EN';

  @override
  String get languageFrenchName => 'French';

  @override
  String get languageEnglishName => 'English';
}
