// lib/presentation/settings/settings_screen.dart
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../application/notion_two_way_sync.dart';
import '../../core/di/providers.dart';
import '../../domain/ai/ai_service.dart';
import '../../domain/ai/model_list_service.dart';
import '../../domain/models/records.dart';
import '../notion/notion_sync_screen.dart';
import '../../domain/services/update_service.dart';
import '../widgets/update_dialog.dart';
import '../theme.dart';
import '../widgets/icon_chip.dart';

import 'smart_offline_section.dart';
import 'google_backup_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _presets = [1, 2, 3, 5, 10];

  /// Writes one JSON file with everything and opens the share sheet, so it
  /// can be saved to Drive, sent to yourself, etc.
  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final json = await ref.read(exportRepositoryProvider).exportLibraryJson();
      final d = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final name = 'readscape-backup-${d.year}${two(d.month)}${two(d.day)}-${two(d.hour)}${two(d.minute)}.json';
      final file = File('${Directory.systemTemp.path}/$name');
      await file.writeAsString(json);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'application/json')], subject: 'Sao lưu Readscape'),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Sao lưu bị lỗi: $e')));
    }
  }

  Future<void> _checkUpdate(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('Đang kiểm tra bản mới trên GitHub...')));
    try {
      final info = await UpdateService().latestIfNewer();
      messenger.hideCurrentSnackBar();
      if (info == null) {
        messenger.showSnackBar(const SnackBar(content: Text('Bạn đang dùng bản mới nhất.')));
        return;
      }
      if (context.mounted) await showUpdateDialog(context, info, canSkip: false);
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text('Không kiểm tra được: $e')));
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await FilePicker.platform.pickFiles(type: FileType.any, withData: true);
    final bytes = picked?.files.single.bytes;
    if (bytes == null || !context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Khôi phục dữ liệu?'),
        content: const Text(
          'Dữ liệu trong file sẽ được gộp vào app. Truyện, nhân vật... trùng mã sẽ lấy bản trong file; '
          'những gì file không có vẫn giữ nguyên.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Khôi phục')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(exportRepositoryProvider).importLibraryJson(utf8.decode(bytes));
      messenger.showSnackBar(const SnackBar(content: Text('Đã khôi phục dữ liệu.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('File không hợp lệ hoặc khôi phục bị lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (settings) {
          return ListView(
            children: [
              const ListTile(
                title: Text('Giới hạn chapter mỗi ngày'),
                subtitle: Text('0 = không giới hạn số chapter'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ..._presets.map(
                      (n) => ChoiceChip(
                        label: Text('$n'),
                        selected: settings.dailyChapterLimit == n,
                        onSelected: (_) => _save(ref, settings.copyWith(dailyChapterLimit: n)),
                      ),
                    ),
                    ActionChip(
                      label: const Text('Custom'),
                      onPressed: () async {
                        final controller = TextEditingController(text: '${settings.dailyChapterLimit}');
                        final n = await showDialog<int>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Giới hạn tùy chọn'),
                            content: TextField(
                              controller: controller,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text)),
                                child: const Text('Lưu'),
                              ),
                            ],
                          ),
                        );
                        if (n != null && n > 0) _save(ref, settings.copyWith(dailyChapterLimit: n));
                      },
                    ),
                  ],
                ),
              ),
              const Divider(),
              const ListTile(
                title: Text('Giới hạn thời gian đọc mỗi ngày'),
                subtitle: Text('Đồng hồ đọc sẽ tự dừng khi hết phút. 0 = không giới hạn.'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...[15, 30, 45, 60, 90, 120].map(
                      (n) => ChoiceChip(
                        label: Text('$n phút'),
                        selected: settings.dailyMinutesLimit == n,
                        onSelected: (_) => _save(ref, settings.copyWith(dailyMinutesLimit: n)),
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('Không giới hạn'),
                      selected: settings.dailyMinutesLimit == 0,
                      onSelected: (_) => _save(ref, settings.copyWith(dailyMinutesLimit: 0)),
                    ),
                    ActionChip(
                      label: const Text('Tùy chọn'),
                      onPressed: () async {
                        final controller =
                            TextEditingController(text: '${settings.dailyMinutesLimit}');
                        final n = await showDialog<int>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Số phút mỗi ngày'),
                            content: TextField(
                              controller: controller,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: const InputDecoration(suffixText: 'phút'),
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text)),
                                child: const Text('Lưu'),
                              ),
                            ],
                          ),
                        );
                        if (n != null && n >= 0) _save(ref, settings.copyWith(dailyMinutesLimit: n));
                      },
                    ),
                  ],
                ),
              ),
              const Divider(),
              const SmartOfflineSection(),
              const Divider(),
              const ListTile(
                title: Text('Cách ghi nhận đã đọc'),
                subtitle: Text(
                  'Android không đọc tab Chrome. Automatic chỉ áp dụng khi Chrome extension (PC) gửi xác nhận theo thời gian dwell bạn đặt.',
                ),
              ),
              RadioGroup<String>(
                groupValue: settings.readingDetection,
                onChanged: (v) {
                  if (v != null) _save(ref, settings.copyWith(readingDetection: v));
                },
                child: const Column(
                  children: [
                    RadioListTile<String>(value: 'manual', title: Text('Thủ công')),
                    RadioListTile<String>(
                      value: 'automatic',
                      title: Text('Tự động (extension PC)'),
                    ),
                    RadioListTile<String>(value: 'askEveryTime', title: Text('Hỏi mỗi lần')),
                  ],
                ),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('AI phân tích metadata đọc'),
                subtitle: const Text('Mặc định bật. Chỉ tên truyện, chapter, notes — không gửi HTML.'),
                value: settings.allowAiMetadata,
                onChanged: (v) => _save(ref, settings.copyWith(allowAiMetadata: v)),
              ),
              SwitchListTile(
                title: const Text('AI phân tích nội dung trang'),
                subtitle: const Text('Mặc định tắt. Không gửi HTML nếu tắt.'),
                value: settings.allowAiPageText,
                onChanged: (v) => _save(ref, settings.copyWith(allowAiPageText: v)),
              ),
              SwitchListTile(
                title: const Text('Dùng Cloud AI'),
                subtitle: const Text(
                  'Mặc định bật, dùng AI miễn phí dựng sẵn, không cần nhập key. Chỉ gửi ghi chú bạn '
                  'đã lưu. Tắt để chỉ dùng AI trên máy. Nhập Endpoint/Key riêng bên dưới nếu muốn. '
                  'App tự fallback local nếu cloud lỗi.',
                ),
                value: settings.allowCloudAi,
                onChanged: (v) => _save(
                  ref,
                  settings.copyWith(
                    allowCloudAi: v,
                    aiProviderId: v ? 'cloud' : 'local',
                  ),
                ),
              ),
              if (settings.allowCloudAi) _CloudAiKeyFields(settings: settings),
              const Divider(),
              SwitchListTile(
                title: const Text('Tự động đồng bộ 2 chiều với Notion'),
                subtitle: const Text(
                  'Tự lấy thay đổi từ Notion về khi mở/quay lại app và vài phút một lần; '
                  'tự đẩy chapter/trạng thái bạn đổi trong app lên Notion. Hai bên cùng sửa '
                  'một chỗ thì lấy bản mới hơn. Không gửi nội dung trang.',
                ),
                value: settings.autoPushNotion,
                onChanged: (v) => _save(ref, settings.copyWith(autoPushNotion: v)),
              ),
              const _NotionSyncNowTile(),
              ListTile(
                leading: const IconChip(icon: Icons.sync, color: Brand.sun),
                title: const Text('Đồng bộ với Notion'),
                subtitle: const Text('Nhập danh sách, rồi đẩy chapter đang đọc trở lại Notion.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const NotionSyncScreen()),
                ),
              ),
              const Divider(),
              const GoogleBackupTile(),
              ListTile(
                leading: const IconChip(icon: Icons.backup_outlined, color: Brand.sky),
                title: const Text('Sao lưu toàn bộ dữ liệu'),
                subtitle: const Text(
                  'Truyện, nhân vật, lịch sử đọc, cảnh đã lưu và vị trí cuộn trong một file JSON. '
                  'Không gồm cài đặt và API key.',
                ),
                onTap: () => _backup(context, ref),
              ),
              ListTile(
                leading: const IconChip(icon: Icons.restore, color: Color(0xFF7CF0C9)),
                title: const Text('Khôi phục từ file sao lưu'),
                subtitle: const Text(
                  'Gộp vào dữ liệu hiện có: mục trùng sẽ lấy bản trong file, mục khác giữ nguyên.',
                ),
                onTap: () => _restore(context, ref),
              ),
              ListTile(
                leading: const IconChip(icon: Icons.system_update_alt, color: Color(0xFFFF9EDB)),
                title: const Text('Kiểm tra cập nhật'),
                subtitle: FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snap) =>
                      Text('Phiên bản hiện tại: ${snap.data?.version ?? '...'} · bản mới lấy từ GitHub Releases'),
                ),
                onTap: () => _checkUpdate(context),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                title: const Text('Xoá lịch sử đọc'),
                subtitle: const Text('Thư viện truyện vẫn giữ nguyên.'),
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (dialog) => AlertDialog(
                      title: const Text('Xoá toàn bộ lịch sử đọc?'),
                      content: const Text('Không thể hoàn tác.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialog, false),
                          child: const Text('Huỷ'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialog, true),
                          child: const Text('Xoá'),
                        ),
                      ],
                    ),
                  );
                  if (ok != true) return;
                  await ref.read(historyRepositoryProvider).deleteAll();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã xoá lịch sử đọc.')),
                    );
                  }
                },
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Quyền riêng tư: app không thu thập lịch sử Chrome. '
                  'Deep link blreader://open?url=... và Share URL là cách hợp lệ trên Android.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _save(WidgetRef ref, UserSettings settings) {
    ref.read(settingsRepositoryProvider).save(settings);
  }
}

class _CloudAiKeyFields extends ConsumerStatefulWidget {
  const _CloudAiKeyFields({required this.settings});

  final UserSettings settings;

  @override
  ConsumerState<_CloudAiKeyFields> createState() => _CloudAiKeyFieldsState();
}

class _CloudAiKeyFieldsState extends ConsumerState<_CloudAiKeyFields> {
  late final _endpointController = TextEditingController(text: widget.settings.cloudAiEndpoint);
  late final _keyController = TextEditingController(text: widget.settings.cloudAiKey);
  late final _modelController = TextEditingController(
    text: widget.settings.aiModel == 'on-device-notes' ? '' : widget.settings.aiModel,
  );
  bool _obscureKey = true;

  @override
  void didUpdateWidget(covariant _CloudAiKeyFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.cloudAiEndpoint != widget.settings.cloudAiEndpoint &&
        _endpointController.text != widget.settings.cloudAiEndpoint) {
      _endpointController.text = widget.settings.cloudAiEndpoint;
    }
    if (oldWidget.settings.cloudAiKey != widget.settings.cloudAiKey &&
        _keyController.text != widget.settings.cloudAiKey) {
      _keyController.text = widget.settings.cloudAiKey;
    }
    final model = widget.settings.aiModel == 'on-device-notes' ? '' : widget.settings.aiModel;
    if (oldWidget.settings.aiModel != widget.settings.aiModel && _modelController.text != model) {
      _modelController.text = model;
    }
  }

  @override
  void dispose() {
    _endpointController.dispose();
    _keyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _pasteInto(
    TextEditingController controller,
    void Function(String) onChanged,
  ) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    controller.text = text;
    onChanged(text);
  }

  void _saveEndpoint(String v) => ref
      .read(settingsRepositoryProvider)
      .save(widget.settings.copyWith(cloudAiEndpoint: v));

  bool _modelsBusy = false;

  /// Asks the provider which models this key can use right now, so you pick
  /// one instead of typing a name that may have been retired.
  Future<void> _pickModel() async {
    final endpoint = _endpointController.text.trim();
    final key = _keyController.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    if (endpoint.isEmpty || key.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('Hãy nhập Endpoint và API Key trước.')));
      return;
    }
    setState(() => _modelsBusy = true);
    List<String> models = const [];
    String? error;
    try {
      models = await fetchAvailableModels(endpoint: endpoint, apiKey: key);
    } on ModelListException catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    setState(() => _modelsBusy = false);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (models.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Nhà cung cấp không trả về model nào cho key này.')),
      );
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (sheetContext, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Chọn model đang hoạt động (${models.length})',
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                children: [
                  for (final m in models)
                    ListTile(
                      title: Text(m),
                      trailing: m == _modelController.text.trim() ? const Icon(Icons.check) : null,
                      onTap: () => Navigator.pop(sheetContext, m),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) {
      _modelController.text = picked;
      _saveModel(picked);
    }
  }

  void _saveKey(String v) =>
      ref.read(settingsRepositoryProvider).save(widget.settings.copyWith(cloudAiKey: v));

  void _saveModel(String v) =>
      ref.read(settingsRepositoryProvider).save(widget.settings.copyWith(aiModel: v));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Preset nhanh', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: CloudAiPreset.all.map((preset) {
              return ActionChip(
                label: Text(preset.name),
                onPressed: () {
                  _endpointController.text = preset.endpoint;
                  _modelController.text = preset.model;
                  ref.read(settingsRepositoryProvider).save(
                        widget.settings.copyWith(
                          cloudAiEndpoint: preset.endpoint,
                          aiModel: preset.model,
                        ),
                      );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(preset.hint)),
                  );
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _endpointController,
            decoration: InputDecoration(
              labelText: 'Endpoint',
              hintText: 'https://api.openai.com/v1/chat/completions',
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: IconButton(
                tooltip: 'Dán từ clipboard',
                icon: const Icon(Icons.paste),
                onPressed: () => _pasteInto(_endpointController, _saveEndpoint),
              ),
            ),
            onChanged: _saveEndpoint,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _keyController,
            obscureText: _obscureKey,
            decoration: InputDecoration(
              labelText: 'API Key',
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Dán từ clipboard',
                    icon: const Icon(Icons.paste),
                    onPressed: () => _pasteInto(_keyController, _saveKey),
                  ),
                  IconButton(
                    tooltip: _obscureKey ? 'Hiện' : 'Ẩn',
                    icon: Icon(_obscureKey ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscureKey = !_obscureKey),
                  ),
                ],
              ),
            ),
            onChanged: _saveKey,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _modelController,
            decoration: const InputDecoration(
              labelText: 'Model',
              hintText: 'gemini-2.5-flash, openai/gpt-oss-20b, gpt-4o-mini...',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: _saveModel,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _modelsBusy ? null : _pickModel,
              icon: _modelsBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.list_alt, size: 18),
              label: const Text('Lấy danh sách model đang hoạt động'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Endpoint phải theo chuẩn OpenAI-compatible "/chat/completions" '
              '(OpenAI, Groq, OpenRouter, hoặc Gemini qua lớp tương thích OpenAI đều dùng được). '
              'Key lưu trên máy bạn, không gửi đi đâu khác ngoài endpoint này.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Đồng bộ Notion ngay": runs the two-way sync on demand and shows what it did.
class _NotionSyncNowTile extends ConsumerStatefulWidget {
  const _NotionSyncNowTile();

  @override
  ConsumerState<_NotionSyncNowTile> createState() => _NotionSyncNowTileState();
}

class _NotionSyncNowTileState extends ConsumerState<_NotionSyncNowTile> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    final result = await ref.read(notionTwoWaySyncProvider).sync();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.ok ? 'Notion: ${result.summary}' : result.summary),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = ref.watch(notionSyncLastResultProvider);
    final subtitle = last == null
        ? 'Lấy thay đổi từ Notion về và đẩy thay đổi trong app lên Notion.'
        : 'Lần gần nhất ${TimeOfDay.fromDateTime(last.at).format(context)}: ${last.summary}';
    return ListTile(
      leading: const IconChip(icon: Icons.sync_alt, color: Color(0xFFC4B5FD)),
      title: const Text('Đồng bộ Notion ngay'),
      subtitle: Text(subtitle),
      trailing: _busy
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : null,
      onTap: _busy ? null : _run,
    );
  }
}