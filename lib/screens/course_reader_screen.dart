import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:material_ui/material_ui.dart';

import '../data/courses_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/course.dart';
import '../widgets/code_block_builder.dart';
import '../widgets/label_chip.dart';

/// Displays an interpreted Markdown [Course] with syntax-highlighted code
/// blocks, course labels, and adjustable reading font size.
class CourseReaderScreen extends StatefulWidget {
  /// Creates a [CourseReaderScreen] for [course].
  const CourseReaderScreen({
    super.key,
    required this.course,
    required this.repository,
  });

  /// The course whose Markdown file is rendered.
  final Course course;

  /// The repository used to load the embedded Markdown asset.
  final CoursesRepository repository;

  @override
  State<CourseReaderScreen> createState() => _CourseReaderScreenState();
}

class _CourseReaderScreenState extends State<CourseReaderScreen> {
  static const double _minFontScale = 0.85;
  static const double _maxFontScale = 1.4;
  static const double _fontScaleStep = 0.1;
  static const double _maxContentWidth = 760;

  late final Future<String> _markdownFuture;
  double _fontScale = 1.0;

  @override
  void initState() {
    super.initState();
    _markdownFuture = widget.repository.loadCourseMarkdown(
      widget.course.assetPath,
    );
  }

  void _decreaseFontSize() {
    final nextScale = ((_fontScale - _fontScaleStep) * 100).round() / 100;
    setState(() {
      _fontScale = nextScale.clamp(_minFontScale, _maxFontScale);
    });
  }

  void _increaseFontSize() {
    final nextScale = ((_fontScale + _fontScaleStep) * 100).round() / 100;
    setState(() {
      _fontScale = nextScale.clamp(_minFontScale, _maxFontScale);
    });
  }

  TextStyle _scaledStyle(
    TextStyle? baseStyle,
    double defaultFontSize, {
    FontWeight? fontWeight,
    Color? color,
    String? fontFamily,
    Color? backgroundColor,
    double? height,
  }) {
    final resolvedSize = (baseStyle?.fontSize ?? defaultFontSize) * _fontScale;
    return (baseStyle ?? const TextStyle()).copyWith(
      fontSize: resolvedSize,
      fontWeight: fontWeight ?? baseStyle?.fontWeight,
      color: color ?? baseStyle?.color,
      fontFamily: fontFamily ?? baseStyle?.fontFamily,
      backgroundColor: backgroundColor ?? baseStyle?.backgroundColor,
      height: height ?? baseStyle?.height,
    );
  }

  MarkdownStyleSheet _buildStyleSheet(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final paragraphStyle = _scaledStyle(
      textTheme.bodyLarge,
      15.5,
      color: colorScheme.onSurface,
      height: 1.55,
    );

    return MarkdownStyleSheet(
      a: paragraphStyle.copyWith(
        color: colorScheme.primary,
        decoration: TextDecoration.underline,
      ),
      p: paragraphStyle,
      pPadding: const EdgeInsets.only(bottom: 4),
      code: _scaledStyle(
        textTheme.bodyMedium,
        13.5,
        fontFamily: 'monospace',
        color: colorScheme.onSurfaceVariant,
        backgroundColor: colorScheme.surfaceContainerHighest,
      ),
      h1: _scaledStyle(
        textTheme.headlineSmall,
        24,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
        height: 1.3,
      ),
      h1Padding: const EdgeInsets.only(top: 8, bottom: 8),
      h2: _scaledStyle(
        textTheme.titleLarge,
        20,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
        height: 1.35,
      ),
      h2Padding: const EdgeInsets.only(top: 16, bottom: 6),
      h3: _scaledStyle(
        textTheme.titleMedium,
        17.5,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
        height: 1.4,
      ),
      h3Padding: const EdgeInsets.only(top: 12, bottom: 4),
      h4: _scaledStyle(
        textTheme.titleSmall,
        16,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      h4Padding: const EdgeInsets.only(top: 10, bottom: 4),
      h5: _scaledStyle(
        textTheme.bodyLarge,
        15.5,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      h5Padding: const EdgeInsets.only(top: 8, bottom: 4),
      h6: _scaledStyle(
        textTheme.bodyMedium,
        14.5,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurfaceVariant,
      ),
      h6Padding: const EdgeInsets.only(top: 8, bottom: 4),
      em: const TextStyle(fontStyle: FontStyle.italic),
      strong: const TextStyle(fontWeight: FontWeight.bold),
      del: const TextStyle(decoration: TextDecoration.lineThrough),
      blockquote: paragraphStyle.copyWith(color: colorScheme.onSurfaceVariant),
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      blockquoteDecoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: colorScheme.primary, width: 4)),
      ),
      img: paragraphStyle,
      checkbox: paragraphStyle.copyWith(color: colorScheme.primary),
      blockSpacing: 12.0,
      listIndent: 24.0,
      listBullet: paragraphStyle,
      listBulletPadding: const EdgeInsets.only(right: 6),
      tableHead: _scaledStyle(
        textTheme.bodyMedium,
        14.5,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      tableBody: _scaledStyle(
        textTheme.bodyMedium,
        14.5,
        color: colorScheme.onSurface,
      ),
      tableHeadAlign: TextAlign.left,
      tablePadding: const EdgeInsets.symmetric(vertical: 4),
      tableBorder: TableBorder.all(color: colorScheme.outlineVariant),
      tableColumnWidth: const IntrinsicColumnWidth(),
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      tableCellsDecoration: const BoxDecoration(),
      codeblockPadding: EdgeInsets.zero,
      codeblockDecoration: const BoxDecoration(),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(width: 1, color: colorScheme.outlineVariant),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course.title, overflow: TextOverflow.ellipsis),
        actions: <Widget>[
          IconButton(
            key: const Key('decrease_font_button'),
            icon: const Icon(Icons.text_decrease),
            tooltip: l10n.decreaseFontSize,
            onPressed: _fontScale > _minFontScale ? _decreaseFontSize : null,
          ),
          IconButton(
            key: const Key('increase_font_button'),
            icon: const Icon(Icons.text_increase),
            tooltip: l10n.increaseFontSize,
            onPressed: _fontScale < _maxFontScale ? _increaseFontSize : null,
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<String>(
          future: _markdownFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final markdownContent = snapshot.data;
            if (snapshot.hasError ||
                markdownContent == null ||
                markdownContent.trim().isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.courseLoadError,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (widget.course.labels.isNotEmpty) ...<Widget>[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final label in widget.course.labels)
                              LabelChip(label: label),
                          ],
                        ),
                        const Divider(height: 24),
                      ],
                      SelectionArea(
                        child: MarkdownBody(
                          data: markdownContent,
                          selectable: false,
                          fitContent: false,
                          builders: <String, MarkdownElementBuilder>{
                            'code': CodeBlockBuilder(
                              context: context,
                              fontScale: _fontScale,
                            ),
                          },
                          styleSheet: _buildStyleSheet(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
