import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'domain/settings/app_settings.dart';
import 'core/day_watcher.dart';
import 'data/persistence/app_store.dart';
import 'data/purchase/in_app_purchase_store.dart';
import 'data/purchase/pro_store.dart';
import 'data/reminders/local_notifications_scheduler.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'l10n/strings.dart';
import 'state/providers.dart';

/// Nur für Store-Screenshots (Web-Build), siehe docs/STORE-EINTRAG.md:
/// `--dart-define-from-file=tool/store_preview_de.json` zeigt das Kaufblatt
/// mit festem Preis wie im App Store, ohne echten Kauf.
const _storePreviewPrice = String.fromEnvironment('STORE_PREVIEW_PRICE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Roboto',
    ], await rootBundle.loadString('assets/fonts/Roboto_LICENSE.txt'));
  });
  final store = SharedPrefsStore();
  final initial = await store.load();
  runApp(
    ProviderScope(
      overrides: [
        appStoreProvider.overrideWithValue(store),
        initialStateProvider.overrideWithValue(initial),
        proStoreProvider.overrideWithValue(
          _storePreviewPrice.isEmpty
              ? InAppPurchaseStore()
              : const PreviewProStore(_storePreviewPrice),
        ),
        reminderSchedulerProvider.overrideWithValue(
          // Kanalname in der Sprache des Geräts bzw. der gewählten Sprache.
          LocalNotificationsScheduler(
            strings: S(
              AppLanguage.tryParse(initial.language) ??
                  AppLanguage.fromLocale(PlatformDispatcher.instance.locale),
            ),
          ),
        ),
      ],
      child: const DayWatcher(child: VorratskammerApp()),
    ),
  );
}

class VorratskammerApp extends ConsumerWidget {
  const VorratskammerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(persistenceProvider);
    ref.watch(reminderSyncProvider);
    // Kauf-Ereignisse (auch verspätete) schon ab Start annehmen.
    ref.watch(proPurchaseProvider);
    final onboarded = ref.watch(onboardedProvider);
    final language = ref.watch(languageProvider);
    final theme = ref.watch(settingsProvider.select((s) => s.theme));
    return MaterialApp(
      title: ref.watch(stringsProvider).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },
      locale: Locale(language.name, language == AppLanguage.en ? 'US' : null),
      supportedLocales: const [Locale('de'), Locale('en', 'US')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: onboarded ? const HomeScreen() : const OnboardingScreen(),
    );
  }
}
