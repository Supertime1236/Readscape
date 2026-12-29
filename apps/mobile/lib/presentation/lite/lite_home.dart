import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/models/story.dart';
import '../../domain/services/google_backup.dart';
import '../../domain/services/update_service.dart';
import '../incoming/incoming_url.dart';
import '../library/add_story_sheet.dart';
import '../library/story_detail_screen.dart';
import '../reading/open_reading_tab.dart';
import '../settings/settings_screen.dart';
import '../welcome_gate.dart';
import '../widgets/update_dialog.dart';

/// Giao diện bản nhẹ: một danh sách truyện, chạm là đọc. Không hiệu ứng.
class LiteHome extends ConsumerStatefulWidget {
  const LiteHome({super.key});

  @override
  ConsumerState<LiteHome> createState() => _LiteHomeState();
}

class _LiteHomeState extends ConsumerState<LiteHome> with WidgetsBindingObserver {
  String _query = '';

  @override
  void initState() {
    super.initState();
    WelcomeGate.active = false;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final info = await UpdateService().checkOnStartup();
      if (info != null && mounted) await showUpdateDialog(context, info);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Người đã đăng nhập Google vẫn được sao lưu như bản đầy đủ.
      GoogleBackup.upload(ref.read(exportRepositoryProvider)).catchError((_) => false);
    }
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final stories = [
      for (final s in ref.watch(storiesProvider).valueOrNull ?? const <Story>[])
        if (s.title.toLowerCase().contains(q)) s,
    ]..sort((a, b) => (b.lastReadAt ?? b.updatedAt).compareTo(a.lastReadAt ?? a.updatedAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Readscape Lite'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings),
            onPressed: () => _push(const SettingsScreen()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Thêm truyện',
        onPressed: () => openAddStoryFromIncoming(context, const IncomingUrl(url: '')),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Tìm truyện'),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: stories.length,
              itemBuilder: (_, i) {
                final s = stories[i];
                final chapter = s.lastReadChapter ?? s.currentChapter;
                return ListTile(
                  title: Text(s.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text(chapter == null ? 'Chưa đọc' : 'Chap $chapter'),
                  trailing: IconButton(
                    tooltip: 'Chi tiết',
                    icon: const Icon(Icons.more_vert),
                    onPressed: () => _push(StoryDetailScreen(storyId: s.id)),
                  ),
                  onTap: () => openReadingTab(context, s),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
