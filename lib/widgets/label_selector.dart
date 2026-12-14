import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Displays interactive [FilterChip] labels and an inline field for adding new
/// custom labels to a course.
class LabelSelector extends StatefulWidget {
  /// Creates a [LabelSelector].
  const LabelSelector({
    super.key,
    required this.availableLabels,
    required this.selectedLabels,
    required this.onChanged,
  });

  /// All suggested/known labels displayed as selectable chips.
  final Iterable<String> availableLabels;

  /// The subset of labels currently selected.
  final Set<String> selectedLabels;

  /// Called whenever the selected labels set changes.
  final ValueChanged<Set<String>> onChanged;

  @override
  State<LabelSelector> createState() => _LabelSelectorState();
}

class _LabelSelectorState extends State<LabelSelector> {
  final TextEditingController _newLabelController = TextEditingController();
  final Set<String> _customLabels = <String>{};

  @override
  void dispose() {
    _newLabelController.dispose();
    super.dispose();
  }

  List<String> get _sortedLabels {
    final all =
        <String>{
          for (final label in widget.availableLabels)
            if (label.trim().isNotEmpty) label.trim(),
          for (final label in widget.selectedLabels)
            if (label.trim().isNotEmpty) label.trim(),
          for (final label in _customLabels)
            if (label.trim().isNotEmpty) label.trim(),
        }.toList()..sort((a, b) {
          final lowerComparison = a.toLowerCase().compareTo(b.toLowerCase());
          return lowerComparison != 0 ? lowerComparison : a.compareTo(b);
        });
    return all;
  }

  void _toggleLabel(String label, bool isSelected) {
    final updated = Set<String>.of(widget.selectedLabels);
    if (isSelected) {
      updated.add(label);
    } else {
      updated.remove(label);
    }
    widget.onChanged(Set<String>.unmodifiable(updated));
  }

  void _addCustomLabel() {
    final candidate = _newLabelController.text.trim();
    if (candidate.isEmpty) {
      return;
    }

    final existingMatch = _sortedLabels.cast<String?>().firstWhere(
      (label) => label!.toLowerCase() == candidate.toLowerCase(),
      orElse: () => null,
    );
    final resolvedLabel = existingMatch ?? candidate;

    setState(() {
      if (existingMatch == null) {
        _customLabels.add(resolvedLabel);
      }
      _newLabelController.clear();
    });

    final updated = Set<String>.of(widget.selectedLabels)..add(resolvedLabel);
    widget.onChanged(Set<String>.unmodifiable(updated));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = _sortedLabels;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (labels.isNotEmpty) ...<Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              for (final label in labels)
                FilterChip(
                  label: Text(label),
                  selected: widget.selectedLabels.contains(label),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (selected) => _toggleLabel(label, selected),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: TextField(
                key: const Key('new_label_field'),
                controller: _newLabelController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addCustomLabel(),
                decoration: InputDecoration(
                  hintText: l10n.newLabelHint,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              key: const Key('add_label_button'),
              icon: const Icon(Icons.add),
              tooltip: l10n.addLabelTooltip,
              onPressed: _addCustomLabel,
            ),
          ],
        ),
      ],
    );
  }
}
