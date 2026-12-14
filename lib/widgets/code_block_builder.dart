import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:flutter_highlight/themes/atom-one-light.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Custom [MarkdownElementBuilder] rendering fenced code blocks with syntax
/// highlighting, horizontal scrolling, a language header, and a copy button.
class CodeBlockBuilder extends MarkdownElementBuilder {
  /// Creates a [CodeBlockBuilder].
  ///
  /// The optional [context] is accepted for caller convenience, and [fontScale]
  /// scales the monospace font size alongside the reader text size controls.
  CodeBlockBuilder({BuildContext? context, this.fontScale = 1.0});

  /// The multiplier applied to the base monospace font size (`13.5`).
  final double fontScale;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final rawContent = element.textContent;
    final classAttr = element.attributes['class'];
    final hasLanguageClass =
        classAttr != null && classAttr.startsWith('language-');
    final isCodeBlock = hasLanguageClass || rawContent.contains('\n');

    if (!isCodeBlock) {
      return null;
    }

    final extractedLanguage = hasLanguageClass
        ? classAttr.replaceFirst('language-', '').trim().toLowerCase()
        : '';
    final language = extractedLanguage.isNotEmpty
        ? extractedLanguage
        : 'plaintext';
    final code = rawContent.trimRight();

    return _CodeBlockCard(code: code, language: language, fontScale: fontScale);
  }
}

class _CodeBlockCard extends StatefulWidget {
  const _CodeBlockCard({
    required this.code,
    required this.language,
    required this.fontScale,
  });

  final String code;
  final String language;
  final double fontScale;

  @override
  State<_CodeBlockCard> createState() => _CodeBlockCardState();
}

class _CodeBlockCardState extends State<_CodeBlockCard> {
  static const double _baseCodeFontSize = 13.5;
  static const Duration _copyFeedbackDuration = Duration(seconds: 2);

  bool _isCopied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    _resetTimer?.cancel();
    setState(() {
      _isCopied = true;
    });

    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.copiedToClipboard),
          duration: _copyFeedbackDuration,
        ),
      );

    _resetTimer = Timer(_copyFeedbackDuration, () {
      if (mounted) {
        setState(() {
          _isCopied = false;
        });
      }
    });
  }

  Map<String, TextStyle> _buildSyntaxTheme(bool isDark) {
    if (isDark) {
      return <String, TextStyle>{
        ...atomOneDarkTheme,
        'root': const TextStyle(
          color: Color(0xFFABB2BF),
          backgroundColor: Colors.transparent,
        ),
        'comment': const TextStyle(
          color: Color(0xFF9AA2B1),
          fontStyle: FontStyle.italic,
        ),
        'quote': const TextStyle(
          color: Color(0xFF9AA2B1),
          fontStyle: FontStyle.italic,
        ),
      };
    }

    return <String, TextStyle>{
      ...atomOneLightTheme,
      'root': const TextStyle(
        color: Color(0xFF2C2E35),
        backgroundColor: Colors.transparent,
      ),
      'comment': const TextStyle(
        color: Color(0xFF5C6370),
        fontStyle: FontStyle.italic,
      ),
      'quote': const TextStyle(
        color: Color(0xFF5C6370),
        fontStyle: FontStyle.italic,
      ),
      'string': const TextStyle(color: Color(0xFF2A7A29)),
      'addition': const TextStyle(color: Color(0xFF2A7A29)),
      'attribute': const TextStyle(color: Color(0xFF2A7A29)),
      'built_in': const TextStyle(color: Color(0xFF8A5D00)),
      'literal': const TextStyle(color: Color(0xFF006B99)),
      'section': const TextStyle(color: Color(0xFFC93428)),
      'name': const TextStyle(color: Color(0xFFC93428)),
      'title': const TextStyle(color: Color(0xFF2558C7)),
      'symbol': const TextStyle(color: Color(0xFF2558C7)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    final containerColor = isDark
        ? const Color(0xFF1E222A)
        : const Color(0xFFF6F7F9);
    final headerColor = isDark
        ? const Color(0xFF282C34)
        : colorScheme.surfaceContainerLow;
    final syntaxTheme = _buildSyntaxTheme(isDark);
    final scaledCodeFontSize = MediaQuery.textScalerOf(context)
        .scale(_baseCodeFontSize * widget.fontScale);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: headerColor,
              border: Border(
                bottom: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      widget.language.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('copy_code_button'),
                  icon: Icon(
                    _isCopied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 18,
                  ),
                  color: _isCopied
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                  tooltip: _isCopied ? l10n.codeCopied : l10n.copyCodeTooltip,
                  onPressed: _copyCode,
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: HighlightView(
              widget.code,
              language: widget.language,
              theme: syntaxTheme,
              textStyle: TextStyle(
                fontFamily: 'monospace',
                fontSize: scaledCodeFontSize,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
