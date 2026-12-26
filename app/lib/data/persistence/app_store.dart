import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/household/household.dart';
import '../../domain/inventory/batch.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/settings/app_settings.dart';

/// Was beim Laden schiefging, damit die Oberfläche es sagen kann.
enum LoadProblem {
  /// Der letzte Stand war unlesbar, die Sicherung vom vorigen Start gilt.
  restoredBackup,

  /// Weder Stand noch Sicherung waren lesbar.
  unreadable,
}

/// Alles, was lokal gespeichert wird. Ein JSON-Dokument mit Schemaversion:
/// für einen Haushalt (typisch unter 500 Chargen) robuster und einfacher
/// als eine relationale Datenbank, und dasselbe Format dient später als
/// Export-/Sync-Datei (`.vorrat`).
class PersistedState {
  const PersistedState({
    this.household = const Household(),
    this.batches = const [],
    this.onboarded = false,
    this.customItems = const [],
    this.remindersEnabled = false,
    this.proPurchased = false,
    this.language,
    this.challenges = const {},
    this.settings = const AppSettings(),
    this.problem,
  });

  static const schemaVersion = 1;

  final Household household;
  final List<Batch> batches;
  final bool onboarded;

  /// Eigene Artikel (Pro), z. B. per Barcode angelegt.
  final List<CatalogItem> customItems;

  /// Lokale MHD-Erinnerungen eingeschaltet (Standard: aus, erst nach
  /// Zustimmung des Nutzers).
  final bool remindersEnabled;

  /// Pro im Store gekauft oder wiederhergestellt. Lokaler Merker, damit
  /// Pro auch offline gilt; Wiederherstellen fragt den Store erneut.
  final bool proPurchased;

  /// Gewählte Sprache (`de`, `en`); `null` = wie das Gerät.
  final String? language;

  /// Abgehakte Aufgaben der Proben („probe/aufgabe“).
  final Set<String> challenges;

  /// Farbschema, Vibration, Erfolgsmeldungen, Töne.
  final AppSettings settings;

  /// Nur beim Start gesetzt, wird nicht gespeichert.
  final LoadProblem? problem;

  Map<String, dynamic> toJson() => {
    'schema': schemaVersion,
    'onboarded': onboarded,
    'household': household.toJson(),
    'batches': [for (final b in batches) b.toJson()],
    'customItems': [for (final i in customItems) i.toJson()],
    'remindersEnabled': remindersEnabled,
    'proPurchased': proPurchased,
    if (language != null) 'language': language,
    if (challenges.isNotEmpty) 'challenges': challenges.toList()..sort(),
    if (!settings.isDefault) 'settings': settings.toJson(),
  };

  /// Liest tolerant: beschädigte Chargen werden übersprungen, ein
  /// beschädigter Haushalt fällt auf Standardwerte zurück.
  factory PersistedState.fromJson(Map<String, dynamic> json) {
    final h = json['household'];
    final raw = json['batches'];
    final custom = json['customItems'];
    final ticks = json['challenges'];
    return PersistedState(
      onboarded: json['onboarded'] == true,
      remindersEnabled: json['remindersEnabled'] == true,
      proPurchased: json['proPurchased'] == true,
      language: json['language'] is String ? json['language'] as String : null,
      household: h is Map<String, dynamic>
          ? Household.fromJson(h)
          : const Household(),
      batches: Batch.listFromJson(raw),
      customItems: CatalogItem.customListFromJson(custom),
      challenges: {
        if (ticks is List)
          for (final t in ticks)
            if (t is String) t,
      },
      settings: AppSettings.fromJson(json['settings']),
    );
  }

  PersistedState copyWith({
    Household? household,
    List<Batch>? batches,
    bool? onboarded,
    List<CatalogItem>? customItems,
    bool? remindersEnabled,
    bool? proPurchased,
    String? language,
    Set<String>? challenges,
    AppSettings? settings,
    LoadProblem? problem,
  }) => PersistedState(
    household: household ?? this.household,
    batches: batches ?? this.batches,
    onboarded: onboarded ?? this.onboarded,
    customItems: customItems ?? this.customItems,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    proPurchased: proPurchased ?? this.proPurchased,
    language: language ?? this.language,
    challenges: challenges ?? this.challenges,
    settings: settings ?? this.settings,
    problem: problem ?? this.problem,
  );
}

/// Speicher-Schnittstelle, damit Tests ohne Plattformkanäle laufen.
abstract interface class AppStore {
  Future<PersistedState> load();
  Future<void> save(PersistedState state);

  /// Löscht Sicherungskopien, z. B. nach „App zurücksetzen“.
  Future<void> deleteBackups();
}

/// Speichert lokal über SharedPreferences (iOS: NSUserDefaults,
/// Android: SharedPreferences, Web: localStorage). Keine Cloud.
///
/// Bei jedem gelungenen Start wird der geladene Stand als Sicherung
/// daneben abgelegt. Ist der Stand später unlesbar (abgebrochener
/// Schreibvorgang, voller Speicher), gilt die Sicherung, und die unlesbaren
/// Daten bleiben unter [brokenKey] erhalten, statt überschrieben zu werden.
class SharedPrefsStore implements AppStore {
  SharedPrefsStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const key = 'vorratskammer.state';
  static const backupKey = '$key.backup';
  static const brokenKey = '$key.broken';

  final SharedPreferencesAsync _prefs;

  @override
  Future<PersistedState> load() async {
    final (raw, failed) = await _read(key);
    final state = _tryDecode(raw);
    if (state != null) {
      if (state.onboarded) await _write(backupKey, raw!);
      return state;
    }
    if (raw != null && raw.isNotEmpty) await _write(brokenKey, raw);
    final backup = _tryDecode((await _read(backupKey)).$1);
    if (backup != null) {
      return backup.copyWith(problem: LoadProblem.restoredBackup);
    }
    // Ohne Daten und ohne Sicherung ist es schlicht der erste Start, es sei
    // denn, der Speicher ließ sich gar nicht lesen.
    return !failed && (raw == null || raw.isEmpty)
        ? const PersistedState()
        : const PersistedState(problem: LoadProblem.unreadable);
  }

  /// Ein Lesefehler darf den Start nicht verhindern: `load` läuft vor
  /// `runApp`, eine Ausnahme ließe den Bildschirm leer. Der zweite Wert
  /// sagt, ob das Lesen auch im zweiten Anlauf scheiterte.
  Future<(String?, bool)> _read(String key) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        return (await _prefs.getString(key), false);
      } catch (_) {}
    }
    return (null, true);
  }

  /// Sicherungen sind Zugabe: Ist der Speicher voll, startet die App
  /// trotzdem.
  Future<void> _write(String key, String value) async {
    try {
      await _prefs.setString(key, value);
    } catch (_) {}
  }

  @override
  Future<void> deleteBackups() async {
    await _prefs.remove(backupKey);
    await _prefs.remove(brokenKey);
  }

  @override
  Future<void> save(PersistedState state) =>
      _prefs.setString(key, jsonEncode(state.toJson()));

  /// Fällt bei leeren oder beschädigten Daten auf einen frischen Zustand
  /// zurück, statt die App beim Start abstürzen zu lassen.
  static PersistedState decode(String? raw) =>
      _tryDecode(raw) ?? const PersistedState();

  /// `null`, wenn nichts da oder das Dokument unlesbar ist.
  static PersistedState? _tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      return json is Map<String, dynamic>
          ? PersistedState.fromJson(json)
          : null;
    } catch (_) {
      return null;
    }
  }
}

class InMemoryStore implements AppStore {
  InMemoryStore([this.state = const PersistedState()]);

  PersistedState state;
  int saves = 0;

  @override
  Future<PersistedState> load() async => state;

  @override
  Future<void> save(PersistedState s) async {
    state = s;
    saves++;
  }

  @override
  Future<void> deleteBackups() async {}
}

/// Nur für Tests: dieselbe Kodierung wie [SharedPrefsStore.save].
abstract final class SharedPrefsStoreTestHook {
  static String encode(PersistedState s) => jsonEncode(s.toJson());
}
