import 'package:crimevision_client/crimevision_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/forensic_theme.dart';
import '../../../core/widgets/forensic_widgets.dart';
import '../../workspace/view_models/workspace_view_model.dart';

/// Unified chronological forensic timeline with modality filtering.
class TimelineView extends StatelessWidget {
  const TimelineView({super.key, required this.viewModel});

  final WorkspaceViewModel viewModel;

  static const _filters = [
    ('all', 'All Modalities'),
    ('image', 'Image'),
    ('video', 'Video'),
    ('audio', 'Audio'),
  ];

  @override
  Widget build(BuildContext context) {
    final timeline = viewModel.bundle?.fusion?.timeline ?? const <TimelineEventDto>[];
    final activeFilter = viewModel.timelineFilter;
    final filtered = activeFilter == 'all'
        ? timeline
        : timeline.where((e) => e.modality == activeFilter).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: _filters.map((entry) {
              final selected = activeFilter == entry.$1;
              return FilterChip(
                selected: selected,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(entry.$2),
                onSelected: (_) => viewModel.setTimelineFilter(entry.$1),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: EmptyStateCard(
                          icon: Icons.timeline_rounded,
                          title: 'No Timeline Events',
                          subtitle: timeline.isEmpty
                              ? 'Run Forensic Reconstruction to fuse image, video, and audio timestamps into a unified timeline.'
                              : 'No events matched the selected modality filter.',
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xxl,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, idx) {
                    final ev = filtered[idx];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.maxReadableWidth,
                        ),
                        child: _TimelineEventCard(event: ev),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _TimelineEventCard extends StatelessWidget {
  const _TimelineEventCard({required this.event});

  final TimelineEventDto event;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.bgElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: Text(
                    event.timestampFormatted,
                    style: ForensicTheme.mono(
                      context,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: colors.brandPrimary,
                    ),
                  ),
                ),
                ModalityBadge(modality: event.modality),
                SeverityBadge(severity: event.severity),
                Text(
                  'Certainty: ${event.certainty.toUpperCase()}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              event.eventTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (event.source.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                'Source: ${event.source}',
                style: ForensicTheme.mono(
                  context,
                  fontSize: 11.5,
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (event.details.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                event.details,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (event.peopleCount > 0 || event.weapons.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (event.peopleCount > 0)
                    Chip(
                      avatar: const ExcludeSemantics(
                        child: Icon(Icons.person_outline, size: 15),
                      ),
                      label: Text('${event.peopleCount} subject(s)'),
                    ),
                  for (final w in event.weapons)
                    Chip(
                      backgroundColor: colors.dangerRed.withValues(alpha: 0.14),
                      label: Text(
                        'Weapon: $w',
                        style: TextStyle(color: colors.dangerRed),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
