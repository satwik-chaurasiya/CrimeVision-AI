// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/forensic_theme.dart';
import '../../../core/widgets/forensic_widgets.dart';
import '../../workspace/view_models/workspace_view_model.dart';

/// Bottom sheet for uploading evidence media, adding witness notes, and triggering reconstruction.
class EvidenceCaptureSheet extends StatefulWidget {
  const EvidenceCaptureSheet({super.key, required this.viewModel});

  final WorkspaceViewModel viewModel;

  @override
  State<EvidenceCaptureSheet> createState() => _EvidenceCaptureSheetState();
}

class _EvidenceCaptureSheetState extends State<EvidenceCaptureSheet> {
  final _transcriptController = TextEditingController();
  bool _forceReprocess = false;

  @override
  void dispose() {
    _transcriptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final evidence = vm.bundle?.evidence ?? const [];

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Evidence & Reconstruction',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Close',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed:
                        vm.isUploading ? null : vm.pickAndUploadEvidence,
                    icon: vm.isUploading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload_file_rounded),
                    label: Text(
                      vm.isUploading
                          ? 'Uploading Evidence...'
                          : 'Upload Image, Video, or Audio',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Attached Evidence (${evidence.length})',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (evidence.isEmpty)
                    Text(
                      'No media uploaded yet. Pick a file above or enter a witness note below.',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 180),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: evidence.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (_, idx) {
                          final item = evidence[idx];
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: colors.bgElevated,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: colors.borderSubtle),
                            ),
                            child: Row(
                              children: [
                                ModalityBadge(modality: item.mediaType),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    item.originalFilename,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                Icon(
                                  item.isAnalyzed
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.schedule_rounded,
                                  size: 16,
                                  color: item.isAnalyzed
                                      ? colors.successGreen
                                      : colors.textSecondary,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _transcriptController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Witness Statement / Investigator Note',
                      hintText:
                          'Optional text statement to include in multimodal fusion',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _forceReprocess,
                    onChanged: (v) => setState(() => _forceReprocess = v),
                    title: const Text('Re-analyze already processed media'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ElevatedButton.icon(
                    onPressed: vm.isAnalyzing
                        ? null
                        : () async {
                            Navigator.of(context).pop();
                            await vm.runReconstruction(
                              witnessTranscript:
                                  _transcriptController.text.trim(),
                              force: _forceReprocess,
                            );
                          },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      vm.isAnalyzing
                          ? 'Reconstruction Running...'
                          : 'Run Forensic Reconstruction',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
