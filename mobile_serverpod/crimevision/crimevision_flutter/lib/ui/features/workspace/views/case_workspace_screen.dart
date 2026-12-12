// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/forensic_theme.dart';
import '../../chat/views/chat_view.dart';
import '../../evidence/views/evidence_sheet.dart';
import '../../media_forensics/views/media_forensics_view.dart';
import '../../overview/views/overview_view.dart';
import '../../scene3d/views/scene3d_view.dart';
import '../../timeline/views/timeline_view.dart';
import '../view_models/workspace_view_model.dart';

/// Adaptive mobile/tablet workspace for inspecting a single forensic investigation case.
class CaseWorkspaceScreen extends StatefulWidget {
  const CaseWorkspaceScreen({
    super.key,
    required this.caseUid,
    required this.viewModel,
    required this.onBackToCases,
  });

  final String caseUid;
  final WorkspaceViewModel viewModel;
  final VoidCallback onBackToCases;

  @override
  State<CaseWorkspaceScreen> createState() => _CaseWorkspaceScreenState();
}

class _CaseWorkspaceScreenState extends State<CaseWorkspaceScreen> {
  static const _destinations = [
    (Icons.analytics_outlined, Icons.analytics_rounded, 'Overview'),
    (Icons.timeline_outlined, Icons.timeline_rounded, 'Timeline'),
    (Icons.perm_media_outlined, Icons.perm_media_rounded, 'Media'),
    (Icons.view_in_ar_outlined, Icons.view_in_ar_rounded, '3D Scene'),
    (Icons.forum_outlined, Icons.forum_rounded, 'Chat'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.viewModel.loadBundle(widget.caseUid);
    });
  }

  void _openEvidenceSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => EvidenceCaptureSheet(viewModel: widget.viewModel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final bundle = vm.bundle;

        if (vm.statusMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || vm.statusMessage == null) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(vm.statusMessage!)),
            );
            vm.clearNotifications();
          });
        }

        final activeContent = vm.isLoading && bundle == null
            ? const Center(child: CircularProgressIndicator())
            : switch (vm.activeTabIndex) {
                0 => OverviewView(
                    viewModel: vm,
                    onOpenEvidenceSheet: _openEvidenceSheet,
                  ),
                1 => TimelineView(viewModel: vm),
                2 => MediaForensicsView(viewModel: vm),
                3 => Scene3dView(viewModel: vm),
                _ => ChatView(viewModel: vm),
              };

        return LayoutBuilder(
          builder: (context, constraints) {
            final isExpanded =
                constraints.maxWidth > AppSpacing.expandedBreakpoint;

            return Scaffold(
              appBar: AppBar(
                leading: Semantics(
                  label: 'Back to cases list',
                  button: true,
                  child: IconButton(
                    onPressed: widget.onBackToCases,
                    tooltip: 'Cases',
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bundle?.title ?? widget.caseUid,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      widget.caseUid,
                      style: ForensicTheme.mono(
                        context,
                        fontSize: 11,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                actions: [
                  Semantics(
                    label: 'Upload evidence or run analysis',
                    button: true,
                    child: IconButton(
                      onPressed: _openEvidenceSheet,
                      tooltip: 'Evidence & Run',
                      icon: const Icon(Icons.upload_file_rounded),
                    ),
                  ),
                  Semantics(
                    label: 'Export PDF forensic report',
                    button: true,
                    child: IconButton(
                      onPressed: vm.isExportingPdf ? null : vm.exportPdfReport,
                      tooltip: 'Export PDF',
                      icon: vm.isExportingPdf
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.picture_as_pdf_outlined),
                    ),
                  ),
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    if (vm.isAnalyzing)
                      Container(
                        width: double.infinity,
                        color: colors.bgSurface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vm.progressEvent?.message ??
                                  'Running multimodal reconstruction...',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: vm.progressEvent?.progress,
                            ),
                          ],
                        ),
                      ),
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
                      child: isExpanded
                          ? Row(
                              children: [
                                NavigationRail(
                                  selectedIndex: vm.activeTabIndex,
                                  onDestinationSelected: vm.setActiveTab,
                                  labelType: NavigationRailLabelType.all,
                                  destinations: _destinations
                                      .map(
                                        (d) => NavigationRailDestination(
                                          icon: Icon(d.$1),
                                          selectedIcon: Icon(d.$2),
                                          label: Text(d.$3),
                                        ),
                                      )
                                      .toList(),
                                ),
                                const VerticalDivider(width: 1),
                                Expanded(child: activeContent),
                              ],
                            )
                          : activeContent,
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: isExpanded
                  ? null
                  : NavigationBar(
                      selectedIndex: vm.activeTabIndex,
                      onDestinationSelected: vm.setActiveTab,
                      destinations: _destinations
                          .map(
                            (d) => NavigationDestination(
                              icon: Icon(d.$1),
                              selectedIcon: Icon(d.$2),
                              label: d.$3,
                            ),
                          )
                          .toList(),
                    ),
            );
          },
        );
      },
    );
  }
}
