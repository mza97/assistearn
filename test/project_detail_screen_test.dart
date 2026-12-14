import 'package:assistearn/data/courses_repository.dart';
import 'package:assistearn/l10n/app_localizations.dart';
import 'package:assistearn/models/course.dart';
import 'package:assistearn/models/project.dart';
import 'package:assistearn/screens/course_reader_screen.dart';
import 'package:assistearn/screens/project_detail_screen.dart';
import 'package:assistearn/widgets/label_chip.dart';
import 'package:assistearn/widgets/label_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestApp({
  required Project project,
  required CoursesRepository repository,
  Locale locale = const Locale('fr'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: Brightness.light,
      ),
    ),
    home: ProjectDetailScreen(initialProject: project, repository: repository),
  );
}

void main() {
  late CoursesRepository repository;

  const dartCourse = Course(
    id: 'c-dart',
    title: 'Programmation Asynchrone en Dart',
    labels: <String>['Dart', 'Async'],
    assetPath: 'assets/courses/dart_async.md',
  );
  const springCourse = Course(
    id: 'c-spring',
    title: 'API REST avec Spring Boot',
    labels: <String>['Java', 'Spring'],
    assetPath: 'assets/courses/spring_boot_rest.md',
  );
  const sqlCourse = Course(
    id: 'c-sql',
    title: 'Les Jointures SQL',
    labels: <String>['SQL', 'Base de données'],
    assetPath: 'assets/courses/sql_joins.md',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    repository = CoursesRepository(preferences: prefs);
  });

  group('ProjectDetailScreen', () {
    testWidgets(
      'displays project title, course titles on left with LabelChips on right, '
      'and opens CourseReaderScreen on tap',
      (tester) async {
        final project = await repository.createProject(
          'Air France',
          initialCourses: const <Course>[dartCourse, springCourse],
        );

        await tester.pumpWidget(
          _buildTestApp(project: project, repository: repository),
        );
        await tester.pumpAndSettle();

        expect(find.text('Air France'), findsOneWidget);
        expect(find.text(dartCourse.title), findsOneWidget);
        expect(find.text(springCourse.title), findsOneWidget);

        // Verify LabelChips render and sit to the right of the course title.
        expect(find.byType(LabelChip), findsNWidgets(4));
        final titleRect = tester.getRect(find.text(dartCourse.title));
        final chipRect = tester.getRect(find.widgetWithText(LabelChip, 'Dart'));
        expect(titleRect.left, lessThan(chipRect.left));

        // Tapping a course navigates to CourseReaderScreen.
        await tester.tap(find.text(dartCourse.title));
        await tester.pumpAndSettle();

        expect(find.byType(CourseReaderScreen), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text(dartCourse.title),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'filters courses in real time by case-insensitive title and clears query',
      (tester) async {
        final project = await repository.createProject(
          'Air France',
          initialCourses: const <Course>[dartCourse, springCourse, sqlCourse],
        );

        await tester.pumpWidget(
          _buildTestApp(project: project, repository: repository),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('clear_search_button')), findsNothing);

        await tester.enterText(
          find.byKey(const Key('course_search_field')),
          'SPRING',
        );
        await tester.pumpAndSettle();

        expect(find.text(springCourse.title), findsOneWidget);
        expect(find.text(dartCourse.title), findsNothing);
        expect(find.text(sqlCourse.title), findsNothing);
        expect(find.byKey(const Key('clear_search_button')), findsOneWidget);

        // Non-matching search displays localized empty state.
        await tester.enterText(
          find.byKey(const Key('course_search_field')),
          'Kubernetes',
        );
        await tester.pumpAndSettle();
        expect(find.text('Aucun cours trouvé'), findsOneWidget);

        // Clearing search restores all courses.
        await tester.tap(find.byKey(const Key('clear_search_button')));
        await tester.pumpAndSettle();
        expect(find.text(dartCourse.title), findsOneWidget);
        expect(find.text(springCourse.title), findsOneWidget);
        expect(find.text(sqlCourse.title), findsOneWidget);
      },
    );

    testWidgets(
      'filters courses with multi-select labels and combines with title search',
      (tester) async {
        final project = await repository.createProject(
          'Air France',
          initialCourses: const <Course>[dartCourse, springCourse, sqlCourse],
        );

        await tester.pumpWidget(
          _buildTestApp(project: project, repository: repository),
        );
        await tester.pumpAndSettle();

        expect(find.text('Labels'), findsOneWidget);

        // Open multi-select labels dialog and select 'Java' + 'SQL'.
        await tester.tap(find.byKey(const Key('labels_filter_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(CheckboxListTile, 'Java'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(CheckboxListTile, 'SQL'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('apply_filters_button')));
        await tester.pumpAndSettle();

        expect(find.text('2 label(s)'), findsOneWidget);
        expect(find.text(springCourse.title), findsOneWidget);
        expect(find.text(sqlCourse.title), findsOneWidget);
        expect(find.text(dartCourse.title), findsNothing);

        // Combine label filter with title search (logical AND).
        await tester.enterText(
          find.byKey(const Key('course_search_field')),
          'jointures',
        );
        await tester.pumpAndSettle();

        expect(find.text(sqlCourse.title), findsOneWidget);
        expect(find.text(springCourse.title), findsNothing);
        expect(find.text(dartCourse.title), findsNothing);

        // Reset label filters inside the dialog.
        await tester.tap(find.byKey(const Key('labels_filter_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('clear_filters_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('apply_filters_button')));
        await tester.pumpAndSettle();

        expect(find.text('Labels'), findsOneWidget);
        expect(find.text(sqlCourse.title), findsOneWidget);
      },
    );

    testWidgets('auto-discovers assets, prefills frontmatter in LabelSelector, '
        'adds custom label, and persists course', (tester) async {
      final project = await repository.createProject('Nouveau Projet');

      // Pre-warm Flutter's real AssetManifest and bundled .md files outside
      // FakeAsync so CachingAssetBundle serves them deterministically.
      final preloaded = await tester.runAsync(() async {
        rootBundle.clear();
        return repository.discoverAssetCourses();
      });
      expect(preloaded, isNotNull);
      expect(preloaded!.length, greaterThanOrEqualTo(4));

      await tester.pumpWidget(
        _buildTestApp(project: project, repository: repository),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.text('Aucun cours trouvé'), findsOneWidget);
      final disabledButton = tester.widget<OutlinedButton>(
        find.byKey(const Key('labels_filter_button')),
      );
      expect(disabledButton.onPressed, isNull);

      // Open Add Course dialog: first sorted asset is dart_async.md.
      await tester.tap(find.byKey(const Key('add_course_fab')));
      await tester.pumpAndSettle();
      expect(find.text('Ajouter un cours au projet'), findsOneWidget);
      expect(find.byType(LabelSelector), findsOneWidget);

      // Verify frontmatter title & FilterChips are pre-selected for dart_async.md.
      final titleField = tester.widget<TextFormField>(
        find.byKey(const Key('course_title_field')),
      );
      expect(
        titleField.controller?.text,
        equals('Programmation Asynchrone en Dart'),
      );
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Dart'))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Async'))
            .selected,
        isTrue,
      );

      // Uncheck 'Async' and add a new custom label 'Mobile'.
      await tester.tap(find.widgetWithText(FilterChip, 'Async'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('new_label_field')),
        'Mobile',
      );
      await tester.tap(find.byKey(const Key('add_label_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm_add_course_button')));
      await tester.pumpAndSettle();

      expect(find.text('Programmation Asynchrone en Dart'), findsOneWidget);
      expect(find.widgetWithText(LabelChip, 'Dart'), findsOneWidget);
      expect(find.widgetWithText(LabelChip, 'Flutter'), findsOneWidget);
      expect(find.widgetWithText(LabelChip, 'Mobile'), findsOneWidget);
      expect(find.widgetWithText(LabelChip, 'Async'), findsNothing);

      // Labels filter button is now enabled.
      final enabledButton = tester.widget<OutlinedButton>(
        find.byKey(const Key('labels_filter_button')),
      );
      expect(enabledButton.onPressed, isNotNull);

      // Verify local persistence in CoursesRepository.
      final storedProjects = await repository.loadProjects();
      expect(storedProjects, hasLength(1));
      expect(storedProjects.first.courses, hasLength(1));
      expect(
        storedProjects.first.courses.first.labels,
        equals(<String>['Dart', 'Flutter', 'Mobile']),
      );
    });

    testWidgets(
      'edits an existing course title and labels and persists the changes',
      (tester) async {
        final project = await repository.createProject(
          'Air France',
          initialCourses: const <Course>[dartCourse],
        );

        await tester.pumpWidget(
          _buildTestApp(project: project, repository: repository),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(Key('edit_course_${dartCourse.id}')));
        await tester.pumpAndSettle();
        expect(find.text('Modifier le cours'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('edit_course_title_field')),
          'Dart Async Avancé',
        );
        await tester.tap(find.widgetWithText(FilterChip, 'Async'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('new_label_field')),
          'Architecture',
        );
        await tester.tap(find.byKey(const Key('add_label_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('confirm_edit_course_button')));
        await tester.pumpAndSettle();

        expect(find.text('Dart Async Avancé'), findsOneWidget);
        expect(find.widgetWithText(LabelChip, 'Architecture'), findsOneWidget);
        expect(find.widgetWithText(LabelChip, 'Dart'), findsOneWidget);
        expect(find.widgetWithText(LabelChip, 'Async'), findsNothing);

        final storedProjects = await repository.loadProjects();
        expect(
          storedProjects.first.courses.first.title,
          equals('Dart Async Avancé'),
        );
        expect(
          storedProjects.first.courses.first.labels,
          equals(<String>['Architecture', 'Dart']),
        );
      },
    );

    testWidgets(
      'renders cleanly without overflow on a small 320px screen with long text',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        const longCourse = Course(
          id: 'c-long',
          title:
              'Architecture Microservices Haute Disponibilité avec Spring Boot',
          labels: <String>[
            'Java',
            'Spring',
            'Microservices',
            'ArchitectureCloud',
          ],
          assetPath: 'assets/courses/spring_boot_rest.md',
        );
        final project = await repository.createProject(
          'Air France — Architecture Cloud',
          initialCourses: const <Course>[longCourse, dartCourse],
        );

        await tester.pumpWidget(
          _buildTestApp(project: project, repository: repository),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(longCourse.title), findsOneWidget);
        expect(find.byType(LabelChip), findsNWidgets(6));
      },
    );

    testWidgets('meets accessibility guidelines on ProjectDetailScreen', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        final project = await repository.createProject(
          'Air France',
          initialCourses: const <Course>[dartCourse, springCourse, sqlCourse],
        );

        await tester.pumpWidget(
          _buildTestApp(project: project, repository: repository),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        semanticsHandle.dispose();
      }
    });
  });

  group('LabelChip', () {
    testWidgets('meets accessibility guidelines when interactive', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      var tapped = false;
      try {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
            ),
            home: Scaffold(
              body: Center(
                child: LabelChip(
                  label: 'Flutter',
                  selected: true,
                  onTap: () => tapped = true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(find.byType(LabelChip));
        await tester.pumpAndSettle();
        expect(tapped, isTrue);
      } finally {
        semanticsHandle.dispose();
      }
    });
  });

  group('LabelSelector', () {
    testWidgets('meets accessibility guidelines', (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
            ),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: LabelSelector(
                  availableLabels: const <String>['Dart', 'Flutter', 'Java'],
                  selectedLabels: const <String>{'Dart'},
                  onChanged: (_) {},
                ),
              ),
            ),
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
    });
  });
}
