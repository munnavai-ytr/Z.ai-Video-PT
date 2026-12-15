import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/strings.dart';
import '../models/scene.dart';
import '../state/app_controller.dart';
import '../widgets/dark_card.dart';
import 'render_screen.dart';

part 'scene_card.dart';

/// Editor: title, AI topic helper, scene list. Each scene card edits
/// narration / on-screen text / image / duration inline.
class ProjectEditorScreen extends StatelessWidget {
  const ProjectEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final s = c.s;
    final p = c.current;
    if (p == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(
        title: Text(p.title.isEmpty ? s.scr : p.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up_outlined),
            tooltip: s.pv,
            onPressed: () => c.tts.preview(
                p.scenes.isEmpty ? '' : p.scenes.first.narration),
          ),
          IconButton(
            icon: const Icon(Icons.save_outlined),
            tooltip: s.sv,
            onPressed: () async {
              await c.saveCurrent();
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: TextEditingController(text: p.title),
            onChanged: (v) => p.title = v,
            style: const TextStyle(color: AppTheme.text),
            decoration: InputDecoration(hintText: s.scr),
          ),
          const SizedBox(height: 16),
          _AiBar(c: c, s: s),
          const SizedBox(height: 16),
          for (var i = 0; i < p.scenes.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SceneCard(index: i),
            ),
          DarkCard(
            onTap: () {
              p.scenes.add(Scene(
                  id: 's${p.scenes.length + 1}_${DateTime.now().millisecondsSinceEpoch % 9999}',
                  narration: ''));
              c.saveCurrent();
            },
            child: Row(
              children: [
                const Icon(Icons.add_circle_outline, color: AppTheme.accent),
                const SizedBox(width: 10),
                Text(s.addSc,
                    style: const TextStyle(color: AppTheme.accent)),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentGrad,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RenderScreen()),
        ),
        label: Text(s.rnd),
        icon: const Icon(Icons.movie_filter_outlined),
      ),
    );
  }
}

class _AiBar extends StatelessWidget {
  final AppController c;
  final S s;
  const _AiBar({required this.c, required this.s});

  @override
  Widget build(BuildContext context) {
    final topic = TextEditingController();
    return DarkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.auto_awesome, color: AppTheme.accentGrad),
            const SizedBox(width: 8),
            Text(s.aiScr,
                style: const TextStyle(
                    color: AppTheme.text, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 10),
          TextField(
            controller: topic,
            style: const TextStyle(color: AppTheme.text),
            decoration: InputDecoration(hintText: s.aiScr),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () async {
                if (c.settings.geminiKey.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(c.s.aiKey)));
                  return;
                }
                try {
                  final ok =
                      await c.aiFillScenes(topic.text, 4);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(c.s.aiKey)));
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('$e')));
                  }
                }
              },
              child: Text(s.aiWork),
            ),
          ),
        ],
      ),
    );
  }
}
