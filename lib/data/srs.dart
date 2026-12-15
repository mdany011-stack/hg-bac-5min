import '../models/models.dart';

/// Simplified SM-2 steps from the product plan: 1 / 3 / 7 / 16 days.
class Srs {
  Srs._();

  static const steps = [1, 3, 7, 16];
  static const sessionMinutes = 5;
  static const targetQueue = 10;
  static const maxQueue = 12;
  static const newPerSession = 3;

  static void apply(CardProgress p, Grade grade, DateTime now) {
    p.seenCount += 1;
    switch (grade) {
      case Grade.forgot:
        p.mastery = 0;
        p.intervalDays = 1;
        break;
      case Grade.almost:
        p.mastery = (p.mastery + 1).clamp(0, 3);
        p.intervalDays = 1;
        break;
      case Grade.knew:
        p.mastery = (p.mastery + 1).clamp(0, 5);
        final idx = (p.mastery - 1).clamp(0, steps.length - 1);
        p.intervalDays = steps[idx];
        break;
    }
    p.dueMs = now
        .add(Duration(days: p.intervalDays))
        .millisecondsSinceEpoch;
  }
}
