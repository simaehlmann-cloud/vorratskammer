import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'data/persistence/app_store.dart';
import 'data/purchase/in_app_purchase_store.dart';
import 'data/reminders/local_notifications_scheduler.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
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
          LocalNotificationsScheduler(),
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
    return MaterialApp(
      title: 'Vorratskammer – Notvorrat einfach planen',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: const Locale('de'),
      supportedLocales: const [Locale('de')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: onboarded ? const HomeScreen() : const OnboardingScreen(),
    );
  }
}
