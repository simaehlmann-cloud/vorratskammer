import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/household/household.dart';
import '../../domain/inventory/batch.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/settings/app_settings.dart';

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
      batches: [
        if (raw is List)
          for (final b in raw) ?Batch.tryFromJson(b),
      ],
      customItems: [
        if (custom is List)
          for (final i in custom) ?CatalogItem.tryFromJson(i),
      ],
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
  );
}

/// Speicher-Schnittstelle, damit Tests ohne Plattformkanäle laufen.
abstract interface class AppStore {
  Future<PersistedState> load();
  Future<void> save(PersistedState state);
}

/// Speichert lokal über SharedPreferences (iOS: NSUserDefaults,
/// Android: SharedPreferences, Web: localStorage). Keine Cloud.
class SharedPrefsStore implements AppStore {
  SharedPrefsStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const key = 'vorratskammer.state';

  final SharedPreferencesAsync _prefs;

  @override
  Future<PersistedState> load() async {
    final raw = await _prefs.getString(key);
    return decode(raw);
  }

  @override
  Future<void> save(PersistedState state) =>
      _prefs.setString(key, jsonEncode(state.toJson()));

  /// Fällt bei leeren oder beschädigten Daten auf einen frischen Zustand
  /// zurück, statt die App beim Start abstürzen zu lassen.
  static PersistedState decode(String? raw) {
    if (raw == null || raw.isEmpty) return const PersistedState();
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return const PersistedState();
      return PersistedState.fromJson(json);
    } on FormatException {
      return const PersistedState();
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
}

/// Nur für Tests: dieselbe Kodierung wie [SharedPrefsStore.save].
abstract final class SharedPrefsStoreTestHook {
  static String encode(PersistedState s) => jsonEncode(s.toJson());
}
