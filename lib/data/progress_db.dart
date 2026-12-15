import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class ProgressDb {
  ProgressDb._();
  static final ProgressDb instance = ProgressDb._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'hg5min_progress.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (d, _) async {
        await d.execute('''
CREATE TABLE card_progress (
  card_id TEXT PRIMARY KEY,
  mastery INTEGER NOT NULL DEFAULT 0,
  interval_days INTEGER NOT NULL DEFAULT 0,
  due_ms INTEGER,
  seen_count INTEGER NOT NULL DEFAULT 0
)''');
        await d.execute('''
CREATE TABLE meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
)''');
      },
    );
    return _db!;
  }

  Future<String?> meta(String key) async {
    final rows = await (await db).query(
      'meta',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<void> setMeta(String key, String value) async {
    await (await db).insert(
      'meta',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<bool> welcomeSeen() async => (await meta('welcome_seen')) == '1';

  Future<void> setWelcomeSeen() => setMeta('welcome_seen', '1');

  Future<bool> uiArabic() async => (await meta('ui_lang')) != 'fr';

  Future<void> setUiArabic(bool ar) => setMeta('ui_lang', ar ? 'ar' : 'fr');

  Future<CardProgress> progressFor(String cardId) async {
    final rows = await (await db).query(
      'card_progress',
      where: 'card_id = ?',
      whereArgs: [cardId],
      limit: 1,
    );
    if (rows.isEmpty) return CardProgress(cardId: cardId);
    final r = rows.first;
    return CardProgress(
      cardId: cardId,
      mastery: r['mastery'] as int,
      intervalDays: r['interval_days'] as int,
      dueMs: r['due_ms'] as int?,
      seenCount: r['seen_count'] as int,
    );
  }

  Future<Map<String, CardProgress>> progressMap(Iterable<String> ids) async {
    final out = <String, CardProgress>{};
    for (final id in ids) {
      out[id] = await progressFor(id);
    }
    return out;
  }

  Future<void> saveProgress(CardProgress p) async {
    await (await db).insert(
      'card_progress',
      {
        'card_id': p.cardId,
        'mastery': p.mastery,
        'interval_days': p.intervalDays,
        'due_ms': p.dueMs,
        'seen_count': p.seenCount,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> seenInUnit(List<String> cardIds) async {
    if (cardIds.isEmpty) return 0;
    var n = 0;
    for (final id in cardIds) {
      final p = await progressFor(id);
      if (p.seenCount > 0) n += 1;
    }
    return n;
  }

  Future<int> streak() async {
    final v = await meta('streak');
    return int.tryParse(v ?? '0') ?? 0;
  }

  Future<void> bumpStreak(DateTime now) async {
    final last = await meta('last_session_day');
    final today =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (last == today) return;
    var s = await streak();
    if (last == null) {
      s = 1;
    } else {
      final prev = DateTime.tryParse(last);
      if (prev != null && now.difference(prev).inDays == 1) {
        s += 1;
      } else {
        s = 1;
      }
    }
    await setMeta('streak', '$s');
    await setMeta('last_session_day', today);
  }

  Future<int> daysSinceLastSession(DateTime now) async {
    final last = await meta('last_session_day');
    if (last == null) return 0;
    final prev = DateTime.tryParse(last);
    if (prev == null) return 0;
    return now.difference(DateTime(prev.year, prev.month, prev.day)).inDays;
  }

  Future<SessionSnapshot?> loadSession() async {
    final raw = await meta('open_session');
    if (raw == null || raw.isEmpty) return null;
    return SessionSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSession(SessionSnapshot? s) async {
    if (s == null) {
      await setMeta('open_session', '');
      return;
    }
    await setMeta('open_session', jsonEncode(s.toJson()));
  }
}
