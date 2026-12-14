import 'package:material_ui/material_ui.dart';

import '../data/courses_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/project.dart';
import 'project_detail_screen.dart';

/// Displays the Assistearn home screen with language switcher, logo, and
/// either the empty creation call-to-action or the list of user projects.
class HomeScreen extends StatefulWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({
    super.key,
    required this.repository,
    required this.currentLocale,
    required this.onLocaleChanged,
  });

  /// The repository managing persisted projects and preferences.
  final CoursesRepository repository;

  /// The currently active application [Locale].
  final Locale currentLocale;

  /// Callback invoked when the user switches the UI language.
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _maxContentWidth = 720;

  bool _isLoading = true;
  List<Project> _projects = const <Project>[];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final loadedProjects = await widget.repository.loadProjects();
    if (!mounted) {
      return;
    }
    setState(() {
      _projects = loadedProjects;
      _isLoading = false;
    });
  }

  Future<void> _showCreateProjectDialog() async {
    final projectName = await showDialog<String>(
      context: context,
      builder: (_) => const _CreateProjectDialog(),
    );

    if (projectName == null || !mounted) {
      return;
    }

    await widget.repository.createProject(projectName);
    await _loadProjects();
  }

  Future<void> _confirmDeleteProject(Project project) async {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteProjectDialogTitle),
          content: Text(l10n.deleteProjectConfirmation(project.name)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await widget.repository.deleteProject(project.id);
    await _loadProjects();
  }

  Future<void> _openProject(Project project) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProjectDetailScreen(
          initialProject: project,
          repository: widget.repository,
        ),
      ),
    );
    await _loadProjects();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showFab = !_isLoading && _projects.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              children: <Widget>[
                _buildHeader(context, l10n),
                Expanded(child: _buildBody(context, l10n)),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: showFab
          ? FloatingActionButton(
              key: const Key('add_project_fab'),
              onPressed: _showCreateProjectDialog,
              shape: const CircleBorder(),
              tooltip: l10n.newProject,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final activeCode =
        CoursesRepository.supportedLocaleCodes.contains(
          widget.currentLocale.languageCode,
        )
        ? widget.currentLocale.languageCode
        : 'fr';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: <Widget>[
          Align(
            alignment: Alignment.centerRight,
            child: Tooltip(
              message: l10n.languageSwitchTooltip,
              child: SegmentedButton<String>(
                key: const Key('locale_switcher'),
                showSelectedIcon: false,
                segments: <ButtonSegment<String>>[
                  ButtonSegment<String>(
                    value: 'fr',
                    label: Text(l10n.languageCodeFr),
                    tooltip: l10n.languageFrenchName,
                  ),
                  ButtonSegment<String>(
                    value: 'en',
                    label: Text(l10n.languageCodeEn),
                    tooltip: l10n.languageEnglishName,
                  ),
                ],
                selected: <String>{activeCode},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    widget.onLocaleChanged(Locale(selection.first));
                  }
                },
                style: SegmentedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Image.asset(
              'assets/images/logo.png',
              height: 72,
              fit: BoxFit.contain,
              semanticLabel: l10n.appTitle,
              errorBuilder: (context, error, stackTrace) {
                return Text(
                  l10n.appTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_projects.isEmpty) {
      return _buildEmptyState(context, l10n);
    }

    return _buildProjectsList(context, l10n);
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: TextButton(
          key: const Key('empty_new_project_button'),
          onPressed: _showCreateProjectDialog,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: const StadiumBorder(),
            foregroundColor: colorScheme.onSurface,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(Icons.add, color: colorScheme.onPrimary),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  l10n.newProject,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectsList(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Semantics(
            header: true,
            child: Text(
              l10n.projectsTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            itemCount: _projects.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final project = _projects[index];
              return Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                  title: Text(
                    project.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    l10n.courseCount(project.courses.length),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n.delete,
                    onPressed: () => _confirmDeleteProject(project),
                  ),
                  onTap: () => _openProject(project),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CreateProjectDialog extends StatefulWidget {
  const _CreateProjectDialog();

  @override
  State<_CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<_CreateProjectDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_nameController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.createProjectDialogTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(hintText: l10n.projectNameHint),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return l10n.projectNameRequired;
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.create)),
      ],
    );
  }
}
