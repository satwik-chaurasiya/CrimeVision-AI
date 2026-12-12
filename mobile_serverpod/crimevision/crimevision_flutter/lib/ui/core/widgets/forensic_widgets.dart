// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/forensic_theme.dart';

/// Displays threat severity using color + vector icon + text label (never color alone).
class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.severity});

  final String severity;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final lower = severity.trim().toLowerCase();

    final (Color tone, IconData icon, String label) = switch (lower) {
      'high' || 'critical' => (
          colors.dangerRed,
          Icons.gpp_maybe_rounded,
          'HIGH',
        ),
      'medium' || 'moderate' => (
          colors.accentAmber,
          Icons.warning_amber_rounded,
          'MEDIUM',
        ),
      _ => (
          colors.successGreen,
          Icons.verified_user_outlined,
          severity.trim().isEmpty ? 'LOW' : severity.toUpperCase(),
        ),
    };

    return Semantics(
      label: 'Threat severity $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tone.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: 14, color: tone),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tone,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Accessible modality pill badge pairing icon + text.
class ModalityBadge extends StatelessWidget {
  const ModalityBadge({super.key, required this.modality});

  final String modality;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final lower = modality.trim().toLowerCase();

    final (Color tone, IconData icon) = switch (lower) {
      'image' => (colors.accentCyan, Icons.image_outlined),
      'video' => (colors.accentPurple, Icons.videocam_outlined),
      'audio' => (colors.accentAmber, Icons.graphic_eq_rounded),
      _ => (colors.brandPrimary, Icons.layers_outlined),
    };

    return Semantics(
      label: 'Modality $lower',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tone.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 13, color: tone)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                lower.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tone,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Accessible probability bar respecting reduced-motion settings.
class ProbabilityBar extends StatelessWidget {
  const ProbabilityBar({
    super.key,
    required this.label,
    required this.probability,
  });

  final String label;
  final double probability;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final clamped = probability.clamp(0.0, 1.0);
    final pct = (clamped * 100).round();
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: '$label: $pct percent probability',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '$pct%',
                style: ForensicTheme.mono(
                  context,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.brandPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 8,
              width: double.infinity,
              color: colors.bgElevated,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: clamped,
                child: AnimatedContainer(
                  duration: disableMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.brandPrimary, colors.accentCyan],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Standard section container enforcing consistent 4/8dp padding and card tokens.
class ForensicSectionCard extends StatelessWidget {
  const ForensicSectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.iconColor,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Color? iconColor;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: ExcludeSemantics(
                    child: Icon(
                      icon,
                      size: 18,
                      color: iconColor ?? colors.brandPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      ?trailing,
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}

/// Empty state placeholder with clear callout and optional action button.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: 36, color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
