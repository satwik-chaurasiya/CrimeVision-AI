import 'package:crimevision_client/crimevision_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/forensic_theme.dart';
import '../../../core/widgets/forensic_widgets.dart';
import '../../workspace/view_models/workspace_view_model.dart';

/// Multimodal Intelligence Overview showing KPIs, probability bars, and hypotheses.
class OverviewView extends StatelessWidget {
  const OverviewView({
    super.key,
    required this.viewModel,
    required this.onOpenEvidenceSheet,
  });

  final WorkspaceViewModel viewModel;
  final VoidCallback onOpenEvidenceSheet;

  @override
  Widget build(BuildContext context) {
    final bundle = viewModel.bundle;
    final fusion = bundle?.fusion;
    final colors = context.forensicColors;

    if (fusion == null || fusion.executiveSummary.trim().isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: EmptyStateCard(
                icon: Icons.analytics_outlined,
                title: 'Awaiting Multimodal Analysis',
                subtitle:
                    'Upload crime scene images, CCTV clips, or witness audio and run Forensic Reconstruction to generate threat classification, timeline, and 3D scene data.',
                action: ElevatedButton.icon(
                  onPressed: onOpenEvidenceSheet,
                  icon: const Icon(Icons.upload_file_rounded),
                  label: const Text('Evidence & Run Analysis'),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final confPct = (fusion.confidence * 100).round();
    final consistencyPct = (fusion.consistencyScore * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _KpiBentoGrid(
                  fusion: fusion,
                  confPct: confPct,
                  consistencyPct: consistencyPct,
                ),
                const SizedBox(height: AppSpacing.md),
                ForensicSectionCard(
                  title: 'Executive Forensic Intelligence',
                  icon: Icons.layers_outlined,
                  iconColor: colors.accentCyan,
                  child: Text(
                    fusion.executiveSummary,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (fusion.distribution.isNotEmpty) ...[
                  ForensicSectionCard(
                    title: 'Crime Classification Probabilities',
                    icon: Icons.shield_outlined,
                    iconColor: colors.accentAmber,
                    child: Column(
                      children: [
                        for (var i = 0; i < fusion.distribution.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.sm),
                          ProbabilityBar(
                            label: fusion.distribution[i].category,
                            probability: fusion.distribution[i].probability,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (fusion.hypotheses.isNotEmpty)
                  ForensicSectionCard(
                    title: 'Plausible Scenario Hypotheses',
                    icon: Icons.psychology_outlined,
                    iconColor: colors.accentPurple,
                    child: Column(
                      children: [
                        for (var i = 0; i < fusion.hypotheses.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.sm),
                          _HypothesisTile(hypothesis: fusion.hypotheses[i]),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KpiBentoGrid extends StatelessWidget {
  const _KpiBentoGrid({
    required this.fusion,
    required this.confPct,
    required this.consistencyPct,
  });

  final FusionResultDto fusion;
  final int confPct;
  final int consistencyPct;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;

    final cards = <Widget>[
      _StatTile(
        label: 'Primary Classification',
        value: fusion.primaryClassification,
        caption: '$confPct% confidence',
        valueColor: colors.textPrimary,
      ),
      _StatTile(
        label: 'Threat Severity',
        valueWidget: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: SeverityBadge(severity: fusion.severity),
        ),
        caption: 'Multimodal risk tier',
      ),
      _StatTile(
        label: 'Subjects Detected',
        value: '${fusion.maxSubjectsInScene}',
        caption: 'Max concurrent',
        useMono: true,
      ),
      _StatTile(
        label: 'Weapon Indicators',
        value: '${fusion.visualWeaponsDetected}',
        caption: 'Audio mentions: ${fusion.audioWeaponMentions.length}',
        valueColor: fusion.visualWeaponsDetected > 0 ? colors.dangerRed : null,
        useMono: true,
      ),
      _StatTile(
        label: 'Cross-Modal Consistency',
        value: '$consistencyPct%',
        caption:
            '${fusion.consistencyMatchCount} match · ${fusion.consistencyConflictCount} conflict',
        valueColor: colors.successGreen,
        useMono: true,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final columns = width >= 720
            ? 3
            : (width >= 320 && textScale < 1.35 ? 2 : 1);
        final spacing = AppSpacing.sm;
        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((card) => SizedBox(width: itemWidth, child: card))
              .toList(),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    this.value,
    this.valueWidget,
    required this.caption,
    this.valueColor,
    this.useMono = false,
  });

  final String label;
  final String? value;
  final Widget? valueWidget;
  final String caption;
  final Color? valueColor;
  final bool useMono;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    return Card(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 104),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              if (valueWidget != null)
                valueWidget!
              else
                Text(
                  value ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: useMono
                      ? ForensicTheme.mono(
                          context,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: valueColor ?? colors.textPrimary,
                        )
                      : Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: valueColor ?? colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                ),
              const SizedBox(height: 6),
              Text(
                caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HypothesisTile extends StatelessWidget {
  const _HypothesisTile({required this.hypothesis});

  final HypothesisDto hypothesis;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.bgElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  hypothesis.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                      ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              SeverityBadge(severity: hypothesis.likelihood),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hypothesis.narrative,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (hypothesis.supportingEvidence.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            for (final ev in hypothesis.supportingEvidence)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '• $ev',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
