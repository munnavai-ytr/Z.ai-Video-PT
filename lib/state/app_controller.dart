import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import '../core/strings.dart';
import '../models/scene.dart';
import '../models/video_project.dart';
import '../services/ai_service.dart';
import '../services/render_service.dart';
import '../services/settings.dart';
import '../services/tts_service.dart';

/// Single Provider holding app-wide state: settings, projects, current
/// project, render progress. Everything persisted locally; no server calls
/// except the user's own Gemini key.
class AppController extends ChangeNotifier {
  Settings settings = Settings();
  List<VideoProject> projects = [];
  VideoProject? current;
  S get s => S(settings.bangla);

  AiService? _ai;
  late TtsService tts = TtsService(settings: () => settings);
  RenderService? _render;

  double progress = 0;
  String stage = '';
  String? lastVideoPath;

  Future<void> init() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('vm_settings');
    if (raw != null) {
      try {
        settings = Settings.fromJson(
            Map<String, dynamic>.from(decode(raw) as Map));
      } catch (_) {}
    }
    final dir = await projectsDir();
    final files = dir.listSync().whereType<File>().toList();
    final loaded = <VideoProject>[];
    for (final f in files) {
      if (!f.path.endsWith('.json')) continue;
      final p = await VideoProject.tryLoad(f);
      if (p != null) loaded.add(p);
    }
    loaded.sort((a, b) => b.modified.compareTo(a.modified));
    projects = loaded;
    notifyListeners();
  }

  dynamic decode(String raw) => jsonDecode(raw);

  Future<Directory> projectsDir() async {
    final base = await getApplicationDocumentsDirectory();
    final d = Directory('${base.path}/vm_projects');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  Future<Directory> renderDir() async {
    final base = await getApplicationDocumentsDirectory();
    final d = Directory('${base.path}/vm_render');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  Future<void> saveSettings() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('vm_settings', settings.encode());
    notifyListeners();
  }

  // ---------- projects ----------

  Future<void> newProject() async {
    final p = VideoProject.newProject();
    await p.saveTo(await projectsDir());
    projects.insert(0, p);
    current = p;
    notifyListeners();
  }

  Future<void> open(VideoProject p) async {
    current = p;
    notifyListeners();
  }

  Future<void> saveCurrent() async {
    if (current == null) return;
    await current!.saveTo(await projectsDir());
    await _refreshList();
    notifyListeners();
  }

  Future<void> delete(VideoProject p) async {
    final dir = await projectsDir();
    final f = File('${dir.path}/${p.id}.json');
    if (await f.exists()) await f.delete();
    if (current?.id == p.id) current = null;
    await _refreshList();
    notifyListeners();
  }

  Future<void> _refreshList() async {
    final dir = await projectsDir();
    final loaded = <VideoProject>[];
    for (final f in dir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      final p = await VideoProject.tryLoad(f);
      if (p != null) loaded.add(p);
    }
    loaded.sort((a, b) => b.modified.compareTo(a.modified));
    projects = loaded;
  }

  // ---------- render ----------

  Future<String> renderCurrent() async {
    if (current == null) throw RenderException('no project');
    _render ??= RenderService(tts);
    final out = await _render!.renderProject(
      current!,
      await renderDir(),
      (p, stage) {
        progress = p;
        stage = stage;
        notifyListeners();
      },
    );
    lastVideoPath = out;
    notifyListeners();
    return out;
  }

  // ---------- AI ----------

  Future<bool> aiFillScenes(String topic, int n) async {
    _ai ??= AiService(apiKey: () => settings.geminiKey);
    if (!_ai!.hasKey) return false;
    final lines = await _ai!.writeScenes(topic, n);
    final p = current!;
    final start = p.scenes.length;
    for (var i = 0; i < lines.length; i++) {
      p.scenes.add(Scene(id: 's${start + i + 1}', narration: lines[i]));
    }
    notifyListeners();
    return true;
  }
}
