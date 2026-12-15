import 'package:bl_reading_manager/domain/ai/ai_service.dart';
import 'package:bl_reading_manager/presentation/library/story_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingCloud implements AIProvider {
  @override
  String get id => 'cloud';

  Future<AIAnswer> _fail() async =>
      const AIAnswer(text: 'Cloud AI lỗi (401): API key không hợp lệ.', providerId: 'cloud');

  @override
  Future<AIAnswer> generateSummary(AIContext context) => _fail();
  @override
  Future<AIAnswer> generateRecap(AIContext context) => _fail();
  @override
  Future<AIAnswer> extractCharacters(AIContext context) => _fail();
  @override
  Future<AIAnswer> detectChapter(AIContext context) => _fail();
  @override
  Future<AIAnswer> answerQuestion(AIContext context) => _fail();
  @override
  Future<AIAnswer> generateReadingSuggestion(AIContext context) => _fail();
}

void main() {
  const ctx = AIContext(
    story: 'Story A',
    currentChapter: 20,
    spoilerBoundary: 20,
    readChapters: [20],
    notes: 'Văn An gặp Lệ.',
  );

  test('cloud provider falls back to local when not configured', () {
    final service = AIService({
      'local': LocalAIProvider(),
      'cloud': CloudAIProvider(endpoint: '', apiKey: null, model: 'on-device-notes'),
    });

    expect(service.provider('cloud').id, 'local');
  });

  test('on-device-notes is not treated as a cloud model', () {
    final service = AIService({
      'local': LocalAIProvider(),
      'cloud': CloudAIProvider(
        endpoint: 'https://api.groq.com/openai/v1/chat/completions',
        apiKey: 'sk-test',
        model: 'on-device-notes',
      ),
    });
    expect(service.provider('cloud').id, 'local');
  });

  test('run() falls back to local when cloud returns an error', () async {
    final service = AIService({
      'local': LocalAIProvider(),
      'cloud': _FailingCloud(),
    });
    final answer = await service.run('cloud', (p) => p.generateReadingSuggestion(ctx));
    expect(answer.usedFallback, isTrue);
    expect(answer.text, contains('Tiếp tục'));
    expect(answer.looksLikeFailure, isFalse);
  });

  test('extractChatContent supports OpenAI list content parts', () {
    const body = '''
{"choices":[{"message":{"content":[{"type":"text","text":"Recap ngan"}]}}]}
''';
    expect(extractChatContent(body), 'Recap ngan');
  });

  test('AI error messages are not treated as character names', () {
    final names = extractCharacterNamesFromAi(
      'Khong goi duoc Cloud AI: TimeoutException after 0:00:30.000000\n'
      'Alice\n'
      '- Bob\n'
      'Khong tim thay',
    );

    expect(names, ['Alice', 'Bob']);
  });

  test('local AI extracts names from notes when no stored characters exist', () async {
    final provider = LocalAIProvider();
    final answer = await provider.extractCharacters(
      const AIContext(
        story: 'Bản Giao Hưởng Của Họa Sĩ',
        currentChapter: 8,
        spoilerBoundary: 8,
        readChapters: [1, 2, 3, 4, 5, 6, 7, 8],
        notes: 'Văn An và Lệ gặp nhau ở quán cà phê. Long là người bạn cũ của Văn An.',
      ),
    );

    expect(answer.text, contains('Văn An'));
    expect(answer.text, contains('Lệ'));
    expect(answer.text, contains('Long'));
  });

  test('spoiler questions are blocked before cloud', () async {
    final provider = CloudAIProvider(endpoint: '', apiKey: 'x', model: 'm');
    final answer = await provider.answerQuestion(
      const AIContext(
        story: 'A',
        currentChapter: 10,
        spoilerBoundary: 10,
        readChapters: [10],
        userQuestion: 'chapter 25 diễn ra thế nào?',
      ),
    );
    expect(answer.blocked, isTrue);
    expect(answer.text, contains('chưa đọc'));
  });
}
