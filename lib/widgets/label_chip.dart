import 'package:material_ui/material_ui.dart';

/// Displays a compact pill badge representing a course label.
class LabelChip extends StatelessWidget {
  /// Creates a [LabelChip] for [label].
  const LabelChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  /// The text displayed inside the badge.
  final String label;

  /// Whether this label is currently highlighted as selected.
  final bool selected;

  /// Optional tap callback making the badge interactive.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final backgroundColor = selected
        ? colorScheme.primaryContainer
        : colorScheme.secondaryContainer;
    final foregroundColor = selected
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSecondaryContainer;
    final borderRadius = BorderRadius.circular(12);

    final badge = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
        border: selected
            ? Border.all(color: colorScheme.primary, width: 1)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: foregroundColor,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );

    if (onTap == null) {
      return badge;
    }

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(widthFactor: 1, heightFactor: 1, child: badge),
          ),
        ),
      ),
    );
  }
}
