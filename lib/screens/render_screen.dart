import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../core/app_theme.dart';
import '../state/app_controller.dart';

/// Render screen: shows live progress, plays the finished MP4 with
/// video_player, and hands the file to the system share sheet (that's also
/// how "save to gallery" works on both Android and iOS).
class RenderScreen extends StatefulWidget {
  const RenderScreen({super.key});

  @override
  State<RenderScreen> createState() => _RenderScreenState();
}

class _RenderScreenState extends State<RenderScreen> {
  VideoPlayerController? _player;
  String? _error;
  bool _started = false;

  Future<void> _start(AppController c) async {
    if (_started) return;
    _started = true;
    try {
      await c.renderCurrent();
      final path = c.lastVideoPath;
      if (path != null && mounted) {
        _player = VideoPlayerController.file(File(path));
        await _player!.initialize();
        setState(() {});
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final s = c.s;
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _start(c)); // kick render once on first frame
    return Scaffold(
      appBar: AppBar(title: Text(s.rnd)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null) ...[
                Text(s.rndFail,
                    style: const TextStyle(color: AppTheme.danger)),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: SingleChildScrollView(
                      child: Text(_error!,
                          style: const TextStyle(
                              color: AppTheme.textDim, fontSize: 11))),
                ),
              ] else if (_player != null) ...[
                AspectRatio(
                  aspectRatio: _player!.value.aspectRatio,
                  child: VideoPlayer(_player!),
                ),
                const SizedBox(height: 12),
                Text(s.ready,
                    style: const TextStyle(
                        color: AppTheme.ok, fontWeight: FontWeight.w600)),
              ] else ...[
                const CircularProgressIndicator(color: AppTheme.accent),
                const SizedBox(height: 12),
                Text('${s.rng} ${c.stage}',
                    style: const TextStyle(color: AppTheme.textDim)),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: c.progress,
                  color: AppTheme.accent,
                  backgroundColor: AppTheme.surface,
                ),
                const SizedBox(height: 8),
                Text('${(c.progress * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(color: AppTheme.textDim)),
              ],
              const SizedBox(height: 20),
              if (_player != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.share),
                      onPressed: () async {
                        await SharePlus.instance.share(
                          ShareParams(
                            files: [XFile(c.lastVideoPath!)],
                            text: '',
                          ),
                        );
                      },
                      label: Text(s.shr),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: Icon(
                        _player!.value.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      onPressed: () => setState(() {
                        _player!.value.isPlaying
                            ? _player!.pause()
                            : _player!.play();
                      }),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
