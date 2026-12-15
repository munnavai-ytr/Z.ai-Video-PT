import 'dart:convert';

import 'package:http/http.dart' as http;

/// Gemini BYOK (bring-your-own-key): the user's key stays on the phone, the
/// app talks to Google directly, we run zero servers.
class AiService {
  final String Function() _key;
  static const _model = 'gemini-2.0-flash';

  AiService({required String Function() apiKey}) : _key = apiKey;

  bool get hasKey => _key().isNotEmpty;

  /// Turns a topic like "ধান চাষ" into N narration-ready scene lines.
  Future<List<String>> writeScenes(String topic, int n) async {
    final key = _key();
    if (key.isEmpty) throw AiException('no API key');
    final langHint = RegExp(r'[\u0980-\u09FF]').hasMatch(topic)
        ? 'Write in Bangla (বাংলা).'
        : 'Write in English.';
    final prompt = 'You are writing a short voiceover script for a '
        '$n-scene video about: "$topic". $langHint '
        'Return ONLY a JSON array of exactly $n strings, each 1-2 sentences, '
        'plain text, no numbering, no markdown.';
    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/$_model:'
        'generateContent?key=$key');
    final res = await http.post(
      uri,
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ]
      }),
    );
    if (res.statusCode != 200) {
      throw AiException('Gemini ${res.statusCode}: ${res.body}');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final parts =
        ((data['candidates'] as List?)?[0] as Map?)?['content']?['parts']
            as List? ??
        const [];
    final text = parts.isNotEmpty
        ? ((parts[0] as Map)['text'] as String? ?? '')
        : '';
    // Model may wrap in ```json fences — strip before parsing.
    final cleaned = text.trim().replaceAll('```json', '').replaceAll('```', '');
    final List<dynamic> arr;
    try {
      arr = jsonDecode(cleaned) as List<dynamic>;
    } catch (_) {
      throw AiException('unparseable script: $text');
    }
    return [for (final s in arr) (s as String).trim()].take(n).toList();
  }
}

class AiException implements Exception {
  final String msg;
  AiException(this.msg);
  @override
  String toString() => 'AiException: $msg';
}
