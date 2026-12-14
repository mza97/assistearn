import 'package:flutter/foundation.dart';

import 'course.dart';

/// A user-created folder grouping related [Course] entries.
@immutable
class Project {
  /// Creates an immutable [Project].
  const Project({
    required this.id,
    required this.name,
    this.courses = const <Course>[],
  });

  /// Creates a [Project] from a decoded JSON [json] map.
  ///
  /// Throws a [FormatException] if required fields are missing or have invalid
  /// types.
  factory Project.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': final String id,
        'name': final String name,
        'courses': final List<dynamic> rawCourses,
      } =>
        Project(
          id: id,
          name: name,
          courses: List<Course>.unmodifiable(_parseCourses(rawCourses)),
        ),
      _ => throw FormatException('Invalid Project JSON payload: $json'),
    };
  }

  /// The unique identifier of this project.
  final String id;

  /// The user-defined display name of this project.
  final String name;

  /// The courses associated with this project.
  final List<Course> courses;

  /// The sorted, deduplicated set of non-blank labels present in [courses].
  Set<String> get availableLabels {
    final sortedLabels =
        <String>{
          for (final course in courses)
            for (final label in course.labels)
              if (label.trim().isNotEmpty) label,
        }.toList()..sort((a, b) {
          final lowerComparison = a.toLowerCase().compareTo(b.toLowerCase());
          return lowerComparison != 0 ? lowerComparison : a.compareTo(b);
        });

    return Set<String>.unmodifiable(sortedLabels);
  }

  /// Serializes this project and its [courses] into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'courses': courses.map((course) => course.toJson()).toList(),
    };
  }

  /// Returns a copy of this project with the provided fields replaced.
  Project copyWith({String? id, String? name, List<Course>? courses}) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      courses: courses != null
          ? List<Course>.unmodifiable(courses)
          : this.courses,
    );
  }

  static List<Course> _parseCourses(List<dynamic> rawCourses) {
    final courses = <Course>[];
    for (final rawCourse in rawCourses) {
      if (rawCourse is! Map<String, dynamic>) {
        throw FormatException(
          'Expected Map<String, dynamic> for course, '
          'got ${rawCourse.runtimeType}: $rawCourse',
        );
      }
      courses.add(Course.fromJson(rawCourse));
    }
    return courses;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Project &&
            other.id == id &&
            other.name == name &&
            listEquals(other.courses, courses));
  }

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(courses));

  @override
  String toString() {
    return 'Project(id: $id, name: $name, courses: $courses)';
  }
}
