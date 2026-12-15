import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/strings.dart';
import '../state/app_controller.dart';
import '../widgets/dark_card.dart';

/// Settings: UI language (bn/en), Gemini BYOK key, speech rate/pitch.
/// The key never leaves the phone — it goes to Google directly from here.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final s = c.s;
    final keyCtrl = TextEditingController(text: c.settings.geminiKey);
    return Scaffold(
      appBar: AppBar(title: Text(s.cfg)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DarkCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.lang,
                    style: const TextStyle(
                        color: AppTheme.text, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ToggleButtons(
                  isSelected: [c.settings.bangla, !c.settings.bangla],
                  onPressed: (i) {
                    c.settings.bangla = i == 0;
                    c.saveSettings();
                  },
                  color: AppTheme.textDim,
                  selectedColor: Colors.white,
                  fillColor: AppTheme.accent,
                  borderRadius: BorderRadius.circular(10),
                  children: const [Text('বাংলা'), Text('English')],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DarkCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.key,
                    style: const TextStyle(
                        color: AppTheme.text, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(s.keyHint,
                    style:
                        const TextStyle(color: AppTheme.textDim, fontSize: 12)),
                const SizedBox(height: 8),
                TextField(
                  controller: keyCtrl,
                  obscureText: true,
                  onChanged: (v) {
                    c.settings.geminiKey = v.trim();
                    c.saveSettings();
                  },
                  style: const TextStyle(color: AppTheme.text),
                ),
                const SizedBox(height: 8),
                Text('aistudio.google.com → Get API key',
                    style:
                        const TextStyle(color: AppTheme.textDim, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DarkCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${s.rt}  ${(c.settings.speechRate).toStringAsFixed(2)}',
                    style: const TextStyle(color: AppTheme.text)),
                Slider(
                  value: c.settings.speechRate,
                  min: 0.3,
                  max: 1.0,
                  onChanged: (v) {
                    c.settings.speechRate = v;
                    c.saveSettings();
                  },
                ),
                Text('${s.ptch}  ${(c.settings.pitch).toStringAsFixed(2)}',
                    style: const TextStyle(color: AppTheme.text)),
                Slider(
                  value: c.settings.pitch,
                  min: 0.5,
                  max: 1.5,
                  onChanged: (v) {
                    c.settings.pitch = v;
                    c.saveSettings();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
