import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/forensic_theme.dart';
import '../../../core/widgets/forensic_widgets.dart';
import '../../workspace/view_models/workspace_view_model.dart';

/// Segmented forensic inspector for Image detections, Video events, and Multilingual Audio.
class MediaForensicsView extends StatefulWidget {
  const MediaForensicsView({super.key, required this.viewModel});

  final WorkspaceViewModel viewModel;

  @override
  State<MediaForensicsView> createState() => _MediaForensicsViewState();
}

class _MediaForensicsViewState extends State<MediaForensicsView> {
  String _mode = 'image';
  String _selectedLang = 'English';

  static const _languages = ['English', 'Hindi', 'Telugu', 'French'];

  @override
  Widget build(BuildContext context) {
    final bundle = widget.viewModel.bundle;
    final images = bundle?.imageEvidence ?? const [];
    final videos = bundle?.videoEvidence ?? const [];
    final audios = bundle?.audioEvidence ?? const [];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'image',
                icon: const Icon(Icons.image_outlined),
                label: Text('Images (${images.length})'),
              ),
              ButtonSegment(
                value: 'video',
                icon: const Icon(Icons.videocam_outlined),
                label: Text('Video (${videos.length})'),
              ),
              ButtonSegment(
                value: 'audio',
                icon: const Icon(Icons.graphic_eq_rounded),
                label: Text('Audio (${audios.length})'),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (next) {
              setState(() => _mode = next.first);
            },
          ),
        ),
        Expanded(
          child: switch (_mode) {
            'image' => _buildImageList(context, images),
            'video' => _buildVideoList(context, videos),
            _ => _buildAudioList(context, audios),
          },
        ),
      ],
    );
  }

  Widget _buildImageList(BuildContext context, List<dynamic> images) {
    if (images.isEmpty) {
      return _emptyList(
        Icons.image_search_outlined,
        'No Analyzed Images',
        'Upload crime scene images and run reconstruction to view object detections and bounding boxes.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      itemCount: images.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, idx) {
        final img = images[idx];
        final data = img.analysis as Map<String, dynamic>;
        final scene = (data['scene_classification'] as Map?)?['primary_scene']
                ?.toString() ??
            'Scene';
        final detections =
            (data['detections'] as List? ?? []).whereType<Map>().toList();
        final hypotheses =
            (data['hypotheses'] as List? ?? []).whereType<Map>().toList();
        final annotatedFile = img.annotatedFilename as String?;

        return Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
            child: ForensicSectionCard(
              title: img.originalFilename,
              icon: Icons.image_outlined,
              iconColor: context.forensicColors.accentCyan,
              trailing: ModalityBadge(modality: scene),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (annotatedFile != null) ...[
                    _AuthenticatedImagePreview(
                      loader: () => widget.viewModel.loadMediaBytes(
                        subdir: 'annotated',
                        filename: annotatedFile,
                      ),
                      semanticLabel:
                          'Annotated crime scene evidence ${img.originalFilename}',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Text(
                    data['refined_summary']?.toString() ??
                        data['raw_caption']?.toString() ??
                        '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'People: ${data['people_count'] ?? 0} · Weapons: ${data['weapon_count'] ?? 0} · Total Detections: ${data['total_detections'] ?? 0}',
                    style: ForensicTheme.mono(
                      context,
                      fontSize: 12,
                      color: context.forensicColors.textSecondary,
                    ),
                  ),
                  if (detections.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: detections.map((d) {
                        final conf =
                            ((d['confidence'] as num? ?? 0) * 100).round();
                        return Chip(
                          label: Text('${d['label']} ($conf%)'),
                        );
                      }).toList(),
                    ),
                  ],
                  if (hypotheses.isNotEmpty) ...[
                    const Divider(height: AppSpacing.lg),
                    Text(
                      'Scene Scenarios',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final h in hypotheses)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• ${h['title']} (${h['likelihood']}): ${h['narrative']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideoList(BuildContext context, List<dynamic> videos) {
    if (videos.isEmpty) {
      return _emptyList(
        Icons.video_file_outlined,
        'No Analyzed Videos',
        'Upload CCTV or surveillance clips and run reconstruction to extract keyframes and action timelines.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      itemCount: videos.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, idx) {
        final vid = videos[idx];
        final data = vid.analysis as Map<String, dynamic>;
        final cls = data['crime_classification'] as Map?;
        final events = (data['events'] as List? ?? []).whereType<Map>().toList();

        return Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
            child: ForensicSectionCard(
              title: vid.originalFilename,
              icon: Icons.videocam_outlined,
              iconColor: context.forensicColors.accentPurple,
              trailing: cls != null
                  ? SeverityBadge(
                      severity: cls['crime_type']?.toString() ?? 'Observed',
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Duration: ${data['duration_sec'] ?? 0}s · Scene: ${data['dominant_scene'] ?? 'Unknown'} · Peak Motion: ${data['peak_motion_intensity'] ?? 0}',
                    style: ForensicTheme.mono(
                      context,
                      fontSize: 12,
                      color: context.forensicColors.textSecondary,
                    ),
                  ),
                  if ((data['ai_visual_summary']?.toString() ?? '')
                      .isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      data['ai_visual_summary'].toString(),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  if (events.isNotEmpty) ...[
                    const Divider(height: AppSpacing.lg),
                    Text(
                      'Second-by-Second Keyframe Events',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final ev in events.take(10))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '[${ev['timestamp_formatted'] ?? '00:00'}]',
                              style: ForensicTheme.mono(
                                context,
                                fontSize: 12,
                                color: context.forensicColors.brandPrimary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                '${ev['action_label'] ?? 'Event'} — ${ev['description'] ?? ''}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAudioList(BuildContext context, List<dynamic> audios) {
    if (audios.isEmpty) {
      return _emptyList(
        Icons.hearing_outlined,
        'No Audio / Witness Statements',
        'Upload 911 calls or add witness statements to extract multilingual transcripts and Who/Where/When entities.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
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
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _languages.map((lang) {
                    return ChoiceChip(
                      label: Text(lang),
                      selected: _selectedLang == lang,
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onSelected: (_) => setState(() => _selectedLang = lang),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final aud in audios) ...[
                  _AudioAnalysisCard(
                    item: aud,
                    selectedLang: _selectedLang,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyList(IconData icon, String title, String subtitle) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: EmptyStateCard(
              icon: icon,
              title: title,
              subtitle: subtitle,
            ),
          ),
        ),
      ],
    );
  }
}

class _AudioAnalysisCard extends StatelessWidget {
  const _AudioAnalysisCard({
    required this.item,
    required this.selectedLang,
  });

  final dynamic item;
  final String selectedLang;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final data = item.analysis as Map<String, dynamic>;
    final translations = (data['translations'] as Map?) ?? const {};
    final transcript = translations[selectedLang]?.toString() ??
        data['transcript']?.toString() ??
        '';
    final entities = (data['forensic_entities'] as Map?) ?? const {};
    final weapons = (entities['weapon_mentions'] as List? ?? []).join(', ');
    final facts = (data['facts'] as Map?) ?? const {};
    final locations = (facts['locations'] as List? ?? []).join(', ');

    return ForensicSectionCard(
      title: item.originalFilename,
      icon: Icons.graphic_eq_rounded,
      iconColor: colors.accentAmber,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.bgElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Text(
              transcript.isEmpty
                  ? 'No speech detected in audio stream.'
                  : '"$transcript"',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (weapons.isNotEmpty)
                Chip(label: Text('Weapons: $weapons')),
              if (locations.isNotEmpty)
                Chip(label: Text('Locations: $locations')),
              if (data['duration_sec'] != null)
                Chip(label: Text('Duration: ${data['duration_sec']}s')),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuthenticatedImagePreview extends StatefulWidget {
  const _AuthenticatedImagePreview({
    required this.loader,
    required this.semanticLabel,
  });

  final Future<Uint8List?> Function() loader;
  final String semanticLabel;

  @override
  State<_AuthenticatedImagePreview> createState() =>
      _AuthenticatedImagePreviewState();
}

class _AuthenticatedImagePreviewState
    extends State<_AuthenticatedImagePreview> {
  late Future<Uint8List?> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Container(
            height: 220,
            decoration: BoxDecoration(
              color: colors.bgElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        final bytes = snap.data;
        if (bytes == null || bytes.isEmpty) {
          return Container(
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.bgElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Annotated media unavailable offline',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }
        return Semantics(
          label: widget.semanticLabel,
          image: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 240,
              width: double.infinity,
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.0,
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
          ),
        );
      },
    );
  }
}
