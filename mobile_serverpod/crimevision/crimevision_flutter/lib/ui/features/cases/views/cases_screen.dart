// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/forensic_theme.dart';
import '../../../core/widgets/forensic_widgets.dart';
import '../view_models/cases_view_model.dart';

/// Investigator case directory with adaptive phone/tablet grid, demo loader, and creation flow.
class CasesScreen extends StatefulWidget {
  const CasesScreen({
    super.key,
    required this.viewModel,
    required this.themeMode,
    required this.onToggleTheme,
    required this.onSignOut,
    required this.onOpenCase,
  });

  final CasesViewModel viewModel;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onSignOut;
  final ValueChanged<String> onOpenCase;

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.viewModel.loadCases();
    });
  }

  Future<void> _showCreateCaseDialog() async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Forensic Case'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Case Title',
                  hintText: 'e.g. Commercial Store Robbery',
                ),
                textInputAction: TextInputAction.next,
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Enter a case title'
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Incident Summary (optional)',
                  hintText: 'Location, time window, and evidence notes',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Create Case'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final created = await widget.viewModel.createCase(
        title: titleController.text.trim(),
        description: descController.text.trim(),
      );
      if (created != null && mounted) {
        widget.onOpenCase(created.caseUid);
      }
    }
  }

  Future<void> _confirmDelete(String caseUid, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Case?'),
        content: Text(
          'Permanently delete "$title" ($caseUid) and all associated evidence and chat history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.forensicColors.dangerRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.viewModel.deleteCase(caseUid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                      colors: [colors.brandPrimary, colors.accentCyan],
                    ),
                  ),
                  child: const ExcludeSemantics(
                    child: Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const Expanded(
                  child: Text(
                    'CrimeVision Cases',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              Semantics(
                label:
                    isDark ? 'Switch to light theme' : 'Switch to dark theme',
                button: true,
                child: IconButton(
                  onPressed: widget.onToggleTheme,
                  tooltip: isDark ? 'Light mode' : 'Dark mode',
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                ),
              ),
              Semantics(
                label: 'Sign out',
                button: true,
                child: IconButton(
                  onPressed: widget.onSignOut,
                  tooltip: 'Sign out',
                  icon: const Icon(Icons.logout_rounded),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (vm.error != null)
                  Container(
                    width: double.infinity,
                    color: colors.dangerRed.withValues(alpha: 0.14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      vm.error!,
                      style: TextStyle(color: colors.dangerRed),
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: vm.loadCases,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (vm.isLoading && vm.cases.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (vm.cases.isEmpty) {
                          return ListView(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            children: [
                              const SizedBox(height: AppSpacing.xl),
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 520,
                                  ),
                                  child: EmptyStateCard(
                                    icon: Icons.folder_open_outlined,
                                    title: 'No Forensic Cases Yet',
                                    subtitle:
                                        'Create a new investigation case to upload scene photos, CCTV clips, and audio — or generate a ready-to-run Demo Case.',
                                    action: ElevatedButton.icon(
                                      onPressed: vm.isMutating
                                          ? null
                                          : () async {
                                              final demo =
                                                  await vm.createDemoCase();
                                              if (demo != null && mounted) {
                                                widget.onOpenCase(demo.caseUid);
                                              }
                                            },
                                      icon: const Icon(Icons.auto_awesome),
                                      label: const Text('Load Demo Case'),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

                        final isWide =
                            constraints.maxWidth > AppSpacing.expandedBreakpoint;
                        final horizontalPadding =
                            isWide ? AppSpacing.lg : AppSpacing.md;

                        if (isWide) {
                          return GridView.builder(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              AppSpacing.md,
                              horizontalPadding,
                              AppSpacing.xl,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 440,
                              mainAxisSpacing: AppSpacing.sm,
                              crossAxisSpacing: AppSpacing.sm,
                              mainAxisExtent: 168,
                            ),
                            itemCount: vm.cases.length,
                            itemBuilder: (ctx, i) => _CaseCard(
                              item: vm.cases[i],
                              onOpen: () =>
                                  widget.onOpenCase(vm.cases[i].caseUid),
                              onDelete: () => _confirmDelete(
                                vm.cases[i].caseUid,
                                vm.cases[i].title,
                              ),
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            AppSpacing.md,
                            horizontalPadding,
                            AppSpacing.xl,
                          ),
                          itemCount: vm.cases.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (ctx, i) => _CaseCard(
                            item: vm.cases[i],
                            onOpen: () =>
                                widget.onOpenCase(vm.cases[i].caseUid),
                            onDelete: () => _confirmDelete(
                              vm.cases[i].caseUid,
                              vm.cases[i].title,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    border: Border(
                      top: BorderSide(color: colors.borderSubtle),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: vm.isMutating
                              ? null
                              : () async {
                                  final demo = await vm.createDemoCase();
                                  if (demo != null && mounted) {
                                    widget.onOpenCase(demo.caseUid);
                                  }
                                },
                          icon: vm.isMutating
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.auto_awesome_outlined),
                          label: const Text('Demo Case'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              vm.isMutating ? null : _showCreateCaseDialog,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New Case'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({
    required this.item,
    required this.onOpen,
    required this.onDelete,
  });

  final dynamic item;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final dateText = DateFormat('MMM d, HH:mm').format(item.updatedAt.toLocal());
    final isAnalyzed = item.status == 'analyzed';

    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.caseUid,
                      style: ForensicTheme.mono(
                        context,
                        fontSize: 12,
                        color: colors.brandPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (isAnalyzed
                              ? colors.successGreen
                              : colors.accentAmber)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.status.toString().toUpperCase(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isAnalyzed
                                ? colors.successGreen
                                : colors.accentAmber,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Semantics(
                    label: 'Delete case ${item.title}',
                    button: true,
                    child: IconButton(
                      onPressed: onDelete,
                      tooltip: 'Delete case',
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: colors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (item.description.toString().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const Spacer(),
              Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.attach_file_rounded,
                      size: 14,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${item.evidenceCount} item(s)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    dateText,
                    style: ForensicTheme.mono(
                      context,
                      fontSize: 11.5,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
