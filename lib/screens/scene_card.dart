part of 'project_editor_screen.dart';

/// Per-scene editor card: narration (TTS source), overlay text, photo, duration.
class _SceneCard extends StatelessWidget {
  final int index;
  const _SceneCard({required this.index});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final s = c.s;
    final p = c.current!;
    if (index >= p.scenes.length) return const SizedBox.shrink();
    final sc = p.scenes[index];

    return DarkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${s.scLabel} ${index + 1}',
                  style: const TextStyle(
                      color: AppTheme.accent, fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.play_arrow, color: AppTheme.ok),
                onPressed: () =>
                    c.tts.preview(sc.narration),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.danger),
                onPressed: () {
                  p.scenes.removeAt(index);
                  c.saveCurrent();
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: sc.narration),
            onChanged: (v) => sc.narration = v,
            maxLines: 3,
            style: const TextStyle(color: AppTheme.text),
            decoration: InputDecoration(hintText: s.nar),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: sc.onScreenText),
            onChanged: (v) => sc.onScreenText = v,
            maxLines: 1,
            style: const TextStyle(color: AppTheme.text),
            decoration: InputDecoration(hintText: s.tos),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(
                      text: sc.durationSec > 0
                          ? sc.durationSec.toStringAsFixed(1)
                          : ''),
                  onChanged: (v) =>
                      sc.durationSec = double.tryParse(v) ?? 0,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppTheme.text),
                  decoration: InputDecoration(hintText: s.dur),
                ),
              ),
              const SizedBox(width: 8),
              sc.imagePath == null
                  ? OutlinedButton.icon(
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: Text(s.chImg),
                      onPressed: () async {
                        final f = await ImagePicker()
                            .pickImage(source: ImageSource.gallery);
                        if (f != null) sc.imagePath = f.path;
                        c.saveCurrent();
                      },
                    )
                  : Row(children: [
                      TextButton(
                        onPressed: () {
                          sc.imagePath = null;
                          c.saveCurrent();
                        },
                        child: Text(s.rmImg,
                            style:
                                const TextStyle(color: AppTheme.danger)),
                      ),
                    ]),
            ],
          ),
        ],
      ),
    );
  }
}
