import 'dart:convert';

import 'package:assistearn/data/courses_repository.dart';
import 'package:assistearn/l10n/app_localizations.dart';
import 'package:assistearn/models/course.dart';
import 'package:assistearn/screens/course_reader_screen.dart';
import 'package:assistearn/widgets/label_chip.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this._assets);

  final Map<String, String> _assets;

  @override
  Future<ByteData> load(String key) async {
    final content = _assets[key];
    if (content == null) {
      throw FlutterError('Unable to load asset: "$key".');
    }
    final bytes = Uint8List.fromList(utf8.encode(content));
    return ByteData.sublistView(bytes);
  }
}

Widget _buildReaderApp({
  required Course course,
  required CoursesRepository repository,
  Locale locale = const Locale('fr'),
  Brightness brightness = Brightness.light,
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: brightness,
      ),
    ),
    home: CourseReaderScreen(course: course, repository: repository),
  );
}

void main() {
  const sampleMarkdown = '''
# Guide Dart Async

Utilisez `Future<String>` pour les opérations **asynchrones**.

> Toujours gérer les exceptions avec `try / catch`.

- Point 1
- Point 2

| Concept | Usage |
| --- | --- |
| Future | Valeur unique |
| Stream | Flux continu |

```dart
Future<String> fetchGreeting(String userName) async {
  return 'Bonjour \$userName depuis Assistearn — ligne volontairement tres longue pour tester le defilement horizontal sur mobile !';
}
```
''';

  const expectedCode =
      "Future<String> fetchGreeting(String userName) async {\n"
      "  return 'Bonjour \$userName depuis Assistearn — ligne volontairement tres longue pour tester le defilement horizontal sur mobile !';\n"
      '}';

  const sampleCourse = Course(
    id: 'course-async',
    title: 'Programmation Asynchrone',
    labels: <String>['Dart', 'Async', 'Flutter'],
    assetPath: 'assets/courses/test_async.md',
  );

  group('CourseReaderScreen', () {
    testWidgets('renders Markdown content, course labels, syntax-highlighted code block, '
        'and copies code to clipboard', (tester) async {
      String? copiedClipboardText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              final args = call.arguments as Map<Object?, Object?>;
              copiedClipboardText = args['text'] as String?;
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final repository = CoursesRepository(
        assetBundle: _FakeAssetBundle(<String, String>{
          sampleCourse.assetPath: sampleMarkdown,
        }),
      );

      await tester.pumpWidget(
        _buildReaderApp(course: sampleCourse, repository: repository),
      );
      await tester.pumpAndSettle();

      // Title and course labels are rendered.
      expect(find.text(sampleCourse.title), findsOneWidget);
      expect(find.widgetWithText(LabelChip, 'Dart'), findsOneWidget);
      expect(find.widgetWithText(LabelChip, 'Async'), findsOneWidget);
      expect(find.widgetWithText(LabelChip, 'Flutter'), findsOneWidget);

      // Markdown elements (heading, table cell, language badge, HighlightView).
      expect(find.text('Guide Dart Async', findRichText: true), findsOneWidget);
      expect(find.text('Valeur unique', findRichText: true), findsOneWidget);
      expect(find.text('DART'), findsOneWidget);
      expect(find.byType(HighlightView), findsOneWidget);

      // Only the fenced block (not inline code) renders a copy button.
      expect(find.byKey(const Key('copy_code_button')), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);

      // Tap Copy -> copies exact code, shows localized SnackBar, switches icon.
      await tester.tap(find.byKey(const Key('copy_code_button')));
      await tester.pump();

      expect(copiedClipboardText, equals(expectedCode));
      expect(find.text('Code copié dans le presse-papiers'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // After 2 seconds, icon resets back to copy.
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    });

    testWidgets('adjusts reading font size dynamically via A- and A+ buttons', (
      tester,
    ) async {
      final repository = CoursesRepository(
        assetBundle: _FakeAssetBundle(<String, String>{
          sampleCourse.assetPath: sampleMarkdown,
        }),
      );

      await tester.pumpWidget(
        _buildReaderApp(course: sampleCourse, repository: repository),
      );
      await tester.pumpAndSettle();

      double currentCodeFontSize() => tester
          .widget<HighlightView>(find.byType(HighlightView))
          .textStyle!
          .fontSize!;

      final initialSize = currentCodeFontSize();

      await tester.tap(find.byKey(const Key('increase_font_button')));
      await tester.pumpAndSettle();
      final increasedSize = currentCodeFontSize();
      expect(increasedSize, greaterThan(initialSize));

      await tester.tap(find.byKey(const Key('decrease_font_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('decrease_font_button')));
      await tester.pumpAndSettle();
      final decreasedSize = currentCodeFontSize();
      expect(decreasedSize, lessThan(initialSize));

      // Clamp lower bound (0.85) disables A-.
      for (var i = 0; i < 4; i++) {
        final button = tester.widget<IconButton>(
          find.byKey(const Key('decrease_font_button')),
        );
        if (button.onPressed != null) {
          await tester.tap(find.byKey(const Key('decrease_font_button')));
          await tester.pumpAndSettle();
        }
      }
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('decrease_font_button')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('displays localized error message when asset fails to load', (
      tester,
    ) async {
      final repository = CoursesRepository(
        assetBundle: _FakeAssetBundle(const <String, String>{}),
      );

      await tester.pumpWidget(
        _buildReaderApp(course: sampleCourse, repository: repository),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Impossible de charger le contenu du cours.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'loads bundled course asset cleanly without overflow on 320px dark screen',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final repository = CoursesRepository();
        const bundledCourse = Course(
          id: 'bundled-dart-async',
          title: 'Programmation Asynchrone en Dart',
          labels: <String>['Dart', 'Async', 'Flutter'],
          assetPath: 'assets/courses/dart_async.md',
        );

        await tester.pumpWidget(
          _buildReaderApp(
            course: bundledCourse,
            repository: repository,
            brightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(HighlightView), findsNWidgets(2));
        expect(find.byKey(const Key('copy_code_button')), findsNWidgets(2));
        expect(find.textContaining('labels: [Dart'), findsNothing);
        expect(find.textContaining('title: Programmation'), findsNothing);
      },
    );

    testWidgets('meets accessibility guidelines in light and dark modes', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        final repository = CoursesRepository(
          assetBundle: _FakeAssetBundle(<String, String>{
            sampleCourse.assetPath: sampleMarkdown,
          }),
        );

        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            _buildReaderApp(
              course: sampleCourse,
              repository: repository,
              brightness: brightness,
            ),
          );
          await tester.pumpAndSettle();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      } finally {
        semanticsHandle.dispose();
      }
    });
  });
}
