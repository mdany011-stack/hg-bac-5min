import 'package:flutter/material.dart';

import '../data/content_repository.dart';
import '../data/progress_db.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme.dart';
import 'session_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.s,
    required this.onToggleLang,
  });

  final S s;
  final VoidCallback onToggleLang;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Unit> _units = const [];
  int _streak = 0;
  Map<String, double> _progress = {};
  SessionSnapshot? _open;
  bool _away = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final units = await ContentRepository.instance.units();
    final db = ProgressDb.instance;
    final streak = await db.streak();
    final open = await db.loadSession();
    final days = await db.daysSinceLastSession(DateTime.now());
    final prog = <String, double>{};
    for (final u in units) {
      final ids = u.allCards.map((c) => c.id).toList();
      final seen = await db.seenInUnit(ids);
      prog[u.id] = ids.isEmpty ? 0 : seen / ids.length;
    }
    if (!mounted) return;
    setState(() {
      _units = units;
      _streak = streak;
      _progress = prog;
      _open = open;
      _away = days >= 7;
    });
  }

  Unit? _unit(Subject s) {
    for (final u in _units) {
      if (u.subject == s) return u;
    }
    return null;
  }

  Future<void> _openUnit(Unit unit, {bool resume = false}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SessionScreen(
          s: widget.s,
          unit: unit,
          resume: resume,
        ),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final hist = _unit(Subject.histoire);
    final geo = _unit(Subject.geo);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('appName')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    s: s,
                    onToggleLang: widget.onToggleLang,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(s.t('sessionToday'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(s.t('tagline')),
            if (_away) ...[
              const SizedBox(height: 12),
              Text(s.t('gentleReturn'),
                  style: const TextStyle(color: HgColors.terracotta, fontSize: 16)),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                _stat(s.t('streak'), '$_streak'),
                const SizedBox(width: 12),
                _stat('5 ${s.t('minutes')}', s.t('offline')),
              ],
            ),
            if (_open != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final u = _units.firstWhere((e) => e.id == _open!.unitId);
                  await _openUnit(u, resume: true);
                },
                child: Text(s.t('resumeSession')),
              ),
            ],
            const SizedBox(height: 28),
            Text(s.t('chooseSubject'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            if (hist != null)
              _subjectCard(
                title: s.t('histoire'),
                subtitle: s.ar ? hist.titleAr : hist.titleFr,
                progress: _progress[hist.id] ?? 0,
                count: hist.allCards.length,
                onTap: () => _openUnit(hist),
              ),
            const SizedBox(height: 12),
            if (geo != null)
              _subjectCard(
                title: s.t('geo'),
                subtitle: s.ar ? geo.titleAr : geo.titleFr,
                progress: _progress[geo.id] ?? 0,
                count: geo.allCards.length,
                onTap: () => _openUnit(geo),
              ),
            const SizedBox(height: 24),
            Text(s.t('notOfficial'),
                style: const TextStyle(fontSize: 12, color: HgColors.muted)),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: HgColors.cream,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: HgColors.green)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: HgColors.muted)),
          ],
        ),
      ),
    );
  }

  Widget _subjectCard({
    required String title,
    required String subtitle,
    required double progress,
    required int count,
    required VoidCallback onTap,
  }) {
    final s = widget.s;
    return Material(
      color: HgColors.cream,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: HgColors.greenMid,
                backgroundColor: HgColors.sand,
              ),
              const SizedBox(height: 8),
              Text(
                '${s.t('progress')} · ${(progress * 100).round()}% · $count ${s.t('cards')}',
                style: const TextStyle(color: HgColors.muted),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: onTap, child: Text(s.t('startSession'))),
            ],
          ),
        ),
      ),
    );
  }
}
