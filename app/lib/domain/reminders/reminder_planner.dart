import '../inventory/batch.dart';
import '../inventory/catalog.dart';

enum ReminderKind { soon, expires, checkup }

/// Eine geplante lokale Benachrichtigung. Reine Daten, damit die Planung
/// ohne Plattform getestet werden kann.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.at,
    required this.kind,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime at;
  final ReminderKind kind;
  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder &&
      other.id == id &&
      other.at == at &&
      other.kind == kind &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(id, at, kind, title, body);

  @override
  String toString() => 'PlannedReminder($id, $at, $kind, $title)';
}

/// Plant MHD-Erinnerungen: [leadDays] vor Ablauf und am MHD-Tag, jeweils
/// um [hour] Uhr, pro Tag gebündelt. Dazu ein halbjährlicher Vorrats-Check
/// (1. März und 1. September). Höchstens [max] Einträge, weil iOS nur
/// 64 ausstehende Benachrichtigungen erlaubt.
List<PlannedReminder> planReminders({
  required Iterable<Batch> batches,
  required Catalog catalog,
  required DateTime now,
  int leadDays = 30,
  int hour = 9,
  int max = 40,
}) {
  DateTime at(DateTime day) => DateTime(day.year, day.month, day.day, hour);

  // (Zeitpunkt, Art) → Artikelnamen, ohne Doppelte.
  final groups = <(DateTime, ReminderKind), Set<String>>{};
  void add(DateTime when, ReminderKind kind, String name) {
    if (!when.isAfter(now)) return;
    (groups[(when, kind)] ??= <String>{}).add(name);
  }

  for (final b in batches) {
    final bb = b.bestBefore;
    final item = catalog[b.itemId];
    if (bb == null || item == null || b.quantity <= 0) continue;
    add(
      at(bb.subtract(Duration(days: leadDays))),
      ReminderKind.soon,
      item.name,
    );
    add(at(bb), ReminderKind.expires, item.name);
  }

  final entries = <(DateTime, ReminderKind, String, String)>[
    for (final e in groups.entries)
      (e.key.$1, e.key.$2, _title(e.key.$2, leadDays), _body(e.value)),
  ];
  final checkup = _nextCheckup(now, hour);
  entries.add((
    checkup,
    ReminderKind.checkup,
    'Halbjährlicher Vorrats-Check',
    'Batterien testen, Wasser und MHD prüfen, Notfallrucksack durchsehen.',
  ));

  entries.sort((a, b) {
    final c = a.$1.compareTo(b.$1);
    return c != 0 ? c : a.$2.index.compareTo(b.$2.index);
  });

  return [
    for (var i = 0; i < entries.length && i < max; i++)
      PlannedReminder(
        id: i + 1,
        at: entries[i].$1,
        kind: entries[i].$2,
        title: entries[i].$3,
        body: entries[i].$4,
      ),
  ];
}

String _title(ReminderKind k, int leadDays) => switch (k) {
  ReminderKind.soon => 'MHD in $leadDays Tagen',
  ReminderKind.expires => 'MHD heute erreicht',
  ReminderKind.checkup => 'Vorrats-Check',
};

String _body(Set<String> names) {
  final sorted = names.toList()..sort();
  final shown = sorted.take(3).join(', ');
  final rest = sorted.length - 3;
  final list = rest > 0 ? '$shown und $rest weitere' : shown;
  return '$list. Jetzt verbrauchen und nachkaufen.';
}

DateTime _nextCheckup(DateTime now, int hour) {
  for (var y = now.year; ; y++) {
    for (final m in const [3, 9]) {
      final d = DateTime(y, m, 1, hour);
      if (d.isAfter(now)) return d;
    }
  }
}
