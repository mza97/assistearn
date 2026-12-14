import 'dart:convert';

import 'package:assistearn/data/courses_repository.dart';
import 'package:assistearn/models/course.dart';
import 'package:assistearn/models/project.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Course', () {
    const sampleCourse = Course(
      id: 'course-1',
      title: 'Programmation Asynchrone',
      labels: <String>['Dart', 'Async', 'Flutter'],
      assetPath: 'assets/courses/dart_async.md',
    );

    test('serializes to JSON and deserializes back identically', () {
      final json = sampleCourse.toJson();
      final decoded = Course.fromJson(json);

      expect(decoded, equals(sampleCourse));
      expect(decoded.hashCode, equals(sampleCourse.hashCode));
    });

    test('copyWith overrides only provided fields', () {
      final updated = sampleCourse.copyWith(
        title: 'Async Avancé',
        labels: <String>['Dart'],
      );

      expect(updated.id, equals(sampleCourse.id));
      expect(updated.title, equals('Async Avancé'));
      expect(updated.labels, equals(<String>['Dart']));
      expect(updated.assetPath, equals(sampleCourse.assetPath));
    });

    test('fromJson throws FormatException on invalid payload', () {
      expect(
        () => Course.fromJson(<String, dynamic>{'id': '1'}),
        throwsFormatException,
      );
      expect(
        () => Course.fromJson(<String, dynamic>{
          'id': '1',
          'title': 'Bad labels',
          'labels': <dynamic>['Dart', 42],
          'assetPath': 'assets/courses/sample_dart.md',
        }),
        throwsFormatException,
      );
    });
  });

  group('Project', () {
    const courseA = Course(
      id: 'c1',
      title: 'Async Dart',
      labels: <String>['Flutter', 'Dart', 'Async'],
      assetPath: 'assets/courses/dart_async.md',
    );
    const courseB = Course(
      id: 'c2',
      title: 'Spring Boot REST',
      labels: <String>['Spring', 'Java', 'Dart', '  '],
      assetPath: 'assets/courses/spring_boot_rest.md',
    );
    const sampleProject = Project(
      id: 'proj-1',
      name: 'Air France',
      courses: <Course>[courseA, courseB],
    );

    test('serializes to JSON and deserializes back with nested courses', () {
      final encoded = jsonEncode(sampleProject.toJson());
      final decodedMap = jsonDecode(encoded) as Map<String, dynamic>;
      final restored = Project.fromJson(decodedMap);

      expect(restored, equals(sampleProject));
      expect(restored.hashCode, equals(sampleProject.hashCode));
      expect(restored.courses, hasLength(2));
    });

    test('availableLabels returns sorted unique non-blank labels', () {
      expect(
        sampleProject.availableLabels.toList(),
        equals(<String>['Async', 'Dart', 'Flutter', 'Java', 'Spring']),
      );
      expect(
        () => sampleProject.availableLabels.add('SQL'),
        throwsUnsupportedError,
      );
    });

    test('availableLabels returns empty set when project has no courses', () {
      const emptyProject = Project(id: 'empty', name: 'Empty');
      expect(emptyProject.availableLabels, isEmpty);
    });

    test('fromJson throws FormatException on malformed payload', () {
      expect(
        () => Project.fromJson(<String, dynamic>{'id': 'p1', 'name': 'Test'}),
        throwsFormatException,
      );
      expect(
        () => Project.fromJson(<String, dynamic>{
          'id': 'p1',
          'name': 'Test',
          'courses': <dynamic>['not-a-map'],
        }),
        throwsFormatException,
      );
    });
  });

  group('CoursesRepository', () {
    late CoursesRepository repository;
    var generatedIdCounter = 0;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      generatedIdCounter = 0;
      repository = CoursesRepository(
        preferences: prefs,
        idGenerator: () => 'id-${++generatedIdCounter}',
      );
    });

    test('loadProjects returns empty list on first launch', () async {
      final projects = await repository.loadProjects();
      expect(projects, isEmpty);
    });

    test(
      'createProject, addCourseToProject and deleteProject persist cleanly',
      () async {
        final created = await repository.createProject('  Air France  ');
        expect(created.id, equals('id-1'));
        expect(created.name, equals('Air France'));
        expect(created.courses, isEmpty);

        final customCourse = repository.createCourse(
          title: '  API REST Spring  ',
          labels: <String>['Java', 'Spring', 'Java', ' '],
          assetPath: 'assets/courses/spring_boot_rest.md',
        );
        expect(customCourse.id, equals('id-2'));
        expect(customCourse.title, equals('API REST Spring'));
        expect(customCourse.labels, equals(<String>['Java', 'Spring']));

        final updated = await repository.addCourseToProject(
          created.id,
          customCourse,
        );
        expect(updated.courses, equals(<Course>[customCourse]));

        final reloaded = await repository.loadProjects();
        expect(reloaded, equals(<Project>[updated]));

        await repository.deleteProject(created.id);
        expect(await repository.loadProjects(), isEmpty);
      },
    );

    test('createProject rejects blank project name', () async {
      expect(() => repository.createProject('   '), throwsArgumentError);
    });

    test('createCourse rejects blank title or invalid asset path', () {
      expect(
        () => repository.createCourse(
          title: '  ',
          labels: const <String>['Dart'],
          assetPath: 'assets/courses/dart_async.md',
        ),
        throwsArgumentError,
      );
      expect(
        () => repository.createCourse(
          title: 'Bad Path',
          labels: const <String>['Dart'],
          assetPath: 'assets/courses/../secret.md',
        ),
        throwsArgumentError,
      );
      expect(
        () => repository.createCourse(
          title: 'Wrong Folder',
          labels: const <String>['Dart'],
          assetPath: 'assets/images/logo.png',
        ),
        throwsArgumentError,
      );
    });

    test(
      'addCourseToProject throws ProjectNotFoundException for unknown id',
      () async {
        final catalogCourse = repository.getAvailableAssetCourses().first;
        expect(
          () => repository.addCourseToProject('unknown-id', catalogCourse),
          throwsA(isA<ProjectNotFoundException>()),
        );
      },
    );

    test(
      'saveLocaleCode and loadSavedLocaleCode persist supported locales',
      () async {
        expect(await repository.loadSavedLocaleCode(), isNull);

        await repository.saveLocaleCode('en');
        expect(await repository.loadSavedLocaleCode(), equals('en'));

        await repository.saveLocaleCode('FR');
        expect(await repository.loadSavedLocaleCode(), equals('fr'));

        expect(() => repository.saveLocaleCode('de'), throwsArgumentError);
      },
    );

    test(
      'loadCourseMarkdown returns content and throws cleanly when missing',
      () async {
        final fakeBundle = _FakeAssetBundle(<String, String>{
          'assets/courses/custom.md': '# Custom\n```dart\nvoid main() {}\n```',
        });
        final repoWithFakeAssets = CoursesRepository(assetBundle: fakeBundle);

        final content = await repoWithFakeAssets.loadCourseMarkdown(
          'assets/courses/custom.md',
        );
        expect(content, contains('# Custom'));

        expect(
          () => repoWithFakeAssets.loadCourseMarkdown(
            'assets/courses/missing.md',
          ),
          throwsA(isA<CourseAssetNotFoundException>()),
        );
        expect(
          () => repoWithFakeAssets.loadCourseMarkdown('   '),
          throwsA(isA<CourseAssetNotFoundException>()),
        );
      },
    );

    test(
      'bundled catalog courses exist in assets/courses with code blocks',
      () async {
        final catalog = repository.getAvailableAssetCourses();
        expect(catalog.length, greaterThanOrEqualTo(4));

        for (final course in catalog) {
          final markdown = await repository.loadCourseMarkdown(
            course.assetPath,
          );
          expect(markdown, contains('# '));
          expect(markdown, contains('```'));
        }
      },
    );
  });
}
