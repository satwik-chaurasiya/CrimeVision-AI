import 'package:crimevision/domain/models/forensic_models.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/forensic_theme.dart';
import '../../../core/widgets/forensic_widgets.dart';
import '../../workspace/view_models/workspace_view_model.dart';

/// Persistent natural-language forensic chat grounded in case evidence.
class ChatView extends StatefulWidget {
  const ChatView({super.key, required this.viewModel});

  final WorkspaceViewModel viewModel;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  static const _modes = [
    ('all', 'All Evidence'),
    ('image', 'Image'),
    ('video', 'Video'),
    ('audio', 'Audio'),
  ];

  static const _quickPrompts = [
    'Were any weapons detected?',
    'Summarize the chronological timeline',
    'How many subjects were observed?',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    if (preset == null) _controller.clear();
    await widget.viewModel.sendChatMessage(text);
    if (!mounted) return;
    if (_scrollController.hasClients) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (!mounted) return;
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: disableMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final history = widget.viewModel.bundle?.chatHistory ?? const <ChatEntry>[];
    final activeMode = widget.viewModel.chatMode;
    final busy = widget.viewModel.isChatBusy;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _modes.map((m) {
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(m.$2),
                          selected: activeMode == m.$1,
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          onSelected: (_) => widget.viewModel.setChatMode(m.$1),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              if (history.isNotEmpty)
                Semantics(
                  label: 'Clear forensic chat history',
                  button: true,
                  child: IconButton(
                    onPressed: busy ? null : widget.viewModel.clearChat,
                    tooltip: 'Clear chat',
                    icon: const Icon(Icons.delete_sweep_outlined),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: history.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: EmptyStateCard(
                          icon: Icons.forum_outlined,
                          title: 'Forensic Investigator Chat',
                          subtitle:
                              'Ask grounded questions about weapons, subjects, witness statements, or specific timestamps.',
                          action: Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            alignment: WrapAlignment.center,
                            children: _quickPrompts
                                .map(
                                  (q) => ActionChip(
                                    label: Text(q),
                                    onPressed: busy ? null : () => _send(q),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: history.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, idx) {
                    final msg = history[idx];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.maxReadableWidth,
                        ),
                        child: _ChatBubble(entry: msg),
                      ),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.bgSurface,
              border: Border(top: BorderSide(color: colors.borderSubtle)),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxReadableWidth,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Ask about timeline, weapons, or witness...',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Semantics(
                      label: 'Send forensic question',
                      button: true,
                      child: IconButton.filled(
                        onPressed: busy ? null : _send,
                        tooltip: 'Send',
                        icon: busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.entry});

  final ChatEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final align =
        entry.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 620),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: entry.isUser
                ? colors.brandPrimary.withValues(alpha: 0.16)
                : colors.bgSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: entry.isUser
                  ? colors.brandPrimary.withValues(alpha: 0.4)
                  : colors.borderSubtle,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.isUser ? 'Investigator' : 'CrimeVision AI',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: entry.isUser
                          ? colors.brandPrimary
                          : colors.accentCyan,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                entry.content,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (entry.citations.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: entry.citations
                      .map(
                        (c) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.bgElevated,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            c,
                            style: ForensicTheme.mono(
                              context,
                              fontSize: 11,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
