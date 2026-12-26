import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../core/format.dart';
import '../data/app_data.dart';
import '../data/open_food_facts/off_client.dart';
import '../data/persistence/app_store.dart';
import '../data/purchase/pro_store.dart';
import '../data/reminders/reminder_scheduler.dart';
import '../data/sync/sync_io.dart';
import '../data/sync/vorrat_file.dart';
import '../domain/calculation/supply_calculator.dart';
import '../domain/handson/challenges.dart';
import '../domain/household/household.dart';
import '../domain/household/household_targets.dart';
import '../domain/inventory/batch.dart';
import '../domain/inventory/catalog.dart';
import '../domain/inventory/unit_options.dart';
import '../domain/outdoor/firewood.dart' show firewoodId;
import '../domain/reminders/reminder_planner.dart';
import '../domain/scenarios/scenario.dart';
import '../domain/settings/app_settings.dart';
import '../l10n/strings.dart';

/// Stammdaten (Standard + Katalog). In Tests per Override ersetzbar.
final appDataProvider = FutureProvider<AppData>(
  (ref) => AppData.load(
    rootBundle,
    country: ref.watch(countryProvider),
    language: ref.watch(languageProvider),
  ),
);

/// Gewählte Sprache; `null` = Sprache des Geräts.
class LanguageSettingNotifier extends Notifier<AppLanguage?> {
  @override
  AppLanguage? build() =>
      AppLanguage.tryParse(ref.read(initialStateProvider).language);

  void set(AppLanguage? language) => state = language;
}

final languageSettingProvider =
    NotifierProvider<LanguageSettingNotifier, AppLanguage?>(
      LanguageSettingNotifier.new,
    );

/// Sprache des Geräts. In Tests per Override fixierbar.
final deviceLanguageProvider = Provider<AppLanguage>(
  (ref) => AppLanguage.fromLocale(PlatformDispatcher.instance.locale),
);

/// Tatsächlich verwendete Sprache.
final languageProvider = Provider<AppLanguage>(
  (ref) =>
      ref.watch(languageSettingProvider) ?? ref.watch(deviceLanguageProvider),
);

/// Texte und Einheiten für Sprache und Land (USA: Gallonen).
final stringsProvider = Provider<S>(
  (ref) => S(
    ref.watch(languageProvider),
    imperial: ref.watch(countryProvider) == 'us',
  ),
);

/// Gewähltes Land; nur der Ländercode, damit Änderungen an der
/// Personenzahl die Stammdaten nicht neu laden.
final countryProvider = Provider<String>(
  (ref) => ref.watch(householdProvider.select((h) => h.country)),
);

/// Heutiges Datum. Der Wert gilt, bis `DayWatcher` ihn bei einem neuen Tag
/// auffrischt. In Tests per Override fixierbar.
final todayProvider = Provider<DateTime>((ref) => ref.watch(clockProvider)());

/// Lokaler Speicher. `main()` setzt den echten Speicher ein, Tests nutzen
/// den In-Memory-Speicher.
final appStoreProvider = Provider<AppStore>((ref) => InMemoryStore());

/// Beim Start geladener Zustand. `main()` lädt ihn vor `runApp`, damit die
/// App ohne Ladeflackern mit den gespeicherten Daten startet.
final initialStateProvider = Provider<PersistedState>(
  (ref) => const PersistedState(),
);

class OnboardedNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(initialStateProvider).onboarded;

  void complete() => state = true;

  /// Zurück zur Einrichtung (nach „App zurücksetzen“).
  void reset() => state = false;
}

final onboardedProvider = NotifierProvider<OnboardedNotifier, bool>(
  OnboardedNotifier.new,
);

class HouseholdNotifier extends Notifier<Household> {
  @override
  Household build() => ref.read(initialStateProvider).household;

  void update(Household Function(Household) change) => state = change(state);
}

final householdProvider = NotifierProvider<HouseholdNotifier, Household>(
  HouseholdNotifier.new,
);

/// Pro freigeschaltet? Bis zur Store-Anbindung (Phase 2b) per
/// Build-Schalter: `--dart-define=PRO_UNLOCKED=false` zeigt die Sperren.
/// Pro ist aktiv, wenn im Store gekauft oder per Build-Flag freigeschaltet.
/// `PRO_UNLOCKED` ist standardmäßig `true`, solange die Store-Produkte
/// noch nicht angelegt sind; für Store-Builds `--dart-define=PRO_UNLOCKED=false`.
class ProNotifier extends Notifier<bool> {
  static const _unlockedByDefault = bool.fromEnvironment(
    'PRO_UNLOCKED',
    defaultValue: true,
  );

  @override
  bool build() => _unlockedByDefault || ref.watch(proPurchasedProvider);

  void set(bool unlocked) => state = unlocked;
}

final proProvider = NotifierProvider<ProNotifier, bool>(ProNotifier.new);

/// Lokal gemerkter Kauf (persistiert).
class ProPurchasedNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(initialStateProvider).proPurchased;

  void set(bool value) => state = value;
}

final proPurchasedProvider = NotifierProvider<ProPurchasedNotifier, bool>(
  ProPurchasedNotifier.new,
);

/// Store für den Einmalkauf; `main()` setzt auf Android/iOS den echten.
final proStoreProvider = Provider<ProStore>((ref) => const NoopProStore());

class ProPurchaseState {
  const ProPurchaseState({this.busy = false, this.message});
  final bool busy;
  final String? message;
}

/// Steuert Kauf und Wiederherstellen und setzt bei Erfolg den Kauf-Merker.
class ProPurchaseController extends Notifier<ProPurchaseState> {
  @override
  ProPurchaseState build() {
    final sub = ref.watch(proStoreProvider).events.listen(_onEvent);
    ref.onDispose(sub.cancel);
    return const ProPurchaseState();
  }

  S get _s => ref.read(stringsProvider);

  void _onEvent(ProStoreEvent e) {
    switch (e) {
      case ProUnlocked(:final restored):
        ref.read(proPurchasedProvider.notifier).set(true);
        // Direkt setzen statt auf den Neuaufbau von proProvider zu warten.
        ref.read(proProvider.notifier).set(true);
        state = ProPurchaseState(
          message: restored ? _s.proRestored : _s.proThanks,
        );
      case ProPending():
        state = ProPurchaseState(message: _s.proPending);
      case ProCanceled():
        state = const ProPurchaseState();
      case ProFailed(:final message):
        state = ProPurchaseState(message: _s.proFailed(message));
      case ProNothingToRestore():
        state = ProPurchaseState(message: _s.proNothingToRestore);
    }
  }

  Future<void> buy() async {
    state = const ProPurchaseState(busy: true);
    final started = await ref.read(proStoreProvider).buy();
    if (!started) {
      // Hat der Store schon einen Grund gemeldet, bleibt der stehen.
      if (state.busy) state = ProPurchaseState(message: _s.proBuyUnavailable);
    } else if (state.busy) {
      // Ergebnis kommt über die Store-Ereignisse.
      state = const ProPurchaseState();
    }
  }

  Future<void> restore() async {
    state = const ProPurchaseState(busy: true);
    await ref.read(proStoreProvider).restore();
    if (state.busy) state = const ProPurchaseState();
  }
}

final proPurchaseProvider =
    NotifierProvider<ProPurchaseController, ProPurchaseState>(
      ProPurchaseController.new,
    );

class ScenarioNotifier extends Notifier<Scenario> {
  @override
  Scenario build() {
    // Fällt Pro weg, springt ein Pro-Szenario auf Standard zurück.
    final pro = ref.watch(proProvider);
    final previous = stateOrNull;
    if (previous != null && (pro || !previous.pro)) return previous;
    return Scenario.standard;
  }

  /// Gibt `false` zurück, wenn das Szenario Pro erfordert.
  bool select(Scenario s) {
    if (s.pro && !ref.read(proProvider)) return false;
    state = s;
    return true;
  }
}

final scenarioProvider = NotifierProvider<ScenarioNotifier, Scenario>(
  ScenarioNotifier.new,
);

/// Eigene Artikel (Pro).
class CustomItemsNotifier extends Notifier<List<CatalogItem>> {
  @override
  List<CatalogItem> build() => ref.read(initialStateProvider).customItems;

  void add(CatalogItem item) => state = [
    for (final i in state)
      if (i.id != item.id) i,
    item,
  ];

  /// Übernimmt eigene Artikel aus einem Import.
  void replaceAll(List<CatalogItem> items) => state = List.unmodifiable(items);

  /// Entfernt den Artikel samt seiner Chargen.
  void remove(String id) {
    state = [
      for (final i in state)
        if (i.id != id) i,
    ];
    final inv = ref.read(inventoryProvider.notifier);
    for (final b in ref.read(inventoryProvider).where((b) => b.itemId == id)) {
      inv.removeBatch(b.id);
    }
  }
}

/// Open-Food-Facts-Client; im Test durch einen Mock ersetzbar.
final offClientProvider = Provider<OffClient>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return OffClient(client);
});

final customItemsProvider =
    NotifierProvider<CustomItemsNotifier, List<CatalogItem>>(
      CustomItemsNotifier.new,
    );

/// Katalog inklusive eigener Artikel. `null`, solange Stammdaten laden.
final catalogProvider = Provider<Catalog?>((ref) {
  final data = ref.watch(appDataProvider).value;
  if (data == null) return null;
  var catalog = data.catalog.withCustom(ref.watch(customItemsProvider));
  final s = ref.watch(stringsProvider);
  final household = ref.watch(householdProvider);
  // Brennholz zählt in der Einheit, die der Haushalt gewählt hat.
  final wood = catalog[firewoodId];
  if (wood != null) {
    final unit = household.firewoodUnit;
    catalog = catalog.replacing(
      wood.withUnit(
        s.woodUnitName(unit, 1),
        s.woodUnitName(unit, 2),
        short: s.woodUnitShort(unit),
        step: unit.step,
      ),
    );
  }
  // Kraftstoff, Gasflaschen, Powerstation …: gewählte oder Standardeinheit.
  final choices = household.unitChoices;
  for (final id in unitOptions.keys) {
    final item = catalog[id];
    final o = unitOptionFor(id, choices[id]);
    if (item == null || o == null) continue;
    catalog = catalog.replacing(
      item.withUnit(
        o.name.of(s),
        o.plural.of(s),
        short: o.short.of(s),
        step: o.step,
      ),
    );
  }
  // Decken, Masken, Toilettenpapier …: Soll nach Haushaltsgröße.
  for (final item in catalog.items.toList()) {
    if (item.isCustom || item.target == null) continue;
    final target = householdTarget(item.id, household);
    if (target == null || target == item.target) continue;
    catalog = catalog.replacing(item.withTarget(target));
  }
  return catalog;
});

/// Bestand als Liste von Chargen. Wird über [persistenceProvider] lokal
/// gespeichert.
class InventoryNotifier extends Notifier<List<Batch>> {
  int _seq = 0;

  @override
  List<Batch> build() => ref.read(initialStateProvider).batches;

  /// Neue Charge, z. B. „6 Flaschen, MHD 05/2027, Keller“.
  void addBatch(
    String itemId,
    double quantity, {
    DateTime? bestBefore,
    String? location,
  }) {
    if (quantity <= 0) return;
    state = [
      ...state,
      Batch(
        id: _newId(),
        itemId: itemId,
        quantity: quantity,
        bestBefore: bestBefore,
        location: _clean(location),
        updatedAt: _now(),
      ),
    ];
  }

  /// Ersetzt eine Charge gleicher ID. Menge 0 entfernt sie.
  void updateBatch(Batch updated) {
    final stamped = updated.copyWith(updatedAt: _now());
    state = [
      for (final b in state)
        if (b.id != updated.id) b else if (updated.quantity > 0) stamped,
    ];
  }

  /// Übernimmt Chargen aus einem Import unverändert (mit deren Zeitstempel).
  void replaceAll(List<Batch> batches) => state = List.unmodifiable(batches);

  DateTime _now() => ref.read(clockProvider)();

  void removeBatch(String id) => state = [
    for (final b in state)
      if (b.id != id) b,
  ];

  static String? _clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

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
        mine.add(
          Batch(
            id: _newId(),
            itemId: itemId,
            quantity: delta,
            updatedAt: _now(),
          ),
        );
      } else {
        mine[i] = mine[i].copyWith(
          quantity: cleanQuantity(mine[i].quantity + delta),
          updatedAt: _now(),
        );
      }
    } else {
      var remaining = -delta;
      mine.sort(_byExpiry);
      for (var i = 0; i < mine.length && remaining > 0; i++) {
        final take = remaining < mine[i].quantity
            ? remaining
            : mine[i].quantity;
        if (take > 0) {
          mine[i] = mine[i].copyWith(
            quantity: cleanQuantity(mine[i].quantity - take),
            updatedAt: _now(),
          );
        }
        remaining -= take;
      }
      mine.removeWhere((b) => b.quantity <= 0);
    }
    state = [...others, ...mine];
  }

  /// Rechnet alle Chargen eines Artikels um, z. B. beim Wechsel der
  /// Brennholz-Einheit von Raummeter auf Kilogramm.
  void convert(String itemId, double Function(double) change) {
    state = [
      for (final b in state)
        if (b.itemId != itemId)
          b
        else if (change(b.quantity) > 0)
          b.copyWith(quantity: change(b.quantity), updatedAt: _now()),
    ];
  }

  /// Setzt die Gesamtmenge eines Artikels (Zu- oder Abgang wie [adjust]).
  void setTotal(String itemId, double total) {
    final have = quantityOf(state, itemId);
    adjust(itemId, total - have);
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
          : addCalendarDays(today, daysToExpiry),
      updatedAt: _now(),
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

/// Speichert Haushalt, Bestand und Onboarding-Status bei jeder Änderung.
/// Schreibvorgänge laufen nacheinander, damit ein älterer Stand nie einen
/// neueren überschreibt.
final persistenceProvider = Provider<void>((ref) {
  final store = ref.watch(appStoreProvider);
  var queue = Future<void>.value();
  final failed = ref.read(saveFailedProvider.notifier);

  void save() {
    final snapshot = PersistedState(
      household: ref.read(householdProvider),
      batches: ref.read(inventoryProvider),
      onboarded: ref.read(onboardedProvider),
      customItems: ref.read(customItemsProvider),
      remindersEnabled: ref.read(remindersEnabledProvider),
      proPurchased: ref.read(proPurchasedProvider),
      language: ref.read(languageSettingProvider)?.name,
      challenges: ref.read(challengesProvider),
      settings: ref.read(settingsProvider),
    );
    queue = queue.then((_) async {
      var ok = true;
      try {
        await store.save(snapshot);
      } catch (_) {
        // Ein Fehler darf die Bedienung nicht blockieren. Der Hinweis auf
        // der Startseite bietet an, es erneut zu versuchen; die nächste
        // Änderung und die Rückkehr in die App tun es von selbst.
        ok = false;
      }
      if (ref.mounted) failed._set(!ok);
    });
  }

  ref.listen(householdProvider, (_, _) => save());
  ref.listen(inventoryProvider, (_, _) => save());
  ref.listen(onboardedProvider, (_, _) => save());
  ref.listen(customItemsProvider, (_, _) => save());
  ref.listen(remindersEnabledProvider, (_, _) => save());
  ref.listen(proPurchasedProvider, (_, _) => save());
  ref.listen(languageSettingProvider, (_, _) => save());
  ref.listen(challengesProvider, (_, _) => save());
  ref.listen(settingsProvider, (_, _) => save());
  ref.listen(saveRetryProvider, (_, _) => save());
});

/// `true`, wenn der letzte Stand nicht gespeichert werden konnte (z. B.
/// Gerätespeicher voll).
class SaveFailedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void _set(bool value) => state = value;

  /// Speichert den aktuellen Stand noch einmal.
  void retry() => ref.read(saveRetryProvider.notifier)._bump();
}

final saveFailedProvider = NotifierProvider<SaveFailedNotifier, bool>(
  SaveFailedNotifier.new,
);

/// Zählt die Bitten um erneutes Speichern.
class SaveRetryNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void _bump() => state++;
}

final saveRetryProvider = NotifierProvider<SaveRetryNotifier, int>(
  SaveRetryNotifier.new,
);

/// Problem beim Laden des letzten Stands, bis der Nutzer es bestätigt.
class LoadProblemNotifier extends Notifier<LoadProblem?> {
  @override
  LoadProblem? build() => ref.read(initialStateProvider).problem;

  void dismiss() => state = null;
}

final loadProblemProvider = NotifierProvider<LoadProblemNotifier, LoadProblem?>(
  LoadProblemNotifier.new,
);

/// Farbschema, Vibration, Erfolgsmeldungen und Töne.
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialStateProvider).settings;

  void update(AppSettings Function(AppSettings) change) =>
      state = change(state);
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Setzt die App auf den Auslieferungszustand zurück: Vorrat, eigene
/// Artikel, Haushalt, Proben, Erinnerungen und Einstellungen. Der Kauf der
/// Vollversion und die Sprache bleiben erhalten. Danach startet die
/// Einrichtung neu.
void resetApp(WidgetRef ref) {
  ref.read(inventoryProvider.notifier).clear();
  ref.read(customItemsProvider.notifier).replaceAll(const []);
  ref.read(householdProvider.notifier).update((_) => const Household());
  ref.read(challengesProvider.notifier).clear();
  ref.read(remindersEnabledProvider.notifier).set(false);
  ref.read(settingsProvider.notifier).update((_) => const AppSettings());
  ref.read(scenarioProvider.notifier).select(Scenario.standard);
  ref.read(loadProblemProvider.notifier).dismiss();
  ref.read(onboardedProvider.notifier).reset();
  // Auch die Kopien des alten Stands verschwinden.
  ref.read(appStoreProvider).deleteBackups().ignore();
}

/// Abgehakte Aufgaben der Proben mit Abzeichen.
class ChallengesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() =>
      knownChallengeKeys(ref.read(initialStateProvider).challenges);

  void toggle(String key) =>
      state = state.contains(key) ? ({...state}..remove(key)) : {...state, key};

  void clear() => state = const {};

  /// Setzt eine Probe zurück.
  void reset(Challenge c) => state = {
    for (final k in state)
      if (!k.startsWith('${c.id}/')) k,
  };
}

final challengesProvider = NotifierProvider<ChallengesNotifier, Set<String>>(
  ChallengesNotifier.new,
);

/// Plattform für lokale Benachrichtigungen; `main()` setzt die echte
/// Umsetzung auf Android/iOS, sonst bleibt es beim Platzhalter.
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => const NoopReminderScheduler(),
);

class RemindersEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(initialStateProvider).remindersEnabled;

  void set(bool value) => state = value;
}

final remindersEnabledProvider =
    NotifierProvider<RemindersEnabledNotifier, bool>(
      RemindersEnabledNotifier.new,
    );

/// Geplante Erinnerungen (unabhängig davon, ob eingeschaltet), z. B. für
/// die Vorschau in den Einstellungen.
final plannedRemindersProvider = Provider<List<PlannedReminder>>((ref) {
  final catalog = ref.watch(catalogProvider);
  if (catalog == null) return const [];
  // Neuer Tag, neuer Plan: Die Benachrichtigungen reichen nur bis zu einer
  // Obergrenze und rücken so täglich nach.
  ref.watch(todayProvider);
  return planReminders(
    batches: ref.watch(inventoryProvider),
    catalog: catalog,
    now: ref.watch(clockProvider)(),
    strings: ref.watch(stringsProvider),
  );
});

/// Aktuelle Uhrzeit; im Test fest.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Hält die geplanten Benachrichtigungen mit Bestand und Einstellung
/// synchron. Gleiche Listen werden nicht erneut geplant; Aufrufe laufen
/// nacheinander, Fehler blockieren die Bedienung nicht.
final reminderSyncProvider = Provider<void>((ref) {
  final scheduler = ref.watch(reminderSchedulerProvider);
  var queue = Future<void>.value();
  List<PlannedReminder>? last;
  var failed = false;

  void sync() {
    final enabled = ref.read(remindersEnabledProvider);
    final next = enabled
        ? ref.read(plannedRemindersProvider)
        : const <PlannedReminder>[];
    // Beim Start ausgeschaltet: nichts anfassen.
    if (last == null && next.isEmpty) return;
    if (!failed && last != null && _sameList(last!, next)) return;
    last = next;
    queue = queue.then((_) async {
      try {
        await scheduler.replaceAll(next);
        failed = false;
      } catch (_) {
        // Der nächste Anlass holt es nach, auch bei gleicher Liste.
        failed = true;
      }
    });
  }

  ref.listen(remindersEnabledProvider, (_, _) => sync());
  // Auf die Quellen hören statt auf den abgeleiteten Plan: Notifier melden
  // Änderungen sofort, der Plan wird dann beim Lesen frisch berechnet.
  ref.listen(inventoryProvider, (_, _) => sync());
  ref.listen(customItemsProvider, (_, _) => sync());
  ref.listen(appDataProvider, (_, _) => sync());
  ref.listen(todayProvider, (_, _) => sync());
  sync();
});

bool _sameList(List<PlannedReminder> a, List<PlannedReminder> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Abgeleitetes Ergebnis. `null`, solange die Stammdaten laden.
/// Ergebnis im Normalfall, zum Vergleich mit dem gewählten Szenario.
final standardResultProvider = Provider<SupplyResult?>((ref) {
  final data = ref.watch(appDataProvider).value;
  final catalog = ref.watch(catalogProvider);
  if (data == null || catalog == null) return null;
  return SupplyCalculator(data.standard, catalog).calculate(
    household: ref.watch(householdProvider),
    batches: ref.watch(inventoryProvider),
    scenario: Scenario.standard,
    today: ref.watch(todayProvider),
  );
});

final supplyResultProvider = Provider<SupplyResult?>((ref) {
  final data = ref.watch(appDataProvider).value;
  final catalog = ref.watch(catalogProvider);
  if (data == null || catalog == null) return null;
  return SupplyCalculator(data.standard, catalog).calculate(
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

/// Datei teilen und wählen; im Test durch eine Attrappe ersetzbar.
final syncIoProvider = Provider<SyncIo>((ref) => const PlatformSyncIo());

/// Familien-Sync per `.vorrat`-Datei: Stand exportieren, Datei übernehmen.
class SyncController {
  SyncController(this._ref);

  final Ref _ref;

  /// Aktueller Stand als Austauschdatei.
  VorratFile snapshot() => VorratFile(
    exportedAt: _ref.read(clockProvider)(),
    household: _ref.read(householdProvider),
    batches: _ref.read(inventoryProvider),
    customItems: _ref.read(customItemsProvider),
  );

  /// Wendet eine Datei an und liefert, was sich geändert hat.
  ImportResult apply(VorratFile file, ImportMode mode) {
    final data = _ref.read(appDataProvider).value;
    if (data == null) {
      throw StateError('Stammdaten sind noch nicht geladen.');
    }
    final result = applyImport(
      file: file,
      mode: mode,
      household: _ref.read(householdProvider),
      batches: _ref.read(inventoryProvider),
      customItems: _ref.read(customItemsProvider),
      isCatalogItem: (id) => data.catalog[id] != null,
    );
    // Erst die Artikel, dann die Chargen, damit nie eine Charge ohne
    // Artikel im Zustand steht.
    _ref.read(customItemsProvider.notifier).replaceAll(result.customItems);
    _ref.read(inventoryProvider.notifier).replaceAll(result.batches);
    if (mode == ImportMode.replace) {
      _ref.read(householdProvider.notifier).update((_) => result.household);
    }
    return result;
  }
}

final syncControllerProvider = Provider<SyncController>(SyncController.new);
