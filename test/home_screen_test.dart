import 'package:assistearn/data/courses_repository.dart';
import 'package:assistearn/main.dart';
import 'package:assistearn/screens/project_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late CoursesRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    repository = CoursesRepository(preferences: prefs);
  });

  group('Locale resolution', () {
    test(
      'prefers saved locale over system locale and falls back to fr',
      () async {
        expect(
          await resolveInitialLocale(
            repository: repository,
            systemLocale: const Locale('de'),
          ),
          equals(const Locale('fr')),
        );

        expect(
          await resolveInitialLocale(
            repository: repository,
            systemLocale: const Locale('en', 'US'),
          ),
          equals(const Locale('en')),
        );

        await repository.saveLocaleCode('en');
        expect(
          await resolveInitialLocale(
            repository: repository,
            systemLocale: const Locale('fr', 'FR'),
          ),
          equals(const Locale('en')),
        );
      },
    );
  });

  group('HomeScreen', () {
    testWidgets(
      'transitions from empty state to project list after creating a project',
      (tester) async {
        await tester.pumpWidget(
          MainApp(repository: repository, initialLocale: const Locale('fr')),
        );
        await tester.pumpAndSettle();

        // Empty state: logo + centered circular '+' with 'Nouveau projet'.
        expect(find.byType(Image), findsOneWidget);
        expect(
          find.byKey(const Key('empty_new_project_button')),
          findsOneWidget,
        );
        expect(find.text('Nouveau projet'), findsOneWidget);
        expect(find.text('PROJETS'), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);

        // Open creation dialog from the empty-state button.
        await tester.tap(find.byKey(const Key('empty_new_project_button')));
        await tester.pumpAndSettle();
        expect(find.text('Créer un projet'), findsOneWidget);

        // Empty submission triggers localized validation error.
        await tester.tap(find.text('Créer'));
        await tester.pumpAndSettle();
        expect(find.text('Veuillez saisir un nom de projet'), findsOneWidget);

        // Enter a valid project name and confirm.
        await tester.enterText(find.byType(TextFormField), 'Air France');
        await tester.tap(find.text('Créer'));
        await tester.pumpAndSettle();

        // Populated state: 'PROJETS' title, project card, circular FAB.
        expect(find.text('PROJETS'), findsOneWidget);
        expect(find.text('Air France'), findsOneWidget);
        expect(find.text('0 cours .md'), findsOneWidget);
        expect(find.byKey(const Key('add_project_fab')), findsOneWidget);
        expect(find.byKey(const Key('empty_new_project_button')), findsNothing);
      },
    );

    testWidgets(
      'switches language FR <-> EN live and persists choice across restart',
      (tester) async {
        await tester.pumpWidget(
          MainApp(repository: repository, initialLocale: const Locale('fr')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Nouveau projet'), findsOneWidget);

        // Switch from FR to EN in empty state.
        await tester.tap(find.text('EN'));
        await tester.pumpAndSettle();

        expect(find.text('New project'), findsOneWidget);
        expect(find.text('Nouveau projet'), findsNothing);
        expect(await repository.loadSavedLocaleCode(), equals('en'));

        // Create a project in EN to verify dialogs and list translations.
        await tester.tap(find.byKey(const Key('empty_new_project_button')));
        await tester.pumpAndSettle();
        expect(find.text('Create a project'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField), 'Mobile Flutter');
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        expect(find.text('PROJECTS'), findsOneWidget);
        expect(find.text('Mobile Flutter'), findsOneWidget);
        expect(find.text('0 .md courses'), findsOneWidget);

        // Switch back to FR and verify immediate UI update.
        await tester.tap(find.text('FR'));
        await tester.pumpAndSettle();

        expect(find.text('PROJETS'), findsOneWidget);
        expect(find.text('0 cours .md'), findsOneWidget);
        expect(await repository.loadSavedLocaleCode(), equals('fr'));

        // Switch to EN, then simulate a Hot Restart with a fresh MainApp.
        await tester.tap(find.text('EN'));
        await tester.pumpAndSettle();
        expect(await repository.loadSavedLocaleCode(), equals('en'));

        await tester.pumpWidget(
          MainApp(key: UniqueKey(), repository: repository),
        );
        await tester.pumpAndSettle();

        expect(find.text('PROJECTS'), findsOneWidget);
        expect(find.text('Mobile Flutter'), findsOneWidget);
      },
    );

    testWidgets(
      'deletes a project after confirmation and returns to empty state',
      (tester) async {
        await repository.createProject('Air France');

        await tester.pumpWidget(
          MainApp(repository: repository, initialLocale: const Locale('fr')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Air France'), findsOneWidget);

        // Tap delete and cancel first.
        await tester.tap(find.byTooltip('Supprimer'));
        await tester.pumpAndSettle();
        expect(find.text('Supprimer le projet'), findsOneWidget);

        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        expect(find.text('Air France'), findsOneWidget);

        // Tap delete and confirm.
        await tester.tap(find.byTooltip('Supprimer'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Supprimer'));
        await tester.pumpAndSettle();

        expect(find.text('Air France'), findsNothing);
        expect(find.text('Nouveau projet'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
      },
    );

    testWidgets('navigates to ProjectDetailScreen when tapping a project', (
      tester,
    ) async {
      await repository.createProject('Air France');

      await tester.pumpWidget(
        MainApp(repository: repository, initialLocale: const Locale('fr')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Air France'));
      await tester.pumpAndSettle();

      expect(find.byType(ProjectDetailScreen), findsOneWidget);
      expect(find.text('Air France'), findsOneWidget);
    });

    testWidgets(
      'meets accessibility guidelines in empty and populated states',
      (tester) async {
        final semanticsHandle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            MainApp(repository: repository, initialLocale: const Locale('fr')),
          );
          await tester.pumpAndSettle();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          await repository.createProject('Air France');
          await tester.pumpWidget(
            MainApp(
              key: UniqueKey(),
              repository: repository,
              initialLocale: const Locale('fr'),
            ),
          );
          await tester.pumpAndSettle();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        } finally {
          semanticsHandle.dispose();
        }
      },
    );
  });
}
