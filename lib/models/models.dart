enum Subject { histoire, geo }

enum CardKind { qa, mcq, chain }

class HgCard {
  const HgCard({
    required this.id,
    required this.lessonId,
    required this.unitId,
    required this.front,
    required this.back,
    required this.hint,
    required this.kind,
    required this.annales,
    this.choices = const [],
  });

  final String id;
  final String lessonId;
  final String unitId;
  final String front;
  final String back;
  final String hint;
  final CardKind kind;
  final bool annales;
  final List<String> choices;

  factory HgCard.fromJson(
    Map<String, dynamic> json, {
    required String lessonId,
    required String unitId,
  }) {
    final type = json['type'] as String? ?? 'qa';
    return HgCard(
      id: json['id'] as String,
      lessonId: lessonId,
      unitId: unitId,
      front: json['front'] as String,
      back: json['back'] as String,
      hint: json['hint'] as String? ?? '',
      kind: switch (type) {
        'mcq' => CardKind.mcq,
        'chain' => CardKind.chain,
        _ => CardKind.qa,
      },
      annales: json['annales'] as bool? ?? false,
      choices: ((json['choices'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class Lesson {
  const Lesson({
    required this.id,
    required this.titleAr,
    required this.titleFr,
    required this.cards,
  });

  final String id;
  final String titleAr;
  final String titleFr;
  final List<HgCard> cards;

  factory Lesson.fromJson(Map<String, dynamic> json, String unitId) {
    final id = json['id'] as String;
    final raw = (json['cards'] as List).cast<Map<String, dynamic>>();
    return Lesson(
      id: id,
      titleAr: json['titleAr'] as String,
      titleFr: json['titleFr'] as String? ?? json['titleAr'] as String,
      cards: raw
          .map((c) => HgCard.fromJson(c, lessonId: id, unitId: unitId))
          .toList(),
    );
  }
}

class Unit {
  const Unit({
    required this.id,
    required this.subject,
    required this.titleAr,
    required this.titleFr,
    required this.lessons,
  });

  final String id;
  final Subject subject;
  final String titleAr;
  final String titleFr;
  final List<Lesson> lessons;

  List<HgCard> get allCards =>
      [for (final l in lessons) ...l.cards];

  factory Unit.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final subject = json['subject'] == 'geo' ? Subject.geo : Subject.histoire;
    final raw = (json['lessons'] as List).cast<Map<String, dynamic>>();
    return Unit(
      id: id,
      subject: subject,
      titleAr: json['titleAr'] as String,
      titleFr: json['titleFr'] as String? ?? json['titleAr'] as String,
      lessons: raw.map((l) => Lesson.fromJson(l, id)).toList(),
    );
  }
}

enum Grade { knew, almost, forgot }

class CardProgress {
  CardProgress({
    required this.cardId,
    this.mastery = 0,
    this.intervalDays = 0,
    this.dueMs,
    this.seenCount = 0,
  });

  final String cardId;
  int mastery;
  int intervalDays;
  int? dueMs;
  int seenCount;

  bool get isNew => seenCount == 0;
}

class SessionSnapshot {
  SessionSnapshot({
    required this.unitId,
    required this.queueIds,
    required this.index,
    required this.knew,
    required this.almost,
    required this.forgot,
    required this.startedMs,
  });

  final String unitId;
  final List<String> queueIds;
  int index;
  int knew;
  int almost;
  int forgot;
  final int startedMs;

  Map<String, dynamic> toJson() => {
        'unitId': unitId,
        'queueIds': queueIds,
        'index': index,
        'knew': knew,
        'almost': almost,
        'forgot': forgot,
        'startedMs': startedMs,
      };

  factory SessionSnapshot.fromJson(Map<String, dynamic> json) =>
      SessionSnapshot(
        unitId: json['unitId'] as String,
        queueIds: (json['queueIds'] as List).map((e) => e.toString()).toList(),
        index: json['index'] as int,
        knew: json['knew'] as int,
        almost: json['almost'] as int,
        forgot: json['forgot'] as int,
        startedMs: json['startedMs'] as int,
      );
}
