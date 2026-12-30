import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/di/providers.dart';
import '../../domain/ai/ai_service.dart';
import '../../domain/ai/model_list_service.dart';
import '../../domain/models/records.dart';

Future<void> showCloudAiDialog(BuildContext context) => showDialog<void>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final s = ref.watch(settingsProvider).valueOrNull;
          if (s == null) return const SizedBox.shrink();
          return AlertDialog(
            scrollable: true,
            insetPadding: const EdgeInsets.all(16),
            title: const Text('Dịch vụ AI bên ngoài'),
            content: SizedBox(
              width: 420,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Dùng Cloud AI'),
                    subtitle: const Text('Tắt thì chỉ dùng AI trên máy.'),
                    value: s.allowCloudAi,
                    onChanged: (v) => ref.read(settingsRepositoryProvider).save(
                        s.copyWith(allowCloudAi: v, aiProviderId: v ? 'cloud' : 'local')),
                  ),
                  if (s.allowCloudAi) CloudAiKeyFields(settings: s),
                ],
              ),
            ),
            actions: [
              FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Lưu & đóng')),
            ],
          );
        },
      ),
    );

class CloudAiKeyFields extends ConsumerStatefulWidget {
  const CloudAiKeyFields({super.key, required this.settings});

  final UserSettings settings;

  @override
  ConsumerState<CloudAiKeyFields> createState() => _CloudAiKeyFieldsState();
}

class _CloudAiKeyFieldsState extends ConsumerState<CloudAiKeyFields> {
  late final _endpointController = TextEditingController(text: widget.settings.cloudAiEndpoint);
  late final _keyController = TextEditingController(text: widget.settings.cloudAiKey);
  late final _modelController = TextEditingController(
    text: widget.settings.aiModel == 'on-device-notes' ? '' : widget.settings.aiModel,
  );
  bool _obscureKey = true;

  @override
  void didUpdateWidget(covariant CloudAiKeyFields oldWidget) {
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
    _summaryModel.dispose();
    _chatModel.dispose();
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
  Future<void> _pickModel(
      TextEditingController controller, void Function(String) save) async {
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
                      trailing: m == controller.text.trim() ? const Icon(Icons.check) : null,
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
      controller.text = picked;
      save(picked);
    }
  }

  final _summaryModel = TextEditingController();
  final _chatModel = TextEditingController();

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      _summaryModel.text = p.getString('ai_model_summary') ?? '';
      _chatModel.text = p.getString('ai_model_chat') ?? '';
    });
  }

  Future<void> _saveTaskModel(String task, String v) async =>
      (await SharedPreferences.getInstance()).setString('ai_model_$task', v.trim());

  Widget _taskField(String label, String task, TextEditingController controller) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            hintText: 'Để trống = dùng model chung',
            border: const OutlineInputBorder(),
            isDense: true,
            suffixIcon: IconButton(
              tooltip: 'Chọn model',
              icon: const Icon(Icons.list_alt),
              onPressed: _modelsBusy
                  ? null
                  : () => _pickModel(controller, (v) => _saveTaskModel(task, v)),
            ),
          ),
          onChanged: (v) => _saveTaskModel(task, v),
        ),
      );

  void _saveKey(String v) =>
      ref.read(settingsRepositoryProvider).save(widget.settings.copyWith(cloudAiKey: v));

  void _saveModel(String v) =>
      ref.read(settingsRepositoryProvider).save(widget.settings.copyWith(aiModel: v));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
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
                  // Model theo tác vụ của nhà cung cấp cũ không còn dùng được.
                  _summaryModel.clear();
                  _chatModel.clear();
                  _saveTaskModel('summary', '');
                  _saveTaskModel('chat', '');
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
              onPressed: _modelsBusy ? null : () => _pickModel(_modelController, _saveModel),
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
          _taskField('Model cho tóm tắt / recap', 'summary', _summaryModel),
          _taskField('Model cho chat / gợi ý', 'chat', _chatModel),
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