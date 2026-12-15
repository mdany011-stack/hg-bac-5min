import '../models/models.dart';
import 'progress_db.dart';
import 'srs.dart';

class SessionPlanner {
  SessionPlanner._();

  static Future<List<HgCard>> buildQueue(Unit unit, DateTime now) async {
    final cards = unit.allCards;
    final progress = await ProgressDb.instance.progressMap(cards.map((c) => c.id));
    final due = <HgCard>[];
    final fresh = <HgCard>[];
    for (final c in cards) {
      final p = progress[c.id]!;
      if (p.isNew) {
        fresh.add(c);
      } else if (p.dueMs != null && p.dueMs! <= now.millisecondsSinceEpoch) {
        due.add(c);
      }
    }
    due.shuffle();
    final queue = <HgCard>[];
    queue.addAll(due.take(Srs.maxQueue));
    if (queue.length < Srs.targetQueue) {
      final need = (Srs.newPerSession).clamp(0, Srs.targetQueue - queue.length);
      queue.addAll(fresh.take(need));
    }
    if (queue.length < 8) {
      final rest = cards.where((c) => !queue.contains(c)).toList()..shuffle();
      queue.addAll(rest.take(8 - queue.length));
    }
    return queue.take(Srs.maxQueue).toList();
  }
}
