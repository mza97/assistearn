import 'package:flutter/foundation.dart';

/// A Markdown programming course attached to a project.
@immutable
class Course {
  /// Creates an immutable [Course].
  const Course({
    required this.id,
    required this.title,
    this.labels = const <String>[],
    required this.assetPath,
  });

  /// Creates a [Course] from a decoded JSON [json] map.
  ///
  /// Throws a [FormatException] if required fields are missing or have invalid
  /// types.
  factory Course.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': final String id,
        'title': final String title,
        'labels': final List<dynamic> rawLabels,
        'assetPath': final String assetPath,
      } =>
        Course(
          id: id,
          title: title,
          labels: List<String>.unmodifiable(_parseLabels(rawLabels)),
          assetPath: assetPath,
        ),
      _ => throw FormatException('Invalid Course JSON payload: $json'),
    };
  }

  /// The unique identifier of this course.
  final String id;

  /// The display title of this course.
  final String title;

  /// The classification labels associated with this course.
  final List<String> labels;

  /// The Flutter asset path pointing to the course Markdown file.
  final String assetPath;

  /// Serializes this course into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'labels': List<String>.from(labels),
      'assetPath': assetPath,
    };
  }

  /// Returns a copy of this course with the provided fields replaced.
  Course copyWith({
    String? id,
    String? title,
    List<String>? labels,
    String? assetPath,
  }) {
    return Course(
      id: id ?? this.id,
      title: title ?? this.title,
      labels: labels != null ? List<String>.unmodifiable(labels) : this.labels,
      assetPath: assetPath ?? this.assetPath,
    );
  }

  static List<String> _parseLabels(List<dynamic> rawLabels) {
    final labels = <String>[];
    for (final rawLabel in rawLabels) {
      if (rawLabel is! String) {
        throw FormatException(
          'Expected String label, got ${rawLabel.runtimeType}: $rawLabel',
        );
      }
      labels.add(rawLabel);
    }
    return labels;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Course &&
            other.id == id &&
            other.title == title &&
            listEquals(other.labels, labels) &&
            other.assetPath == assetPath);
  }

  @override
  int get hashCode => Object.hash(id, title, Object.hashAll(labels), assetPath);

  @override
  String toString() {
    return 'Course(id: $id, title: $title, labels: $labels, assetPath: $assetPath)';
  }
}
