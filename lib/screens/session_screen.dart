import 'dart:async';

import 'package:flutter/material.dart';

import '../data/progress_db.dart';
import '../data/session_planner.dart';
import '../data/srs.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme.dart';
import 'session_end_screen.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({
    super.key,
    required this.s,
    required this.unit,
    this.resume = false,
  });

  final S s;
  final Unit unit;
  final bool resume;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  List<HgCard> _queue = const [];
  SessionSnapshot? _snap;
  bool _revealed = false;
  bool _loading = true;
  Timer? _timer;
  int _remainSec = Srs.sessionMinutes * 60;
  Map<String, CardProgress> _progress = {};

  @override
  void initState() {
    super.initState();
    _boot();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _boot() async {
    final db = ProgressDb.instance;
    final now = DateTime.now();
    SessionSnapshot? snap;
    List<HgCard> queue;
    if (widget.resume) {
      snap = await db.loadSession();
    }
    if (snap != null && snap.unitId == widget.unit.id && snap.queueIds.isNotEmpty) {
      final byId = {for (final c in widget.unit.allCards) c.id: c};
      queue = [
        for (final id in snap.queueIds)
          if (byId[id] != null) byId[id]!,
      ];
      final elapsed = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(snap.startedMs),
      );
      _remainSec = (Srs.sessionMinutes * 60 - elapsed.inSeconds)
          .clamp(30, Srs.sessionMinutes * 60);
    } else {
      queue = await SessionPlanner.buildQueue(widget.unit, now);
      snap = SessionSnapshot(
        unitId: widget.unit.id,
        queueIds: queue.map((c) => c.id).toList(),
        index: 0,
        knew: 0,
        almost: 0,
        forgot: 0,
        startedMs: now.millisecondsSinceEpoch,
      );
      await db.saveSession(snap);
    }
    final prog = await db.progressMap(queue.map((c) => c.id));
    if (!mounted) return;
    setState(() {
      _queue = queue;
      _snap = snap;
      _progress = prog;
      _loading = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remainSec = (_remainSec - 1).clamp(0, Srs.sessionMinutes * 60);
      });
      if (_remainSec <= 0) {
        _finish();
      }
    });
  }

  HgCard? get _card {
    final s = _snap;
    if (s == null || _queue.isEmpty) return null;
    if (s.index >= _queue.length) return null;
    return _queue[s.index];
  }

  Future<void> _persist() async {
    final s = _snap;
    if (s == null) return;
    await ProgressDb.instance.saveSession(s);
  }

  Future<void> _grade(Grade g) async {
    final card = _card;
    final snap = _snap;
    if (card == null || snap == null) return;
    final p = _progress[card.id] ?? CardProgress(cardId: card.id);
    Srs.apply(p, g, DateTime.now());
    _progress[card.id] = p;
    await ProgressDb.instance.saveProgress(p);
    switch (g) {
      case Grade.knew:
        snap.knew += 1;
      case Grade.almost:
        snap.almost += 1;
      case Grade.forgot:
        snap.forgot += 1;
    }
    snap.index += 1;
    _revealed = false;
    if (snap.index >= _queue.length) {
      await _finish();
      return;
    }
    await _persist();
    setState(() {});
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final snap = _snap;
    await ProgressDb.instance.saveSession(null);
    await ProgressDb.instance.bumpStreak(DateTime.now());
    if (!mounted) return;
    final nextDays = _progress.values
        .map((p) => p.intervalDays)
        .where((d) => d > 0)
        .fold<int>(1, (a, b) => a < b ? a : b);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => SessionEndScreen(
          s: widget.s,
          knew: snap?.knew ?? 0,
          almost: snap?.almost ?? 0,
          forgot: snap?.forgot ?? 0,
          nextReviewDays: nextDays,
        ),
      ),
    );
  }

  String _clock() {
    final m = (_remainSec ~/ 60).toString().padLeft(2, '0');
    final sec = (_remainSec % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final card = _card;
    final snap = _snap;
    if (card == null || snap == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.t('sessionToday'))),
        body: Center(child: Text(s.t('unitDone'))),
      );
    }
    final p = _progress[card.id];
    final lesson = widget.unit.lessons.firstWhere(
      (l) => l.id == card.lessonId,
      orElse: () => widget.unit.lessons.first,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('sessionToday')),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _clock(),
                style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${s.ar ? lesson.titleAr : lesson.titleFr} · ${snap.index + 1}/${_queue.length}',
              style: const TextStyle(color: HgColors.muted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (p?.isNew == true) _chip(s.t('newCard')),
                if (p != null && !p.isNew) _chip(s.t('due')),
                if (card.annales) _chip(s.t('oftenExam'), accent: true),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: HgColors.cream,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        card.front,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800, height: 1.4),
                      ),
                      if (_revealed) ...[
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 12),
                        Text(
                          card.back,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, height: 1.45),
                        ),
                        if (card.hint.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            card.hint,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 14, color: HgColors.muted, height: 1.4),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!_revealed)
              FilledButton(
                onPressed: () => setState(() => _revealed = true),
                child: Text(s.t('showAnswer')),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _gradeBtn(s.t('forgot'), const Color(0xFF8A3A3A), Grade.forgot),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _gradeBtn(s.t('almost'), HgColors.terracotta, Grade.almost),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _gradeBtn(s.t('knew'), HgColors.greenMid, Grade.knew),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, {bool accent = false}) {
    return Chip(
      label: Text(label),
      backgroundColor: accent ? const Color(0xFFFFE6D6) : HgColors.cream,
      side: BorderSide(
        color: accent ? HgColors.terracotta : HgColors.green.withValues(alpha: 0.2),
      ),
    );
  }

  Widget _gradeBtn(String label, Color color, Grade g) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size.fromHeight(64),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
      ),
      onPressed: () => _grade(g),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
