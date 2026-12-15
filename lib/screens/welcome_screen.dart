import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.s, required this.onContinue});

  final S s;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                s.t('appName'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: HgColors.green,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.t('tagline'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, height: 1.4),
              ),
              const SizedBox(height: 28),
              Text(
                s.t('welcomeBody'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: HgColors.muted,
                ),
              ),
              const Spacer(),
              FilledButton(onPressed: onContinue, child: Text(s.t('ok'))),
              const SizedBox(height: 12),
              Text(
                s.t('notOfficial'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: HgColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
