import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Assistearn'**
  String get appTitle;

  /// No description provided for @projectsTitle.
  ///
  /// In fr, this message translates to:
  /// **'PROJETS'**
  String get projectsTitle;

  /// No description provided for @newProject.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau projet'**
  String get newProject;

  /// No description provided for @createProjectDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un projet'**
  String get createProjectDialogTitle;

  /// No description provided for @projectNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom du projet (ex: Air France)'**
  String get projectNameHint;

  /// No description provided for @projectNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir un nom de projet'**
  String get projectNameRequired;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @create.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get create;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @deleteProjectDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le projet'**
  String get deleteProjectDialogTitle;

  /// Message de confirmation avant suppression d'un projet.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous vraiment supprimer « {projectName} » ?'**
  String deleteProjectConfirmation(String projectName);

  /// Nombre de fichiers Markdown associés à un projet.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 cours .md} =1{1 cours .md} other{{count} cours .md}}'**
  String courseCount(int count);

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher...'**
  String get searchHint;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get clearSearchTooltip;

  /// No description provided for @labelsFilter.
  ///
  /// In fr, this message translates to:
  /// **'Labels'**
  String get labelsFilter;

  /// No description provided for @clearFilters.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get clearFilters;

  /// No description provided for @apply.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get apply;

  /// No description provided for @noCoursesFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun cours trouvé'**
  String get noCoursesFound;

  /// No description provided for @noAssetCoursesAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucun fichier Markdown disponible.'**
  String get noAssetCoursesAvailable;

  /// No description provided for @addCourse.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un cours'**
  String get addCourse;

  /// No description provided for @addCourseDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un cours au projet'**
  String get addCourseDialogTitle;

  /// No description provided for @editCourseDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le cours'**
  String get editCourseDialogTitle;

  /// No description provided for @selectMarkdownFile.
  ///
  /// In fr, this message translates to:
  /// **'Fichier Markdown (.md)'**
  String get selectMarkdownFile;

  /// No description provided for @courseTitleHint.
  ///
  /// In fr, this message translates to:
  /// **'Titre du cours (ex: Architecture Spring)'**
  String get courseTitleHint;

  /// No description provided for @courseTitleRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir un titre'**
  String get courseTitleRequired;

  /// No description provided for @courseLabelsHint.
  ///
  /// In fr, this message translates to:
  /// **'Labels séparés par des virgules (ex: Java, Spring)'**
  String get courseLabelsHint;

  /// No description provided for @newLabelHint.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau label...'**
  String get newLabelHint;

  /// No description provided for @addLabelTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter ce label'**
  String get addLabelTooltip;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @allLabelsSelected.
  ///
  /// In fr, this message translates to:
  /// **'Tous les labels'**
  String get allLabelsSelected;

  /// Nombre de labels sélectionnés dans le filtre multi-select.
  ///
  /// In fr, this message translates to:
  /// **'{count} label(s)'**
  String selectedLabelsCount(int count);

  /// No description provided for @copiedToClipboard.
  ///
  /// In fr, this message translates to:
  /// **'Code copié dans le presse-papiers'**
  String get copiedToClipboard;

  /// No description provided for @copyCodeTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Copier le code'**
  String get copyCodeTooltip;

  /// No description provided for @codeCopied.
  ///
  /// In fr, this message translates to:
  /// **'Code copié'**
  String get codeCopied;

  /// No description provided for @courseLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le contenu du cours.'**
  String get courseLoadError;

  /// No description provided for @decreaseFontSize.
  ///
  /// In fr, this message translates to:
  /// **'Réduire la taille du texte'**
  String get decreaseFontSize;

  /// No description provided for @increaseFontSize.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter la taille du texte'**
  String get increaseFontSize;

  /// No description provided for @languageSwitchTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Changer de langue'**
  String get languageSwitchTooltip;

  /// No description provided for @languageCodeFr.
  ///
  /// In fr, this message translates to:
  /// **'FR'**
  String get languageCodeFr;

  /// No description provided for @languageCodeEn.
  ///
  /// In fr, this message translates to:
  /// **'EN'**
  String get languageCodeEn;

  /// No description provided for @languageFrenchName.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFrenchName;

  /// No description provided for @languageEnglishName.
  ///
  /// In fr, this message translates to:
  /// **'Anglais'**
  String get languageEnglishName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
