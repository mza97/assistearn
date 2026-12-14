import 'package:assistearn/utils/markdown_frontmatter_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarkdownFrontmatterParser', () {
    test('parses title, inline [A, B] labels, and clean body', () {
      const raw = '''
---
title: "Programmation Asynchrone en Dart"
labels: [Dart, Async, "Flutter", Dart, ]
---

# Programmation Asynchrone en Dart

Contenu du cours.
''';

      final parsed = MarkdownFrontmatterParser.parse(
        'assets/courses/dart_async.md',
        raw,
      );

      expect(parsed.assetPath, equals('assets/courses/dart_async.md'));
      expect(parsed.title, equals('Programmation Asynchrone en Dart'));
      expect(parsed.labels, equals(<String>['Dart', 'Async', 'Flutter']));
      expect(parsed.body, startsWith('# Programmation Asynchrone en Dart'));
      expect(parsed.body, isNot(contains('---')));
      expect(parsed.body, isNot(contains('labels:')));
    });

    test('parses YAML bullet list labels (- A) and CRLF line endings', () {
      const raw =
          '---\r\n'
          "title: 'API REST avec Spring Boot'\r\n"
          'labels:\r\n'
          '  - Java\r\n'
          '  - Spring Boot\r\n'
          '  - Backend\r\n'
          '  - \r\n'
          '---\r\n'
          '\r\n'
          '# Spring Boot\r\n'
          'Corps du document.\r\n';

      final parsed = MarkdownFrontmatterParser.parse(
        'assets/courses/spring_boot_rest.md',
        raw,
      );

      expect(parsed.title, equals('API REST avec Spring Boot'));
      expect(parsed.labels, equals(<String>['Java', 'Spring Boot', 'Backend']));
      expect(parsed.body, equals('# Spring Boot\nCorps du document.\n'));
    });

    test('handles closing --- at end of file without trailing newline', () {
      const raw = '---\ntitle: Vide\nlabels: [Test]\n---';

      final parsed = MarkdownFrontmatterParser.parse(
        'assets/courses/empty.md',
        raw,
      );

      expect(parsed.title, equals('Vide'));
      expect(parsed.labels, equals(<String>['Test']));
      expect(parsed.body, isEmpty);
    });

    test(
      'falls back to first H1 heading and empty labels without frontmatter',
      () {
        const raw = '''
```bash
# Not a markdown heading
echo "hello"
```

# Les Jointures SQL

Contenu SQL.
''';

        final parsed = MarkdownFrontmatterParser.parse(
          'assets/courses/sql_joins.md',
          raw,
        );

        expect(parsed.title, equals('Les Jointures SQL'));
        expect(parsed.labels, isEmpty);
        expect(parsed.body, equals(raw));
      },
    );

    test(
      'falls back to formatted file name when no frontmatter or H1 exists',
      () {
        const raw = 'Simple paragraphe sans titre principal.';

        final parsed = MarkdownFrontmatterParser.parse(
          'assets/courses/dart_async.md',
          raw,
        );

        expect(parsed.title, equals('Dart Async'));
        expect(parsed.labels, isEmpty);
        expect(parsed.body, equals(raw));
      },
    );

    test(
      'does not strip content when leading --- has no closing delimiter',
      () {
        const raw = '---\n# Titre après séparateur\nTexte.';

        final parsed = MarkdownFrontmatterParser.parse(
          'assets/courses/separator.md',
          raw,
        );

        expect(parsed.title, equals('Titre après séparateur'));
        expect(parsed.labels, isEmpty);
        expect(parsed.body, equals(raw));
      },
    );
  });
}
