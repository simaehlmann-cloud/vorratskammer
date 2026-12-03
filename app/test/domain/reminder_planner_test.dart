import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/reminders/reminder_planner.dart';

import '../helpers.dart';

void main() {
  final catalog = loadTestAppData().catalog;
  final now = DateTime(2026, 12, 3, 12);

  Batch b(String id, String item, DateTime? bb, {double q = 1}) =>
      Batch(id: id, itemId: item, quantity: q, bestBefore: bb);

  test('30 Tage vorher und am MHD-Tag um 9 Uhr, plus Vorrats-Check', () {
    final r = planReminders(
      batches: [b('1', 'pasta_500', DateTime(2027, 2, 15))],
      catalog: catalog,
      now: now,
    );
    expect(r.map((e) => (e.at, e.kind)), [
      (DateTime(2027, 1, 16, 9), ReminderKind.soon),
      (DateTime(2027, 2, 15, 9), ReminderKind.expires),
      (DateTime(2027, 3, 1, 9), ReminderKind.checkup),
    ]);
    expect(r.first.title, 'MHD in 30 Tagen');
    expect(r.first.body, startsWith('Nudeln 500 g.'));
    expect(r.map((e) => e.id), [1, 2, 3]);
  });

  test('gleicher Tag wird gebündelt, Namen ohne Doppelte, max. 3 genannt', () {
    final d = DateTime(2027, 6, 1);
    final r = planReminders(
      batches: [
        b('1', 'pasta_500', d),
        b('2', 'pasta_500', d),
        b('3', 'rice_500', d),
        b('4', 'beans_400', d),
        b('5', 'stew_800', d),
        b('6', 'oats_500', d),
      ],
      catalog: catalog,
      now: now,
    );
    final expires = r.where((e) => e.kind == ReminderKind.expires).single;
    // 6 Chargen, 5 verschiedene Artikel, alphabetisch, 3 genannt.
    expect(
      expires.body,
      'Bohnen-Konserve 400 g, Eintopf-Konserve 800 g, Haferflocken 500 g '
      'und 2 weitere. Jetzt verbrauchen und nachkaufen.',
    );
  });

  test('Vergangenes, ohne MHD, Menge 0 und unbekannte Artikel entfallen', () {
    final r = planReminders(
      batches: [
        b('1', 'pasta_500', DateTime(2026, 12, 10)), // nur noch MHD-Tag
        b('2', 'rice_500', DateTime(2026, 11, 1)), // abgelaufen
        b('3', 'oats_500', null),
        b('4', 'beans_400', DateTime(2027, 5, 1), q: 0),
        b('5', 'gibt_es_nicht', DateTime(2027, 5, 1)),
      ],
      catalog: catalog,
      now: now,
    );
    expect(r.map((e) => e.kind), [ReminderKind.expires, ReminderKind.checkup]);
    expect(r.first.at, DateTime(2026, 12, 10, 9));
  });

  test('am MHD-Tag nach 9 Uhr: keine Erinnerung mehr für heute', () {
    final r = planReminders(
      batches: [b('1', 'pasta_500', DateTime(2026, 12, 3))],
      catalog: catalog,
      now: now,
    );
    expect(r.map((e) => e.kind), [ReminderKind.checkup]);
  });

  test('Vorrats-Check: nächster 1. März oder 1. September', () {
    List<DateTime> checkup(DateTime n) => [
      for (final e in planReminders(batches: [], catalog: catalog, now: n))
        e.at,
    ];
    expect(checkup(DateTime(2027, 3, 1, 8)), [DateTime(2027, 3, 1, 9)]);
    expect(checkup(DateTime(2027, 3, 1, 10)), [DateTime(2027, 9, 1, 9)]);
    expect(checkup(DateTime(2027, 10, 1)), [DateTime(2028, 3, 1, 9)]);
  });

  test('höchstens max Einträge, nach Zeit sortiert', () {
    final r = planReminders(
      batches: [
        for (var i = 0; i < 60; i++)
          b('$i', 'pasta_500', DateTime(2027, 1, 1).add(Duration(days: i))),
      ],
      catalog: catalog,
      now: now,
    );
    expect(r.length, 40);
    for (var i = 1; i < r.length; i++) {
      expect(r[i].at.isBefore(r[i - 1].at), isFalse);
    }
  });
}
