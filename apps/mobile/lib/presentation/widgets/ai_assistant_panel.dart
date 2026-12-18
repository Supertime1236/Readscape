import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/ai/ai_service.dart';
import '../../domain/models/story.dart';

enum _AiAction { recap, summary, suggest, ask }

class AiAssistantPanel extends ConsumerStatefulWidget {
  const AiAssistantPanel({super.key, required this.story, this.compact = false});

  final Story? story;
  final bool compact;

  @override
  ConsumerState<AiAssistantPanel> createState() => _AiAssistantPanelState();
}

class _AiAssistantPanelState extends ConsumerState<AiAssistantPanel> {
  final _question = TextEditingController();
  String? _text;
  bool _busy = false;
  bool _fallback = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _run(_AiAction action) async {
    final story = widget.story;
    if (story == null) return;
    final question = _question.text.trim();
    if (action == _AiAction.ask && question.isEmpty) {
      setState(() => _text = 'Nhập câu hỏi về phần bạn đã đọc.');
      return;
    }

    setState(() {
      _busy = true;
      _fallback = false;
    });

    try {
      final settings = await ref.read(settingsRepositoryProvider).get();
      if (!settings.allowAiMetadata) {
        if (mounted) {
          setState(() {
            _busy = false;
            _text = 'AI đang tắt. Bật “Allow AI to analyze reading metadata” trong Cài đặt.';
          });
        }
        return;
      }

      final chars = await ref.read(characterRepositoryProvider).watchForStory(story.id).first;
      final lines = chars
          .where((c) => (c.lastSeenChapter ?? 0) <= story.spoilerBoundary)
          .map((c) => '${c.name} (chap ${c.lastSeenChapter ?? c.firstAppearance ?? '?'})')
          .toList();
      // Scenes bookmarked in the reader. Anything past the chapter you have
      // actually read is left out so the AI can't spoil you.
      final marks = (await ref.read(bookmarkRepositoryProvider).forStory(story.id))
          .where((b) => b.chapter != null && b.chapter! <= story.spoilerBoundary)
          .map((b) => b.note.trim().isEmpty ? b.label : '${b.label}: ${b.note.trim()}')
          .toList();
      final ctx = contextFromStory(
        story,
        question: action == _AiAction.ask ? question : null,
        characters: lines,
        bookmarks: marks,
      );
      final preferred = settings.allowCloudAi ? settings.aiProviderId : 'local';
      final answer = await ref.read(aiServiceProvider).run(preferred, (p) {
        switch (action) {
          case _AiAction.recap:
            return p.generateRecap(ctx);
          case _AiAction.summary:
            return p.generateSummary(ctx);
          case _AiAction.suggest:
            return p.generateReadingSuggestion(ctx);
          case _AiAction.ask:
            return p.answerQuestion(ctx);
        }
      });

      if (mounted) {
        setState(() {
          _busy = false;
          _fallback = answer.usedFallback;
          _text = answer.text;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _text = 'AI gặp lỗi: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final story = widget.story;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Trợ lý đọc', style: Theme.of(context).textTheme.titleMedium),
                ),
                if (_busy)
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              story == null
                  ? 'Chọn một bộ đang đọc để nhận recap, gợi ý và hỏi không spoiler.'
                  : 'Chỉ dùng dữ liệu tới chapter ${story.spoilerBoundary} của “${story.title}”.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.replay, size: 16),
                  label: const Text('Recap'),
                  onPressed: story == null || _busy ? null : () => _run(_AiAction.recap),
                ),
                ActionChip(
                  avatar: const Icon(Icons.notes, size: 16),
                  label: const Text('Tóm tắt'),
                  onPressed: story == null || _busy ? null : () => _run(_AiAction.summary),
                ),
                ActionChip(
                  avatar: const Icon(Icons.navigate_next, size: 16),
                  label: const Text('Gợi ý'),
                  onPressed: story == null || _busy ? null : () => _run(_AiAction.suggest),
                ),
              ],
            ),
            if (!widget.compact) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _question,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _run(_AiAction.ask),
                decoration: InputDecoration(
                  hintText: 'Hỏi về phần đã đọc…',
                  border: const OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: IconButton(
                    tooltip: 'Hỏi',
                    onPressed: story == null || _busy ? null : () => _run(_AiAction.ask),
                    icon: const Icon(Icons.send),
                  ),
                ),
              ),
            ],
            if (_fallback)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Cloud AI lỗi — đã dùng trợ lý local để bạn vẫn nhận được câu trả lời.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.tertiary),
                ),
              ),
            if (_text != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SelectableText(_text!),
              ),
          ],
        ),
      ),
    );
  }
}