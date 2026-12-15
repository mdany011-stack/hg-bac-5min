import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/end_banner_ad.dart';

class SessionEndScreen extends StatelessWidget {
  const SessionEndScreen({
    super.key,
    required this.s,
    required this.knew,
    required this.almost,
    required this.forgot,
    required this.nextReviewDays,
  });

  final S s;
  final int knew;
  final int almost;
  final int forgot;
  final int nextReviewDays;

  @override
  Widget build(BuildContext context) {
    final total = knew + almost + forgot;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('endTitle'))),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(s.t('endTitle'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(s.t('unitDone'), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                _row(s.t('knew'), '$knew', HgColors.greenMid),
                _row(s.t('almost'), '$almost', HgColors.terracotta),
                _row(s.t('forgot'), '$forgot', const Color(0xFF8A3A3A)),
                const SizedBox(height: 12),
                Text(
                  '${s.t('score')} · $total',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                Text(
                  s.reviewIn(nextReviewDays),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: HgColors.muted),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(s.t('close')),
                ),
              ],
            ),
          ),
          const EndBannerAd(),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _row(String label, String n, Color c) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: HgColors.cream,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
            Text(n,
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: c)),
          ],
        ),
      ),
    );
  }
}
