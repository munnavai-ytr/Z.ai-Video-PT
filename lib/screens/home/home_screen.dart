import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../state/app_controller.dart';
import '../project_editor_screen.dart';
import '../settings_screen.dart';
import '../../widgets/dark_card.dart';

/// Home: app title, "new project" CTA, project list. Nothing else — MVP.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final s = c.s;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: c.projects.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(s.emptyP, style: const TextStyle(color: AppTheme.textDim)),
                  const SizedBox(height: 12),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: c.projects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = c.projects[i];
                return DarkCard(
                  onTap: () async {
                    await c.open(p);
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProjectEditorScreen()),
                      );
                    }
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.title.isEmpty ? '—' : p.title,
                              style: const TextStyle(
                                color: AppTheme.text,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${p.scenes.length} ${s.scs}',
                              style: const TextStyle(
                                  color: AppTheme.textDim, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppTheme.danger),
                        onPressed: () async {
                          final sure = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: AppTheme.surface,
                              title: Text(s.confirmDel),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: Text(s.ccl)),
                                TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: Text(s.del)),
                              ],
                            ),
                          );
                          if (sure == true) await c.delete(p);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accent,
        foregroundColor: Colors.white,
        onPressed: () async {
          await c.newProject();
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProjectEditorScreen()),
            );
          }
        },
        label: Text(s.newProj),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
