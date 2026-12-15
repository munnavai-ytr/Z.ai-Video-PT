/// One scene = one card in the final video: image + voiceover + on-screen text.
class Scene {
  String id;
  String narration; // spoken aloud (TTS)
  String onScreenText; // drawn over the image
  String? imagePath; // picked photo (or null = gradient card)
  double durationSec; // manual override, or null-handled as 0 = auto
  double speechRate;
  double pitch;

  Scene({
    required this.id,
    required this.narration,
    this.onScreenText = '',
    this.imagePath,
    this.durationSec = 0, // 0 = auto from TTS length
    this.speechRate = 1.0,
    this.pitch = 1.0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'narration': narration,
        'onScreenText': onScreenText,
        'imagePath': imagePath,
        'durationSec': durationSec,
        'speechRate': speechRate,
        'pitch': pitch,
      };

  factory Scene.fromJson(Map<String, dynamic> j) => Scene(
        id: j['id'] as String,
        narration: j['narration'] as String? ?? '',
        onScreenText: j['onScreenText'] as String? ?? '',
        imagePath: j['imagePath'] as String?,
        durationSec: (j['durationSec'] as num?)?.toDouble() ?? 0,
        speechRate: (j['speechRate'] as num?)?.toDouble() ?? 1.0,
        pitch: (j['pitch'] as num?)?.toDouble() ?? 1.0,
      );
}
