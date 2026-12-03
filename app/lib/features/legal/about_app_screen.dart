import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../state/providers.dart';
import '../about/about_screen.dart';
import '../settings/language_flag.dart';
import 'legal_page.dart';
import 'legal_texts.dart';

/// Versionsnummer der installierten App, z. B. „1.0.0 (1)“. In Tests per
/// Override ersetzbar, weil `PackageInfo` dort keine Plattform hat.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.buildNumber.isEmpty
      ? info.version
      : '${info.version} (${info.buildNumber})';
});

/// „Über Vorratskammer“: Version, Kurzbeschreibung und Einstieg zu
/// Impressum, Datenschutz, Quellen und Lizenzen.
class AboutAppScreen extends ConsumerWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final version = ref.watch(appVersionProvider);
    final theme = Theme.of(context);
    final versionText = switch (version) {
      AsyncData(:final value) => value,
      AsyncError() => '–',
      _ => '…',
    };

    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    return Scaffold(
      appBar: AppBar(
        title: Text(s.aboutAppTitle),
        actions: const [LanguageFlagButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Vorratskammer', style: theme.textTheme.headlineSmall),
                Text(s.aboutAppTagline, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  s.aboutAppVersion(versionText),
                  key: const Key('about-version'),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Text(s.aboutAppIntro),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(s.aboutTitle),
            subtitle: Text(s.aboutSourcesSubtitle),
            onTap: () => open(const AboutScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(s.privacyPolicyTitle),
            onTap: () => open(const LegalPage(privacyPolicy)),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(s.imprintTitle),
            onTap: () => open(const LegalPage(imprint)),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: Text(s.licensesTitle),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Vorratskammer',
              applicationVersion: versionText,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(s.contactTitle),
            subtitle: const SelectableText(ProviderInfo.email),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              '© 2026 ${ProviderInfo.business} · ${ProviderInfo.owner}',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
