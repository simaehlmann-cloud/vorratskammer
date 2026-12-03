import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../about/about_screen.dart';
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

/// Übergangsweise: Sprache der Rechtstexte. Wird durch den
/// `languageProvider` der englischen Oberfläche ersetzt.
final legalEnglishProvider = Provider<bool>((ref) => false);

/// „Über Vorratskammer“: Version, Kurzbeschreibung und Einstieg zu
/// Impressum, Datenschutz, Quellen und Lizenzen.
class AboutAppScreen extends ConsumerWidget {
  const AboutAppScreen({super.key, this.actions});

  /// Zusätzliche AppBar-Aktionen (Platz für den Sprachumschalter).
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final en = ref.watch(legalEnglishProvider);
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
        title: Text(en ? 'About Vorratskammer' : 'Über Vorratskammer'),
        actions: actions,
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
                Text(
                  en
                      ? 'Plan your emergency supply with ease'
                      : 'Notvorrat einfach planen',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Version $versionText',
                  key: const Key('about-version'),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Text(
                  en
                      ? 'Vorratskammer shows how long your supplies last and '
                            'what is missing, based on official '
                            'recommendations. It works offline, without an '
                            'account, and keeps your data on this device.'
                      : 'Vorratskammer zeigt, wie lange dein Vorrat reicht '
                            'und was fehlt, auf Grundlage behördlicher '
                            'Empfehlungen. Die App funktioniert offline, ohne '
                            'Konto, und deine Daten bleiben auf diesem Gerät.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(en ? 'Sources & notes' : 'Quellen & Hinweise'),
            subtitle: Text(
              en
                  ? 'Recommendations, disclaimer, product data'
                  : 'Empfehlungen, Haftungshinweis, Produktdaten',
            ),
            onTap: () => open(const AboutScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(en ? 'Privacy policy' : 'Datenschutz'),
            onTap: () => open(
              LegalPage(
                document: privacyPolicy(en: en),
                actions: actions,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(en ? 'Legal notice' : 'Impressum'),
            onTap: () => open(
              LegalPage(
                document: imprint(en: en),
                actions: actions,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: Text(en ? 'Open-source licences' : 'Open-Source-Lizenzen'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Vorratskammer',
              applicationVersion: versionText,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(en ? 'Contact' : 'Kontakt'),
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
