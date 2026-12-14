import 'package:flutter/foundation.dart';

/// Represents a Markdown asset parsed into optional frontmatter metadata and
/// a clean Markdown [body] ready for display.
@immutable
class ParsedMarkdownAsset {
  /// Creates a [ParsedMarkdownAsset].
  const ParsedMarkdownAsset({
    required this.assetPath,
    this.title,
    required this.labels,
    required this.body,
  });

  /// The Flutter asset path of the source `.md` file.
  final String assetPath;

  /// The resolved display title extracted from frontmatter, the first `#`
  /// heading, or the formatted file name.
  final String? title;

  /// The deduplicated list of labels extracted from YAML frontmatter.
  final List<String> labels;

  /// The Markdown content with any leading YAML frontmatter block removed.
  final String body;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ParsedMarkdownAsset &&
            other.assetPath == assetPath &&
            other.title == title &&
            listEquals(other.labels, labels) &&
            other.body == body);
  }

  @override
  int get hashCode =>
      Object.hash(assetPath, title, Object.hashAll(labels), body);

  @override
  String toString() {
    return 'ParsedMarkdownAsset(assetPath: $assetPath, title: $title, '
        'labels: $labels)';
  }
}

/// Parses optional YAML frontmatter (`--- ... ---`) from Markdown course files.
abstract final class MarkdownFrontmatterParser {
  /// Parses [rawContent] associated with [assetPath] into a
  /// [ParsedMarkdownAsset].
  ///
  /// When a valid leading YAML frontmatter block is present, extracts `title`
  /// and `labels` (supporting both inline `[A, B]` lists and YAML `- A` bullet
  /// lists) and strips the frontmatter block from [ParsedMarkdownAsset.body].
  ///
  /// When no frontmatter is present or `title` is omitted, falls back to the
  /// first top-level `# ` Markdown heading in the body, or to a formatted
  /// version of the file name (for example, `dart_async.md` -> `Dart Async`).
  static ParsedMarkdownAsset parse(String assetPath, String rawContent) {
    var normalized = rawContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (normalized.startsWith('\uFEFF')) {
      normalized = normalized.substring(1);
    }

    String? title;
    final labels = <String>[];
    var body = normalized;

    final lines = normalized.split('\n');
    if (lines.isNotEmpty && lines.first.trim() == '---') {
      final closingIndex = lines.indexWhere((line) => line.trim() == '---', 1);
      if (closingIndex != -1) {
        final frontmatterLines = lines.sublist(1, closingIndex);
        body = lines.sublist(closingIndex + 1).join('\n').trimLeft();
        final extracted = _parseFrontmatterLines(frontmatterLines);
        title = extracted.title;
        labels.addAll(extracted.labels);
      }
    }

    final resolvedTitle =
        title ??
        _extractFirstMarkdownHeading(body) ??
        _formatFileNameAsTitle(assetPath);

    return ParsedMarkdownAsset(
      assetPath: assetPath,
      title: resolvedTitle,
      labels: List<String>.unmodifiable(labels),
      body: body,
    );
  }

  static ({String? title, List<String> labels}) _parseFrontmatterLines(
    List<String> lines,
  ) {
    String? title;
    final labels = <String>[];
    final seenLabels = <String>{};
    var readingBulletLabels = false;

    void addLabel(String rawLabel) {
      final cleaned = _stripSurroundingQuotes(rawLabel.trim()).trim();
      if (cleaned.isNotEmpty && seenLabels.add(cleaned)) {
        labels.add(cleaned);
      }
    }

    for (final rawLine in lines) {
      final trimmed = rawLine.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) {
        continue;
      }

      if (readingBulletLabels) {
        if (trimmed.startsWith('-')) {
          final item = trimmed.substring(1).trim();
          addLabel(item);
          continue;
        }
        readingBulletLabels = false;
      }

      final colonIndex = trimmed.indexOf(':');
      if (colonIndex == -1) {
        continue;
      }

      final key = trimmed.substring(0, colonIndex).trim().toLowerCase();
      final value = trimmed.substring(colonIndex + 1).trim();

      if (key == 'title') {
        final cleanedTitle = _stripSurroundingQuotes(value).trim();
        if (cleanedTitle.isNotEmpty) {
          title = cleanedTitle;
        }
      } else if (key == 'labels') {
        if (value.isEmpty) {
          readingBulletLabels = true;
        } else if (value.startsWith('[') && value.endsWith(']')) {
          final inner = value.substring(1, value.length - 1);
          for (final entry in inner.split(',')) {
            addLabel(entry);
          }
        } else {
          for (final entry in value.split(',')) {
            addLabel(entry);
          }
        }
      }
    }

    return (title: title, labels: labels);
  }

  static String _stripSurroundingQuotes(String value) {
    if (value.length >= 2) {
      final first = value[0];
      final last = value[value.length - 1];
      if ((first == '"' && last == '"') || (first == "'" && last == "'")) {
        return value.substring(1, value.length - 1);
      }
    }
    return value;
  }

  static String? _extractFirstMarkdownHeading(String markdownBody) {
    var insideFencedCode = false;
    for (final rawLine in markdownBody.split('\n')) {
      final trimmed = rawLine.trim();
      if (trimmed.startsWith('```') || trimmed.startsWith('~~~')) {
        insideFencedCode = !insideFencedCode;
        continue;
      }
      if (insideFencedCode) {
        continue;
      }
      if (trimmed.startsWith('# ')) {
        final heading = trimmed.substring(2).trim();
        if (heading.isNotEmpty) {
          return heading;
        }
      }
    }
    return null;
  }

  static String? _formatFileNameAsTitle(String assetPath) {
    final segments = assetPath.split('/');
    final fileName = segments.isNotEmpty ? segments.last.trim() : '';
    if (fileName.isEmpty) {
      return null;
    }

    final withoutExtension = fileName.replaceFirst(
      RegExp(r'\.md$', caseSensitive: false),
      '',
    );
    final words = withoutExtension
        .split(RegExp(r'[_\-\s]+'))
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .toList();

    return words.isEmpty ? null : words.join(' ');
  }
}
