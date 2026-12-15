import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/progress_db.dart';
import 'l10n/strings.dart';
import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

class HgApp extends StatefulWidget {
  const HgApp({super.key});

  @override
  State<HgApp> createState() => _HgAppState();
}

class _HgAppState extends State<HgApp> {
  bool _ready = false;
  bool _welcomeSeen = false;
  bool _arabic = true;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final db = ProgressDb.instance;
    final seen = await db.welcomeSeen();
    final ar = await db.uiArabic();
    if (!mounted) return;
    setState(() {
      _welcomeSeen = seen;
      _arabic = ar;
      _ready = true;
    });
  }

  Future<void> _toggleLang() async {
    final next = !_arabic;
    await ProgressDb.instance.setUiArabic(next);
    setState(() => _arabic = next);
  }

  @override
  Widget build(BuildContext context) {
    final s = S(_arabic);
    if (!_ready) {
      return MaterialApp(
        theme: hgTheme(arabic: true),
        locale: const Locale('ar'),
        builder: (context, child) => const Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
      );
    }
    return MaterialApp(
      title: s.t('appName'),
      debugShowCheckedModeBanner: false,
      theme: hgTheme(arabic: _arabic),
      locale: Locale(_arabic ? 'ar' : 'fr'),
      supportedLocales: const [Locale('ar'), Locale('fr')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _welcomeSeen
          ? HomeScreen(s: s, onToggleLang: _toggleLang)
          : WelcomeScreen(
              s: s,
              onContinue: () async {
                await ProgressDb.instance.setWelcomeSeen();
                setState(() => _welcomeSeen = true);
              },
            ),
    );
  }
}
