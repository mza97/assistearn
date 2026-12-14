import 'package:material_ui/material_ui.dart';

import '../data/courses_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/course.dart';
import '../models/project.dart';
import '../utils/markdown_frontmatter_parser.dart';
import '../widgets/label_chip.dart';
import '../widgets/label_selector.dart';
import 'course_reader_screen.dart';

typedef _CourseDraft = ({String assetPath, String title, List<String> labels});
typedef _CourseEditDraft = ({String title, List<String> labels});

/// Displays a [Project]'s courses with real-time title search, multi-select
/// label filtering, and course creation/editing.
class ProjectDetailScreen extends StatefulWidget {
  /// Creates a [ProjectDetailScreen] for [initialProject].
  const ProjectDetailScreen({
    super.key,
    required this.initialProject,
    required this.repository,
  });

  /// The initial snapshot of the project to display.
  final Project initialProject;

  /// The repository used to discover Markdown assets and persist updates.
  final CoursesRepository repository;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  static const double _maxContentWidth = 720;

  late Project _project;
  late final Future<List<ParsedMarkdownAsset>> _discoveredAssetsFuture;
  List<ParsedMarkdownAsset>? _cachedDiscoveredAssets;
  String _searchQuery = '';
  Set<String> _selectedLabels = <String>{};
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _project = widget.initialProject;
    _discoveredAssetsFuture = _safelyDiscoverAssetCourses().then((assets) {
      _cachedDiscoveredAssets = assets;
      return assets;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Course> get _filteredCourses {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return _project.courses.where((course) {
      final matchesTitle =
          normalizedQuery.isEmpty ||
          course.title.toLowerCase().contains(normalizedQuery);
      final matchesLabels =
          _selectedLabels.isEmpty ||
          course.labels.any(_selectedLabels.contains);
      return matchesTitle && matchesLabels;
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedLabels = <String>{};
    });
  }

  Future<void> _showLabelsFilterDialog() async {
    final availableLabels = _project.availableLabels.toList();
    if (availableLabels.isEmpty) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (_) => _LabelsFilterDialog(
        availableLabels: availableLabels,
        initialSelection: _selectedLabels,
        onSelectionChanged: (updatedSelection) {
          if (!mounted) {
            return;
          }
          setState(() {
            _selectedLabels = updatedSelection;
          });
        },
      ),
    );
  }

  Future<List<ParsedMarkdownAsset>> _safelyDiscoverAssetCourses() async {
    try {
      return await widget.repository.discoverAssetCourses();
    } on Object {
      return const <ParsedMarkdownAsset>[];
    }
  }

  Future<void> _showAddCourseDialog() async {
    final discoveredAssets =
        _cachedDiscoveredAssets ?? await _discoveredAssetsFuture;
    if (!mounted) {
      return;
    }

    if (discoveredAssets.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.maybeOf(context)
        ?..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.noAssetCoursesAvailable)));
      return;
    }

    final knownLabels = <String>{
      ..._project.availableLabels,
      for (final asset in discoveredAssets) ...asset.labels,
    };

    final draft = await showDialog<_CourseDraft>(
      context: context,
      builder: (_) => _AddCourseDialog(
        availableAssets: discoveredAssets,
        knownLabels: knownLabels,
      ),
    );

    if (draft == null || !mounted) {
      return;
    }

    final newCourse = widget.repository.createCourse(
      title: draft.title,
      labels: draft.labels,
      assetPath: draft.assetPath,
    );
    final updatedProject = await widget.repository.addCourseToProject(
      _project.id,
      newCourse,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _project = updatedProject;
    });
  }

  Future<void> _showEditCourseDialog(Course course) async {
    final discoveredAssets =
        _cachedDiscoveredAssets ?? const <ParsedMarkdownAsset>[];

    final knownLabels = <String>{
      ..._project.availableLabels,
      for (final asset in discoveredAssets) ...asset.labels,
      ...course.labels,
    };

    final draft = await showDialog<_CourseEditDraft>(
      context: context,
      builder: (_) =>
          _EditCourseDialog(course: course, knownLabels: knownLabels),
    );

    if (draft == null || !mounted) {
      return;
    }

    final updatedCourse = course.copyWith(
      title: draft.title,
      labels: draft.labels,
    );
    final updatedProject = await widget.repository.updateCourseInProject(
      _project.id,
      updatedCourse,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _project = updatedProject;
      _selectedLabels = _selectedLabels.intersection(
        updatedProject.availableLabels,
      );
    });
  }

  Future<void> _openCourse(Course course) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            CourseReaderScreen(course: course, repository: widget.repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_project.name, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              children: <Widget>[
                _buildFilterBar(context, l10n),
                Expanded(child: _buildCourseList(context, l10n)),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add_course_fab'),
        onPressed: _showAddCourseDialog,
        shape: const CircleBorder(),
        tooltip: l10n.addCourse,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasAvailableLabels = _project.availableLabels.isNotEmpty;
    final hasActiveLabelFilters = _selectedLabels.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: TextField(
              key: const Key('course_search_field'),
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        key: const Key('clear_search_button'),
                        icon: const Icon(Icons.clear),
                        tooltip: l10n.clearSearchTooltip,
                        onPressed: _clearSearch,
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 164),
            child: OutlinedButton.icon(
              key: const Key('labels_filter_button'),
              onPressed: hasAvailableLabels ? _showLabelsFilterDialog : null,
              icon: Icon(
                hasActiveLabelFilters ? Icons.filter_list : Icons.label_outline,
                size: 18,
              ),
              label: Text(
                hasActiveLabelFilters
                    ? l10n.selectedLabelsCount(_selectedLabels.length)
                    : l10n.labelsFilter,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: hasActiveLabelFilters
                    ? colorScheme.secondaryContainer
                    : null,
                foregroundColor: hasActiveLabelFilters
                    ? colorScheme.onSecondaryContainer
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseList(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filteredCourses = _filteredCourses;

    if (filteredCourses.isEmpty) {
      final hasFilters = _searchQuery.isNotEmpty || _selectedLabels.isNotEmpty;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.noCoursesFound,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              if (hasFilters) ...<Widget>[
                const SizedBox(height: 12),
                TextButton(
                  key: const Key('empty_clear_filters_button'),
                  onPressed: _clearAllFilters,
                  child: Text(l10n.clearFilters),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: filteredCourses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final course = filteredCourses[index];
        return Card(
          elevation: 0,
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openCourse(course),
            onLongPress: () => _showEditCourseDialog(course),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      flex: 3,
                      child: Text(
                        course.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (course.labels.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 4,
                            runSpacing: 4,
                            children: <Widget>[
                              for (final label in course.labels)
                                LabelChip(
                                  label: label,
                                  selected: _selectedLabels.contains(label),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    IconButton(
                      key: Key('edit_course_${course.id}'),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: l10n.editCourseDialogTitle,
                      onPressed: () => _showEditCourseDialog(course),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LabelsFilterDialog extends StatefulWidget {
  const _LabelsFilterDialog({
    required this.availableLabels,
    required this.initialSelection,
    required this.onSelectionChanged,
  });

  final List<String> availableLabels;
  final Set<String> initialSelection;
  final ValueChanged<Set<String>> onSelectionChanged;

  @override
  State<_LabelsFilterDialog> createState() => _LabelsFilterDialogState();
}

class _LabelsFilterDialogState extends State<_LabelsFilterDialog> {
  late Set<String> _draftSelection;

  @override
  void initState() {
    super.initState();
    _draftSelection = Set<String>.of(widget.initialSelection);
  }

  void _toggleLabel(String label, bool isChecked) {
    setState(() {
      if (isChecked) {
        _draftSelection.add(label);
      } else {
        _draftSelection.remove(label);
      }
    });
    widget.onSelectionChanged(Set<String>.unmodifiable(_draftSelection));
  }

  void _clearSelection() {
    setState(() {
      _draftSelection.clear();
    });
    widget.onSelectionChanged(const <String>{});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.labelsFilter),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 360),
        child: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final label in widget.availableLabels)
                  CheckboxListTile(
                    value: _draftSelection.contains(label),
                    title: Text(label),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (checked) =>
                        _toggleLabel(label, checked ?? false),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('clear_filters_button'),
          onPressed: _draftSelection.isEmpty ? null : _clearSelection,
          child: Text(l10n.clearFilters),
        ),
        FilledButton(
          key: const Key('apply_filters_button'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.apply),
        ),
      ],
    );
  }
}

class _AddCourseDialog extends StatefulWidget {
  const _AddCourseDialog({
    required this.availableAssets,
    required this.knownLabels,
  });

  final List<ParsedMarkdownAsset> availableAssets;
  final Set<String> knownLabels;

  @override
  State<_AddCourseDialog> createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<_AddCourseDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late String _selectedAssetPath;
  late Set<String> _selectedLabels;

  @override
  void initState() {
    super.initState();
    final initialAsset = widget.availableAssets.first;
    _selectedAssetPath = initialAsset.assetPath;
    _titleController = TextEditingController(text: initialAsset.title ?? '');
    _selectedLabels = Set<String>.of(initialAsset.labels);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _onAssetSelected(String? assetPath) {
    if (assetPath == null || assetPath == _selectedAssetPath) {
      return;
    }

    final selectedAsset = widget.availableAssets.firstWhere(
      (asset) => asset.assetPath == assetPath,
    );

    setState(() {
      _selectedAssetPath = assetPath;
      _titleController.text = selectedAsset.title ?? '';
      _selectedLabels = Set<String>.of(selectedAsset.labels);
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final sortedLabels = _selectedLabels.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    Navigator.of(context).pop<_CourseDraft>((
      assetPath: _selectedAssetPath,
      title: _titleController.text.trim(),
      labels: sortedLabels,
    ));
  }

  static String _assetFileName(String assetPath) {
    final segments = assetPath.split('/');
    return segments.isNotEmpty ? segments.last : assetPath;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.addCourseDialogTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                DropdownButtonFormField<String>(
                  key: const Key('course_asset_dropdown'),
                  initialValue: _selectedAssetPath,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.selectMarkdownFile,
                    border: const OutlineInputBorder(),
                  ),
                  items: <DropdownMenuItem<String>>[
                    for (final asset in widget.availableAssets)
                      DropdownMenuItem<String>(
                        value: asset.assetPath,
                        child: Text(
                          asset.title != null
                              ? '${_assetFileName(asset.assetPath)} — ${asset.title}'
                              : _assetFileName(asset.assetPath),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _onAssetSelected,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('course_title_field'),
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: l10n.courseTitleHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.courseTitleRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                LabelSelector(
                  availableLabels: widget.knownLabels,
                  selectedLabels: _selectedLabels,
                  onChanged: (updatedLabels) {
                    setState(() {
                      _selectedLabels = updatedLabels;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirm_add_course_button'),
          onPressed: _submit,
          child: Text(l10n.add),
        ),
      ],
    );
  }
}

class _EditCourseDialog extends StatefulWidget {
  const _EditCourseDialog({required this.course, required this.knownLabels});

  final Course course;
  final Set<String> knownLabels;

  @override
  State<_EditCourseDialog> createState() => _EditCourseDialogState();
}

class _EditCourseDialogState extends State<_EditCourseDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late Set<String> _selectedLabels;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.course.title);
    _selectedLabels = Set<String>.of(widget.course.labels);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final sortedLabels = _selectedLabels.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    Navigator.of(context).pop<_CourseEditDraft>((
      title: _titleController.text.trim(),
      labels: sortedLabels,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.editCourseDialogTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextFormField(
                  key: const Key('edit_course_title_field'),
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: l10n.courseTitleHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.courseTitleRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                LabelSelector(
                  availableLabels: widget.knownLabels,
                  selectedLabels: _selectedLabels,
                  onChanged: (updatedLabels) {
                    setState(() {
                      _selectedLabels = updatedLabels;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirm_edit_course_button'),
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
