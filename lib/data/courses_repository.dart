import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/course.dart';
import '../models/project.dart';

/// Exception thrown when a Markdown course asset cannot be found or loaded.
class CourseAssetNotFoundException implements Exception {
  /// Creates a [CourseAssetNotFoundException] for the missing [assetPath].
  const CourseAssetNotFoundException(this.assetPath, {this.cause});

  /// The asset path that could not be loaded.
  final String assetPath;

  /// The underlying error thrown by the asset loader, if any.
  final Object? cause;

  @override
  String toString() {
    final suffix = cause != null ? ' ($cause)' : '';
    return 'CourseAssetNotFoundException: Unable to load "$assetPath"$suffix';
  }
}

/// Exception thrown when an operation targets a project that does not exist.
class ProjectNotFoundException implements Exception {
  /// Creates a [ProjectNotFoundException] for the missing [projectId].
  const ProjectNotFoundException(this.projectId);

  /// The identifier of the project that could not be found.
  final String projectId;

  @override
  String toString() {
    return 'ProjectNotFoundException: No project found with id "$projectId".';
  }
}

/// Manages local persistence of [Project] entries, locale preferences, and
/// embedded Markdown course assets.
class CoursesRepository {
  /// Creates a [CoursesRepository].
  ///
  /// Optional [preferences], [assetBundle], and [idGenerator] parameters can
  /// be injected to simplify dependency injection and unit testing.
  CoursesRepository({
    this._preferences,
    AssetBundle? assetBundle,
    String Function()? idGenerator,
  }) : _assetBundle = assetBundle ?? rootBundle,
       _idGenerator = idGenerator ?? _defaultIdGenerator;

  /// The `SharedPreferences` key storing the serialized list of projects.
  static const String projectsStorageKey = 'assistearn_projects_v1';

  /// The `SharedPreferences` key storing the active UI language code.
  static const String localeStorageKey = 'assistearn_locale';

  /// The supported UI locale language codes.
  static const Set<String> supportedLocaleCodes = <String>{'fr', 'en'};

  static const List<Course> _bundledCourses = <Course>[
    Course(
      id: 'asset_sample_dart',
      title: 'Introduction à Dart',
      labels: <String>['Dart', 'Bases'],
      assetPath: 'assets/courses/sample_dart.md',
    ),
    Course(
      id: 'asset_dart_async',
      title: 'Programmation Asynchrone en Dart',
      labels: <String>['Dart', 'Async', 'Flutter'],
      assetPath: 'assets/courses/dart_async.md',
    ),
    Course(
      id: 'asset_spring_boot_rest',
      title: 'API REST avec Java et Spring Boot',
      labels: <String>['Java', 'Spring', 'REST'],
      assetPath: 'assets/courses/spring_boot_rest.md',
    ),
    Course(
      id: 'asset_sql_joins',
      title: 'Les Jointures SQL',
      labels: <String>['SQL', 'Base de données'],
      assetPath: 'assets/courses/sql_joins.md',
    ),
  ];

  static int _lastGeneratedTimestamp = 0;

  SharedPreferences? _preferences;
  final AssetBundle _assetBundle;
  final String Function() _idGenerator;

  /// Returns the catalog of bundled Markdown courses with default metadata.
  List<Course> getAvailableAssetCourses() {
    return List<Course>.unmodifiable(_bundledCourses);
  }

  /// Creates a [Course] bound to an embedded Markdown [assetPath] with a
  /// custom [title] and [labels].
  ///
  /// Throws an [ArgumentError] if [title] is blank or if [assetPath] is not a
  /// valid `.md` path inside `assets/courses/`.
  Course createCourse({
    required String title,
    required List<String> labels,
    required String assetPath,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(
        title,
        'title',
        'Course title cannot be empty.',
      );
    }

    final trimmedAssetPath = assetPath.trim();
    if (!_isValidCourseAssetPath(trimmedAssetPath)) {
      throw ArgumentError.value(
        assetPath,
        'assetPath',
        'Course asset path must point to a .md file inside assets/courses/.',
      );
    }

    final cleanedLabels = <String>{
      for (final label in labels)
        if (label.trim().isNotEmpty) label.trim(),
    };

    return Course(
      id: _idGenerator(),
      title: trimmedTitle,
      labels: List<String>.unmodifiable(cleanedLabels),
      assetPath: trimmedAssetPath,
    );
  }

  /// Loads and deserializes all persisted projects from local storage.
  ///
  /// Returns an empty list if no projects have been saved yet. Throws a
  /// [FormatException] if the persisted JSON payload is malformed.
  Future<List<Project>> loadProjects() async {
    final prefs = await _getPreferences();
    final rawJson = prefs.getString(projectsStorageKey);
    if (rawJson == null || rawJson.trim().isEmpty) {
      return const <Project>[];
    }

    final Object? decoded = jsonDecode(rawJson);
    if (decoded is! List<dynamic>) {
      throw FormatException(
        'Expected JSON array for projects, got ${decoded.runtimeType}.',
      );
    }

    final projects = <Project>[];
    for (final rawProject in decoded) {
      if (rawProject is! Map<String, dynamic>) {
        throw FormatException(
          'Expected JSON object for project, got ${rawProject.runtimeType}.',
        );
      }
      projects.add(Project.fromJson(rawProject));
    }

    return List<Project>.unmodifiable(projects);
  }

  /// Serializes and persists the complete list of [projects] to local storage.
  Future<void> saveProjects(List<Project> projects) async {
    final prefs = await _getPreferences();
    final encoded = jsonEncode(
      projects.map((project) => project.toJson()).toList(),
    );
    await prefs.setString(projectsStorageKey, encoded);
  }

  /// Creates a new project with the given [name] and [initialCourses],
  /// persists it, and returns the created [Project].
  ///
  /// Throws an [ArgumentError] if [name] is blank.
  Future<Project> createProject(
    String name, {
    List<Course> initialCourses = const <Course>[],
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Project name cannot be empty.');
    }

    final existingProjects = await loadProjects();
    final project = Project(
      id: _idGenerator(),
      name: trimmedName,
      courses: List<Course>.unmodifiable(initialCourses),
    );

    await saveProjects(<Project>[...existingProjects, project]);
    return project;
  }

  /// Deletes the project matching [projectId] and updates local storage.
  Future<void> deleteProject(String projectId) async {
    final existingProjects = await loadProjects();
    final updatedProjects = existingProjects
        .where((project) => project.id != projectId)
        .toList();
    await saveProjects(updatedProjects);
  }

  /// Appends [course] to the project matching [projectId], persists the
  /// change, and returns the updated [Project].
  ///
  /// Throws a [ProjectNotFoundException] if no project exists with
  /// [projectId].
  Future<Project> addCourseToProject(String projectId, Course course) async {
    final existingProjects = await loadProjects();
    final index = existingProjects.indexWhere(
      (project) => project.id == projectId,
    );
    if (index == -1) {
      throw ProjectNotFoundException(projectId);
    }

    final targetProject = existingProjects[index];
    final updatedProject = targetProject.copyWith(
      courses: <Course>[...targetProject.courses, course],
    );

    final updatedProjects = List<Project>.of(existingProjects);
    updatedProjects[index] = updatedProject;
    await saveProjects(updatedProjects);
    return updatedProject;
  }

  /// Loads the raw Markdown content located at [assetPath].
  ///
  /// Throws a [CourseAssetNotFoundException] if [assetPath] is blank or cannot
  /// be loaded from the asset bundle.
  Future<String> loadCourseMarkdown(String assetPath) async {
    final trimmedPath = assetPath.trim();
    if (trimmedPath.isEmpty) {
      throw CourseAssetNotFoundException(assetPath);
    }

    try {
      return await _assetBundle.loadString(trimmedPath);
    } on FlutterError catch (error) {
      throw CourseAssetNotFoundException(trimmedPath, cause: error);
    }
  }

  /// Loads the persisted UI language code (`'fr'` or `'en'`), or `null` if
  /// none is saved or the saved value is unsupported.
  Future<String?> loadSavedLocaleCode() async {
    final prefs = await _getPreferences();
    final savedCode = prefs.getString(localeStorageKey);
    if (savedCode == null || !supportedLocaleCodes.contains(savedCode)) {
      return null;
    }
    return savedCode;
  }

  /// Persists the active UI [languageCode] (`'fr'` or `'en'`).
  ///
  /// Throws an [ArgumentError] if [languageCode] is not in
  /// [supportedLocaleCodes].
  Future<void> saveLocaleCode(String languageCode) async {
    final normalizedCode = languageCode.trim().toLowerCase();
    if (!supportedLocaleCodes.contains(normalizedCode)) {
      throw ArgumentError.value(
        languageCode,
        'languageCode',
        'Supported locale codes are: ${supportedLocaleCodes.join(', ')}.',
      );
    }

    final prefs = await _getPreferences();
    await prefs.setString(localeStorageKey, normalizedCode);
  }

  Future<SharedPreferences> _getPreferences() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  static bool _isValidCourseAssetPath(String assetPath) {
    final segments = assetPath.split('/');
    if (segments case ['assets', 'courses', ...final rest]
        when rest.isNotEmpty &&
            !rest.contains('') &&
            !rest.contains('..') &&
            rest.last.endsWith('.md') &&
            rest.last.length > 3) {
      return true;
    }
    return false;
  }

  static String _defaultIdGenerator() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final next = now > _lastGeneratedTimestamp
        ? now
        : _lastGeneratedTimestamp + 1;
    _lastGeneratedTimestamp = next;
    return next.toString();
  }
}
