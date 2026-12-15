import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.s,
    required this.onToggleLang,
  });

  final S s;
  final VoidCallback onToggleLang;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(s.t('language'), style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(s.t('arabic'))),
              ButtonSegment(value: false, label: Text(s.t('french'))),
            ],
            selected: {s.ar},
            onSelectionChanged: (_) => onToggleLang(),
          ),
          const SizedBox(height: 28),
          Text(s.t('privacyTitle'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          const SizedBox(height: 8),
          Text(s.t('privacyBody'), style: const TextStyle(height: 1.45)),
          const SizedBox(height: 16),
          Text(s.t('adsNote'), style: const TextStyle(height: 1.45)),
          const SizedBox(height: 16),
          Text(s.t('notOfficial'),
              style: const TextStyle(fontSize: 13, color: HgColors.muted, height: 1.4)),
          const SizedBox(height: 24),
          Text(s.t('publisher'),
              style: const TextStyle(fontSize: 13, color: HgColors.muted)),
        ],
      ),
    );
  }
}
