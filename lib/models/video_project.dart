import 'dart:convert';
import 'dart:io';

import 'scene.dart';

/// A whole video: title + ordered scenes. Persists as JSON in the app
/// documents dir so the project survives app restarts without any server.
class VideoProject {
  String id;
  String title;
  DateTime created;
  DateTime modified;
  List<Scene> scenes;

  VideoProject({
    required this.id,
    required this.title,
    required this.created,
    required this.modified,
    required this.scenes,
  });

  VideoProject.newProject()
      : id = DateTime.now().millisecondsSinceEpoch.toString(),
        title = '',
        created = DateTime.now(),
        modified = DateTime.now(),
        scenes = [Scene(id: 's1', narration: '')];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'created': created.toIso8601String(),
        'modified': modified.toIso8601String(),
        'scenes': [for (final s in scenes) s.toJson()],
      };

  factory VideoProject.fromJson(Map<String, dynamic> j) => VideoProject(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        created: DateTime.tryParse(j['created'] as String? ?? '') ??
            DateTime.now(),
        modified: DateTime.tryParse(j['modified'] as String? ?? '') ??
            DateTime.now(),
        scenes: [
          for (final s in (j['scenes'] as List? ?? const []))
            Scene.fromJson(Map<String, dynamic>.from(s as Map)),
        ],
      );

  /// Serializes and writes <dir>/<id>.json; appends .tmp then renames so a
  /// crash mid-write can never corrupt the saved project.
  Future<void> saveTo(Directory dir) async {
    modified = DateTime.now();
    final tmp = File('${dir.path}/${id}~');
    final dst = File('${dir.path}/${id}.json');
    await tmp.writeAsString(jsonEncode(toJson()));
    if (await dst.exists()) await dst.delete();
    await tmp.rename(dst.path);
  }

  static Future<VideoProject?> tryLoad(File f) async {
    try {
      return VideoProject.fromJson(
          Map<String, dynamic>.from(await readJson(f)));
    } catch (_) {
      return null;
    }
  }

  static dynamic readJson(File f) => jsonDecode(f.readAsStringSync());
}
