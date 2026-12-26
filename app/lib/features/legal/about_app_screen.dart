import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../state/providers.dart';
import '../about/about_screen.dart';
import '../pro/pro_sheet.dart';
import '../settings/language_flag.dart';
import 'legal_page.dart';
import 'legal_texts.dart';
import '../common/page_layout.dart';

/// Versionsnummer der installierten App, z. B. „1.0.0 (1)“. In Tests per
/// Override ersetzbar, weil `PackageInfo` dort keine Plattform hat.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.buildNumber.isEmpty
      ? info.version
      : '${info.version} (${info.buildNumber})';
});

/// „Über Vorratskammer“: Version, was die App kann (Räume, Szenarien,
/// Anleitungen), Gratis gegenüber Vollversion mit Kaufstatus und Einstieg zu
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
        padding: readingInsets(
          context,
          const EdgeInsets.symmetric(vertical: 16),
        ),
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
                _Section(
                  title: s.aboutWhatTitle,
                  children: [for (final t in s.aboutWhatItems) _Bullet(t)],
                ),
                _Section(
                  title: s.aboutRoomsTitle,
                  children: [
                    for (final (name, text) in s.aboutRooms)
                      _Bullet(text, lead: name),
                  ],
                ),
                _Section(
                  title: s.aboutScenariosTitle,
                  children: [
                    for (final (name, text) in s.aboutScenarios)
                      _Bullet(text, lead: name),
                  ],
                ),
                _Section(
                  title: s.aboutGuidesTitle,
                  children: [Text(s.aboutGuidesText)],
                ),
                _Section(
                  title: s.editionsTitle,
                  children: const [_EditionsCard()],
                ),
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

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );
}

/// Aufzählungspunkt, optional mit fettem Stichwort davor.
class _Bullet extends StatelessWidget {
  const _Bullet(this.text, {this.lead, this.icon});

  final String text;
  final String? lead;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: icon == null
                ? Text('•  ', style: theme.textTheme.bodyMedium)
                : Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      icon,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (lead != null)
                    TextSpan(
                      text: '$lead: ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gratis gegenüber Vollversion, mit dem eigenen Kaufstatus. Bleibt auch
/// mit freigeschalteter Vollversion sichtbar, damit klar ist, was dazugehört.
class _EditionsCard extends ConsumerStatefulWidget {
  const _EditionsCard();

  @override
  ConsumerState<_EditionsCard> createState() => _EditionsCardState();
}

class _EditionsCardState extends ConsumerState<_EditionsCard> {
  late final Future<String?> _price = ref
      .read(proStoreProvider)
      .price()
      .catchError((Object _) => null);

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final pro = ref.watch(proProvider);
    final purchased = ref.watch(proPurchasedProvider);
    final theme = Theme.of(context);
    final status = pro
        ? (purchased ? s.statusPurchased : s.statusTestUnlocked)
        : s.statusFree;

    return Card(
      key: const Key('about-editions'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.editionFree, style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            for (final f in s.freeFeatures)
              _Bullet(f, icon: Icons.check_circle_outline),
            const SizedBox(height: 12),
            FutureBuilder<String?>(
              future: _price,
              builder: (context, snap) => Text(
                s.editionFull(snap.data ?? s.fallbackPrice),
                key: const Key('about-full-title'),
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 6),
            Text(s.proTermsShort, style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            for (final f in s.proFeatures) _Bullet(f, icon: Icons.star_outline),
            const Divider(height: 24),
            Row(
              children: [
                Icon(
                  pro ? Icons.verified_outlined : Icons.lock_outline,
                  color: pro ? theme.colorScheme.primary : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    key: const Key('about-status'),
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${s.statusLabel}: ',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(text: status),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: pro
                  ? OutlinedButton(
                      onPressed: () => showProSheet(context),
                      child: Text(s.showFullVersion),
                    )
                  : FilledButton(
                      onPressed: () => showProSheet(context),
                      child: Text(s.showFullVersion),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
