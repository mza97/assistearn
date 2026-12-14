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

class _FakeAssetManifest implements AssetManifest {
  _FakeAssetManifest(this._assets);

  final List<String> _assets;

  @override
  List<String> listAssets() => _assets;

  @override
  List<AssetMetadata>? getAssetVariants(String key) => null;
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

    test('createProject, addCourseToProject, updateCourseInProject, '
        'removeCourseFromProject, and deleteProject persist cleanly', () async {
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

      final withCourse = await repository.addCourseToProject(
        created.id,
        customCourse,
      );
      expect(withCourse.courses, equals(<Course>[customCourse]));

      final editedCourse = customCourse.copyWith(
        title: '  Spring Boot Avancé  ',
        labels: <String>['Java', 'Backend'],
      );
      final updatedProject = await repository.updateCourseInProject(
        created.id,
        editedCourse,
      );
      expect(updatedProject.courses, hasLength(1));
      expect(updatedProject.courses.first.title, equals('Spring Boot Avancé'));
      expect(
        updatedProject.courses.first.labels,
        equals(<String>['Java', 'Backend']),
      );

      final reloaded = await repository.loadProjects();
      expect(reloaded, equals(<Project>[updatedProject]));

      final afterRemoval = await repository.removeCourseFromProject(
        created.id,
        customCourse.id,
      );
      expect(afterRemoval.courses, isEmpty);

      await repository.deleteProject(created.id);
      expect(await repository.loadProjects(), isEmpty);
    });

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

    test('throws typed exceptions for missing projects or courses', () async {
      const sampleCourse = Course(
        id: 'c-1',
        title: 'Dart',
        labels: <String>['Dart'],
        assetPath: 'assets/courses/sample_dart.md',
      );
      expect(
        () => repository.addCourseToProject('unknown-id', sampleCourse),
        throwsA(isA<ProjectNotFoundException>()),
      );
      expect(
        () => repository.updateCourseInProject('unknown-id', sampleCourse),
        throwsA(isA<ProjectNotFoundException>()),
      );
      expect(
        () => repository.removeCourseFromProject('unknown-id', 'c-1'),
        throwsA(isA<ProjectNotFoundException>()),
      );

      final project = await repository.createProject('Air France');
      expect(
        () => repository.updateCourseInProject(project.id, sampleCourse),
        throwsA(isA<CourseNotFoundException>()),
      );
    });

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
      'loadCourseMarkdown strips frontmatter and throws cleanly when missing',
      () async {
        final fakeBundle = _FakeAssetBundle(<String, String>{
          'assets/courses/custom.md': '---\ntitle: Custom Course\nlabels: [Dart]\n---\n\n# Custom\n```dart\nvoid main() {}\n```',
        });
        final repoWithFakeAssets = CoursesRepository(assetBundle: fakeBundle);

        final content = await repoWithFakeAssets.loadCourseMarkdown(
          'assets/courses/custom.md',
        );
        expect(content, startsWith('# Custom'));
        expect(content, isNot(contains('title: Custom Course')));
        expect(content, isNot(contains('---')));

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
      'discoverAssetCourses filters assets/courses/*.md dynamically',
      () async {
        final fakeBundle = _FakeAssetBundle(<String, String>{
          'assets/courses/z_course.md':
              '---\ntitle: Z Course\nlabels: [Z]\n---\n# Z',
          'assets/courses/a_course.md':
              '---\ntitle: A Course\nlabels: [A, B]\n---\n# A',
        });
        final repo = CoursesRepository(
          assetBundle: fakeBundle,
          assetManifestLoader: (_) async => _FakeAssetManifest(<String>[
            'assets/images/logo.png',
            'assets/courses/z_course.md',
            'assets/courses/notes.txt',
            'assets/courses/a_course.md',
          ]),
        );

        final discovered = await repo.discoverAssetCourses();
        expect(discovered, hasLength(2));
        expect(discovered[0].assetPath, equals('assets/courses/a_course.md'));
        expect(discovered[0].title, equals('A Course'));
        expect(discovered[0].labels, equals(<String>['A', 'B']));
        expect(discovered[1].assetPath, equals('assets/courses/z_course.md'));
        expect(discovered[1].title, equals('Z Course'));
      },
    );

    test(
      'discovers all bundled courses from real AssetManifest with frontmatter',
      () async {
        final discovered = await repository.discoverAssetCourses();
        expect(discovered.length, greaterThanOrEqualTo(4));

        for (final asset in discovered) {
          expect(asset.title, isNotNull);
          expect(asset.title, isNotEmpty);
          expect(asset.labels, isNotEmpty);
          expect(asset.body, contains('# '));
          expect(asset.body, contains('```'));
          expect(asset.body, isNot(startsWith('---')));

          final loadedBody = await repository.loadCourseMarkdown(
            asset.assetPath,
          );
          expect(loadedBody, equals(asset.body));
        }
      },
    );
  });
}
