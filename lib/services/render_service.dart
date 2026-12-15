import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';

import '../models/scene.dart';
import '../models/video_project.dart';
import 'card_renderer.dart';
import 'tts_service.dart';

/// Full render: per scene (card PNG + TTS audio) -> concat -> MP4.
/// Everything happens on-device; nothing leaves the phone.
class RenderService {
  final TtsService tts;
  final SceneCardRenderer cardRenderer = SceneCardRenderer();

  RenderService(this.tts);

  Future<String> renderProject(
    VideoProject project,
    Directory work,
    void Function(double progress, String stage) onProgress,
  ) async {
    final scenes = project.scenes;
    if (scenes.isEmpty) throw RenderException('no scenes');
    final n = scenes.length;
    final concatPaths = StringBuffer();

    for (var i = 0; i < n; i++) {
      final s = scenes[i];
      onProgress((i * 0.8) / n, 'TTS ${i + 1}/$n');
      final audioPath = await tts.synthesizeToFile(
        s.narration,
        'scene_${project.id}_$i',
      );
      final audioSec = await _probeDuration(audioPath);
      final dur = s.durationSec > 0
          ? s.durationSec + 0.3
          : audioSec + 0.8; // tail padding so lines don't butt

      onProgress((i * 0.8 + 0.4) / n, 'card ${i + 1}/$n');
      final imgPath = '${work.path}/card_$i.png';
      await cardRenderer.render(s, imgPath);

      onProgress((i * 0.8 + 0.6) / n, 'clip ${i + 1}/$n');
      final clipPath = '${work.path}/clip_$i.mp4';
      await _run(
        '-y -loop 1 -i "$imgPath" -i "$audioPath" '
        '-t $dur -c:v libx264 -tune stillimage -pix_fmt yuv420p '
        '-r 30 -preset veryfast -crf 23 '
        '-c:a aac -b:a 128k -shortest '
        '-vf "scale=1280:720:force_original_aspect_ratio=decrease,'
        'pad=1280:720:(ow-iw)/2:(oh-ih)/2,setsar=1" '
        '"$clipPath"',
      );
      concatPaths.writeAscii('file \'$clipPath\'\n');
    }

    // concat + faststart so streaming share-sheets start instantly
    final listPath = '${work.path}/list.txt';
    await File(listPath).writeAsString(concatPaths.toString());
    final out = '${work.path}/${project.id}.mp4';
    onProgress(0.85, 'concat');
    await _run(
      '-y -f concat -safe 0 -i "$listPath" '
      '-c copy -movflags +faststart "$out"',
    );
    onProgress(1.0, 'done');
    return out;
  }

  Future<double> _probeDuration(String media) async {
    // ffprobe ships inside ffmpeg_kit binaries on Android/iOS.
    final session = await FFmpegKit.execute(
      '-i "$media" -hide_banner',
    );
    // Not all builds expose ffprobe; fall back to 6s when probing fails.
    final logs = await session.getAllLogs() ?? [];
    final dump = logs.map((l) => l.getMessage() ?? '').join('\n');
    final m = RegExp(r'Duration: (\d+):(\d+):(\d+)\.(\d+)')
        .firstMatch(dump);
    if (m == null) return 6.0;
    return int.parse(m.group(1)!) * 3600.0 +
        int.parse(m.group(2)!) * 60.0 +
        int.parse(m.group(3)!) +
        int.parse(m.group(4)!) / 100.0;
  }

  Future<void> _run(String args) async {
    final session = await FFmpegKit.execute(args);
    final rc = await session.getReturnCode();
    if (!ReturnCode.isSuccess(rc)) {
      final logs = (await session.getAllLogs() ?? [])
          .map((l) => l.getMessage() ?? '')
          .join('\n');
      throw RenderException('ffmpeg failed:\n$logs');
    }
  }
}

class RenderException implements Exception {
  final String msg;
  RenderException(this.msg);
  @override
  String toString() => 'RenderException: $msg';
}
