import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'domain/settings/app_settings.dart';
import 'data/persistence/app_store.dart';
import 'data/purchase/in_app_purchase_store.dart';
import 'data/reminders/local_notifications_scheduler.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'l10n/strings.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SharedPrefsStore();
  final initial = await store.load();
  runApp(
    ProviderScope(
      overrides: [
        appStoreProvider.overrideWithValue(store),
        initialStateProvider.overrideWithValue(initial),
        proStoreProvider.overrideWithValue(InAppPurchaseStore()),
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
      child: const VorratskammerApp(),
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
