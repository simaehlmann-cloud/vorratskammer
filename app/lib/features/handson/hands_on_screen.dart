import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/hands_on.dart';
import '../../l10n/strings.dart';
import '../../state/providers.dart';
import '../common/guide_icons.dart';
import 'challenge_screen.dart';
import 'compass_screen.dart';
import 'fire_lay_screen.dart';
import 'first_aid_screen.dart';
import 'knot_screen.dart';
import 'trap_screen.dart';
import 'water_filter_screen.dart';
import '../common/page_layout.dart';

Future<void> showHandsOn(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const HandsOnScreen()));

/// Öffnet eine Mitmach-Anleitung.
Future<void> openHandsOn(BuildContext context, String id) => switch (id) {
  'knots' => showKnots(context),
  'fire' => showFireLays(context),
  'water_filter' => showWaterFilter(context),
  'compass' => showCompassTrainer(context),
  'first_aid' => showFirstAid(context),
  'challenges' => showChallenges(context),
  'traps' => showTrapPrinciples(context),
  _ => throw ArgumentError.value(id, 'id', 'unbekannte Anleitung'),
};

/// Alle Anleitungen zum Ausprobieren.
class HandsOnScreen extends ConsumerWidget {
  const HandsOnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(HandsOnTexts.title.of(s))),
      body: ListView(
        key: const ValueKey('hands-on'),
        padding: readingInsets(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 32),
        ),
        children: [
          Text(HandsOnTexts.intro.of(s)),
          const SizedBox(height: 12),
          for (final g in handsOnGuides) HandsOnTile(guide: g, s: s),
        ],
      ),
    );
  }
}

class HandsOnTile extends StatelessWidget {
  const HandsOnTile({super.key, required this.guide, required this.s});

  final HandsOnGuide guide;
  final S s;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        key: ValueKey('hands-on-${guide.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(guideIcon(guide.icon), color: scheme.onPrimaryContainer),
        ),
        title: Text(guide.title.of(s)),
        subtitle: Text(guide.subtitle.of(s)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openHandsOn(context, guide.id),
      ),
    );
  }
}
