import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_data.dart';
import '../domain/calculation/supply_calculator.dart';
import '../domain/household/household.dart';
import '../domain/inventory/batch.dart';
import '../domain/scenarios/scenario.dart';

/// Stammdaten (Standard + Katalog). In Tests per Override ersetzbar.
final appDataProvider = FutureProvider<AppData>(
  (ref) => AppData.load(rootBundle),
);

/// Heutiges Datum. In Tests per Override fixierbar.
final todayProvider = Provider<DateTime>((ref) => DateTime.now());

class HouseholdNotifier extends Notifier<Household> {
  @override
  Household build() => const Household();

  void update(Household Function(Household) change) => state = change(state);
}

final householdProvider = NotifierProvider<HouseholdNotifier, Household>(
  HouseholdNotifier.new,
);

class ScenarioNotifier extends Notifier<Scenario> {
  @override
  Scenario build() => Scenario.standard;

  void select(Scenario s) => state = s;
}

final scenarioProvider = NotifierProvider<ScenarioNotifier, Scenario>(
  ScenarioNotifier.new,
);

/// Bestand als Liste von Chargen. Phase 0 hält ihn nur im Speicher;
/// Persistenz (drift/SQLite) folgt in Phase 1.
class InventoryNotifier extends Notifier<List<Batch>> {
  int _seq = 0;

  @override
  List<Batch> build() => const [];

  String _newId() => 'b${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  /// Ändert die Menge eines Artikels um [delta]. Zugänge landen in der
  /// Charge ohne MHD (oder einer neuen), damit sie nie versehentlich einer
  /// abgelaufenen Charge zugeschlagen werden. Abgänge werden von der zuerst
  /// ablaufenden Charge abgezogen (First-Expired-First-Out).
  void adjust(String itemId, double delta) {
    if (delta == 0) return;
    final mine = state.where((b) => b.itemId == itemId).toList();
    final others = state.where((b) => b.itemId != itemId).toList();

    if (delta > 0) {
      final i = mine.indexWhere((b) => b.bestBefore == null);
      if (i < 0) {
        mine.add(Batch(id: _newId(), itemId: itemId, quantity: delta));
      } else {
        mine[i] = mine[i].copyWith(quantity: mine[i].quantity + delta);
      }
    } else {
      var remaining = -delta;
      mine.sort(_byExpiry);
      for (var i = 0; i < mine.length && remaining > 0; i++) {
        final take = remaining < mine[i].quantity
            ? remaining
            : mine[i].quantity;
        mine[i] = mine[i].copyWith(quantity: mine[i].quantity - take);
        remaining -= take;
      }
      mine.removeWhere((b) => b.quantity <= 0);
    }
    state = [...others, ...mine];
  }

  void clear() => state = const [];

  /// Beispielvorrat für Demo und Tests: bewusst mit Lücken, damit
  /// Engpass und Szenario sichtbar werden.
  void loadDemo(DateTime today) {
    Batch b(String id, double q, [int? daysToExpiry]) => Batch(
      id: _newId(),
      itemId: id,
      quantity: q,
      bestBefore: daysToExpiry == null
          ? null
          : today.add(Duration(days: daysToExpiry)),
    );
    state = [
      b('water_bottle_1_5', 12, 400),
      b('pasta_500', 6, 500),
      b('rice_500', 4, 600),
      b('oats_500', 2, 20),
      b('stew_800', 6, 700),
      b('beans_400', 4, -5),
      b('crispbread_250', 3, 200),
      b('flashlight', 1),
      b('candles', 6),
      b('batteries_aa', 8),
      b('first_aid_kit', 1),
      b('toilet_paper', 12),
      b('doc_folder', 1),
    ];
  }

  static int _byExpiry(Batch a, Batch b) {
    final x = a.bestBefore, y = b.bestBefore;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return x.compareTo(y);
  }
}

final inventoryProvider = NotifierProvider<InventoryNotifier, List<Batch>>(
  InventoryNotifier.new,
);

/// Abgeleitetes Ergebnis. `null`, solange die Stammdaten laden.
final supplyResultProvider = Provider<SupplyResult?>((ref) {
  final data = ref.watch(appDataProvider).value;
  if (data == null) return null;
  return SupplyCalculator(data.standard, data.catalog).calculate(
    household: ref.watch(householdProvider),
    batches: ref.watch(inventoryProvider),
    scenario: ref.watch(scenarioProvider),
    today: ref.watch(todayProvider),
  );
});

/// Summe aller Chargen eines Artikels.
double quantityOf(List<Batch> batches, String itemId) => batches
    .where((b) => b.itemId == itemId)
    .fold(0.0, (sum, b) => sum + b.quantity);

/// Schlechtester MHD-Status aller Chargen eines Artikels.
BestBeforeStatus worstStatusOf(
  List<Batch> batches,
  String itemId,
  DateTime today,
) {
  var worst = BestBeforeStatus.ok;
  for (final b in batches.where((b) => b.itemId == itemId)) {
    final s = b.statusOn(today);
    if (s.index > worst.index) worst = s;
  }
  return worst;
}
