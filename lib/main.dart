import 'package:material_ui/material_ui.dart';

import 'data/courses_repository.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';

/// Entry point of the Assistearn Flutter application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = CoursesRepository();
  final initialLocale = await resolveInitialLocale(
    repository: repository,
    systemLocale: WidgetsBinding.instance.platformDispatcher.locale,
  );
  runApp(MainApp(repository: repository, initialLocale: initialLocale));
}

/// Resolves the initial UI [Locale] from persisted preferences, falling back
/// to [systemLocale] when supported (`fr` or `en`), or French (`fr`) otherwise.
Future<Locale> resolveInitialLocale({
  required CoursesRepository repository,
  Locale? systemLocale,
}) async {
  final savedCode = await repository.loadSavedLocaleCode();
  if (savedCode != null) {
    return Locale(savedCode);
  }
  return fallbackLocaleFor(systemLocale);
}

/// Returns a supported [Locale] matching [systemLocale] (`fr` or `en`), or
/// French (`fr`) as the default fallback.
Locale fallbackLocaleFor(Locale? systemLocale) {
  final languageCode = systemLocale?.languageCode.toLowerCase();
  if (languageCode != null &&
      CoursesRepository.supportedLocaleCodes.contains(languageCode)) {
    return Locale(languageCode);
  }
  return const Locale('fr');
}

/// Root widget configuring Material 3 theming and reactive FR/EN localization.
class MainApp extends StatefulWidget {
  /// Creates the root [MainApp] widget.
  ///
  /// Optional [repository] and [initialLocale] parameters support dependency
  /// injection during app startup and widget testing.
  const MainApp({super.key, this.repository, this.initialLocale});

  /// The repository used to persist projects and locale preferences.
  final CoursesRepository? repository;

  /// The preloaded initial [Locale], if already resolved before startup.
  final Locale? initialLocale;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final CoursesRepository _repository;
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? CoursesRepository();
    _locale =
        widget.initialLocale ??
        fallbackLocaleFor(WidgetsBinding.instance.platformDispatcher.locale);

    if (widget.initialLocale == null) {
      _restoreSavedLocale();
    }
  }

  Future<void> _restoreSavedLocale() async {
    final savedCode = await _repository.loadSavedLocaleCode();
    if (!mounted || savedCode == null || savedCode == _locale.languageCode) {
      return;
    }
    setState(() {
      _locale = Locale(savedCode);
    });
  }

  Future<void> _handleLocaleChanged(Locale newLocale) async {
    final nextCode = newLocale.languageCode.toLowerCase();
    if (!CoursesRepository.supportedLocaleCodes.contains(nextCode) ||
        nextCode == _locale.languageCode) {
      return;
    }

    setState(() {
      _locale = Locale(nextCode);
    });
    await _repository.saveLocaleCode(nextCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: _locale,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        return fallbackLocaleFor(locale);
      },
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(
        repository: _repository,
        currentLocale: _locale,
        onLocaleChanged: _handleLocaleChanged,
      ),
    );
  }
}
