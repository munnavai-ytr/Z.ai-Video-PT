import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Everything user-configurable: language, Gemini key (BYOK — stays on the
/// phone), voice params. Persisted via SharedPreferences by AppController.
class Settings {
  bool bangla; // UI language
  String geminiKey; // empty = AI features disabled
  double speechRate; // 0.5 default = natural pace
  double pitch; // 1.0
  String? voiceName; // chosen from system TTS voices

  Settings({
    this.bangla = true,
    this.geminiKey = '',
    this.speechRate = 0.5,
    this.pitch = 1.0,
    this.voiceName,
  });

  Map<String, dynamic> toJson() => {
        'bangla': bangla,
        'geminiKey': geminiKey,
        'speechRate': speechRate,
        'pitch': pitch,
        'voiceName': voiceName,
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        bangla: j['bangla'] as bool? ?? true,
        geminiKey: j['geminiKey'] as String? ?? '',
        speechRate: (j['speechRate'] as num?)?.toDouble() ?? 0.5,
        pitch: (j['pitch'] as num?)?.toDouble() ?? 1.0,
        voiceName: j['voiceName'] as String?,
      );

  String encode() => jsonEncode(toJson());
}
