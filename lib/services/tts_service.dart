import 'dart:io';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';

import 'settings.dart';

/// Thin wrapper around flutter_tts. Two jobs:
/// 1) preview a line out loud,
/// 2) `synthesizeToFile` the narration of each scene to its own mp3/caf file
///    so the render pipeline can mux them with images via ffmpeg.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  late final Settings Function() _settings;

  TtsService({required Settings Function() settings}) {
    _settings = settings;
    _tts.setLanguage('bn-IN');
    _tts.awaitSpeakCompletion(true);
  }

  /// Applies the user's voice/rate/pitch picks to the engine before use.
  Future<void> _apply() async {
    final s = _settings();
    await _tts.setSpeechRate(s.speechRate);
    await _tts.setPitch(s.pitch);
    if (s.voiceName != null && s.voiceName!.isNotEmpty) {
      await _tts.setVoice({'name': s.voiceName!});
    }
  }

  /// Bangla narration needs a bn voice; English lines an en voice. We try to
  /// re-use the user's pick if it matches, else first system voice for the tag.
  Future<void> setLanguageFor(String text) async {
    final isBangla = RegExp(r'[\u0980-\u09FF]').hasMatch(text);
    final tag = isBangla ? 'bn' : 'en';
    // getVoices is a getter (no parens!) returning Future<dynamic> List-of-Maps
    final voices = await _tts.getVoices as List<dynamic>? ?? const <dynamic>[];
    Map? pick;
    try {
      for (final v in voices) {
        final m = Map<String, dynamic>.from(v as Map);
        if ((m['locale'] as String? ?? '').toLowerCase().startsWith(tag)) {
          if (m['name'] == _settings().voiceName) {
            pick = m;
            break;
          }
          pick ??= m;
        }
      }
    } catch (_) {/* some platforms return voice objects */}
    final locale = pick?['locale'] as String? ?? 'bn-IN';
    await _tts.setLanguage(locale);
    if (pick != null && _settings().voiceName == null) {
      await _tts.setVoice({'name': pick['name']});
    }
    _apply();
  }

  Future<void> preview(String text) async {
    await setLanguageFor(text);
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();

  /// Synthesizes one scene's narration to <docs>/vm_tts/<fileKey>.mp3.
  /// Returns the absolute path. Falls back to speaking aloud on failure.
  Future<String> synthesizeToFile(String text, String fileKey) async {
    final dir = await getApplicationDocumentsDirectory();
    final cache = Directory('${dir.path}/vm_tts');
    if (!await cache.exists()) await cache.create(recursive: true);
    final f = File('${cache.path}/$fileKey.mp3');
    await setLanguageFor(text);
    final r = await _tts.synthesizeToFile(text, f.path);
    if (r != 1 || !(await f.exists()) || (await f.length()) < 256) {
      throw TtsException('TTS to file failed (code $r)');
    }
    return f.path;
  }
}

class TtsException implements Exception {
  final String msg;
  TtsException(this.msg);
  @override
  String toString() => 'TtsException: $msg';
}
