import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/settings/app_settings.dart';

void main() {
  test('Standard wird nicht gespeichert', () {
    expect(const AppSettings().toJson(), isEmpty);
    expect(const PersistedState().toJson().containsKey('settings'), isFalse);
  });

  test('Hin und zurück über JSON', () {
    const s = AppSettings(
      theme: ThemeChoice.dark,
      haptics: false,
      celebrations: false,
      timerSound: false,
    );
    final back = PersistedState.fromJson(
      const PersistedState(settings: s).toJson(),
    );
    expect(back.settings, s);
  });

  test('liest Unbekanntes und Beschädigtes tolerant', () {
    expect(AppSettings.fromJson(null), const AppSettings());
    expect(AppSettings.fromJson('kaputt'), const AppSettings());
    expect(
      AppSettings.fromJson({'theme': 'lila', 'haptics': 'ja'}),
      const AppSettings(),
    );
    expect(AppSettings.fromJson({'theme': 'light'}).theme, ThemeChoice.light);
  });

  test('ältere Datei ohne Einstellungen startet mit Standard', () {
    final st = PersistedState.fromJson({'schema': 1, 'onboarded': true});
    expect(st.settings, const AppSettings());
  });
}
