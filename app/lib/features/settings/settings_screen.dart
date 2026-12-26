import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/settings/app_settings.dart';
import '../../l10n/strings.dart';
import '../../state/providers.dart';
import '../household/household_sheet.dart';
import '../legal/about_app_screen.dart';
import '../pro/pro_sheet.dart';
import '../reminders/reminders_sheet.dart';
import '../sync/sync_sheet.dart';
import '../common/page_layout.dart';
import '../shopping/shopping_list_screen.dart';

/// Öffnet die Einstellungen.
Future<void> showSettings(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));

/// Einstellungen: Darstellung, Sprache, Haushalt, Hinweise, Vollversion
/// und Daten. Alles wirkt sofort und wird lokal gespeichert.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final language = ref.watch(languageSettingProvider);
    final household = ref.watch(householdProvider);
    final reminders = ref.watch(remindersEnabledProvider);
    final pro = ref.watch(proProvider);
    final purchased = ref.watch(proPurchasedProvider);
    final purchase = ref.watch(proPurchaseProvider);
    final store = ref.watch(proStoreProvider);
    final theme = Theme.of(context);

    void change(AppSettings Function(AppSettings) f) =>
        ref.read(settingsProvider.notifier).update(f);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    Widget choice<T>({
      required Key key,
      required String title,
      required T selected,
      required List<(T, String)> options,
      required ValueChanged<T> onChanged,
      String? hint,
    }) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<T>(
              key: key,
              showSelectedIcon: false,
              segments: [
                for (final (value, label) in options)
                  ButtonSegment(value: value, label: Text(label)),
              ],
              selected: {selected},
              onSelectionChanged: (v) => onChanged(v.first),
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(hint, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: ListView(
        padding: readingInsets(context, const EdgeInsets.only(bottom: 24)),
        children: [
          header(s.settingsAppearance),
          choice<ThemeChoice>(
            key: const ValueKey('settings-theme'),
            title: s.themeTitle,
            selected: settings.theme,
            options: [
              (ThemeChoice.system, s.themeSystem),
              (ThemeChoice.light, s.themeLight),
              (ThemeChoice.dark, s.themeDark),
            ],
            onChanged: (v) => change((x) => x.copyWith(theme: v)),
            hint: s.themeHint,
          ),
          choice<String>(
            key: const ValueKey('settings-language'),
            title: s.languageTitle,
            selected: language?.name ?? 'system',
            options: [
              ('system', s.languageSystem),
              ('de', 'Deutsch'),
              ('en', 'English'),
            ],
            onChanged: (v) => ref
                .read(languageSettingProvider.notifier)
                .set(AppLanguage.tryParse(v)),
          ),
          header(s.settingsHousehold),
          ListTile(
            key: const ValueKey('settings-household'),
            leading: const Icon(Icons.groups_outlined),
            title: Text(s.menuHousehold),
            subtitle: Text(
              s.householdSummary(
                s.countryName(household.country),
                household.people,
                household.targetDays,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showHouseholdSheet(context),
          ),
          header(s.settingsNotices),
          ListTile(
            key: const ValueKey('settings-reminders'),
            leading: const Icon(Icons.notifications_outlined),
            title: Text(s.menuReminders),
            subtitle: Text(reminders ? s.remindersOn : s.remindersOff),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showRemindersSheet(context),
          ),
          SwitchListTile(
            key: const ValueKey('settings-haptics'),
            secondary: const Icon(Icons.vibration),
            title: Text(s.hapticsTitle),
            subtitle: Text(s.hapticsSubtitle),
            value: settings.haptics,
            onChanged: (v) => change((x) => x.copyWith(haptics: v)),
          ),
          SwitchListTile(
            key: const ValueKey('settings-celebrations'),
            secondary: const Icon(Icons.celebration_outlined),
            title: Text(s.celebrationsTitle),
            subtitle: Text(s.celebrationsSubtitle),
            value: settings.celebrations,
            onChanged: (v) => change((x) => x.copyWith(celebrations: v)),
          ),
          SwitchListTile(
            key: const ValueKey('settings-timer-sound'),
            secondary: const Icon(Icons.timer_outlined),
            title: Text(s.timerSoundTitle),
            subtitle: Text(s.timerSoundSubtitle),
            value: settings.timerSound,
            onChanged: (v) => change((x) => x.copyWith(timerSound: v)),
          ),
          header(s.settingsPurchase),
          ListTile(
            key: const ValueKey('settings-pro'),
            leading: Icon(pro ? Icons.verified_outlined : Icons.lock_outline),
            title: Text(s.menuPro),
            subtitle: Text(
              pro
                  ? (purchased ? s.statusPurchased : s.statusTestUnlocked)
                  : s.statusFree,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showProSheet(context),
          ),
          if (store.supported)
            ListTile(
              key: const ValueKey('settings-restore'),
              leading: const Icon(Icons.restore),
              title: Text(s.restorePurchase),
              subtitle: purchase.message == null
                  ? null
                  : Text(purchase.message!),
              enabled: !purchase.busy,
              onTap: () => ref.read(proPurchaseProvider.notifier).restore(),
            ),
          header(s.settingsData),
          ListTile(
            key: const ValueKey('settings-export'),
            leading: const Icon(Icons.ios_share),
            title: Text(s.exportData),
            subtitle: Text(s.exportDataSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showSyncSheet(context),
          ),
          ListTile(
            key: const ValueKey('settings-clear'),
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(s.menuClear),
            onTap: () async {
              if (await _confirm(
                context,
                s,
                s.confirmClearTitle,
                s.confirmClearText,
                s.yes,
              )) {
                ref.read(inventoryProvider.notifier).clear();
              }
            },
          ),
          ListTile(
            key: const ValueKey('settings-reset'),
            leading: Icon(Icons.restart_alt, color: theme.colorScheme.error),
            title: Text(
              s.resetApp,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            subtitle: Text(s.resetAppSubtitle),
            onTap: () async {
              if (!await _confirm(
                context,
                s,
                s.confirmResetTitle,
                s.confirmResetText,
                s.reset,
              )) {
                return;
              }
              resetApp(ref);
              ref.read(shoppingCheckedProvider.notifier).clear();
              // Zurück zur Startseite, die jetzt die Einrichtung zeigt.
              if (context.mounted) {
                Navigator.of(context).popUntil((r) => r.isFirst);
              }
            },
          ),
          const Divider(height: 32),
          ListTile(
            key: const ValueKey('settings-about'),
            leading: const Icon(Icons.info_outline),
            title: Text(s.menuAbout),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutAppScreen()),
            ),
          ),
        ],
      ),
    );
  }

  static Future<bool> _confirm(
    BuildContext context,
    S s,
    String title,
    String text,
    String ok,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(ok),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
