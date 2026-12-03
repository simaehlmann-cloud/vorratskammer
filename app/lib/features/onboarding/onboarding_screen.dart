import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../household/household_sheet.dart';
import '../../state/providers.dart';

/// Erster Start: Haushalt festlegen und sofort loslegen. Ziel: unter
/// 60 Sekunden, ohne Konto und ohne Pflichtfelder.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              children: [
                Icon(
                  Icons.kitchen_outlined,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Notvorrat einfach planen',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Sag uns kurz, wer bei euch wohnt. Daraus berechnen wir, '
                  'wie viele Tage euer Vorrat im Ernstfall reicht.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                const HouseholdForm(),
                const SizedBox(height: 24),
                Text(
                  'Alle Angaben bleiben auf diesem Gerät. Kein Konto, keine '
                  'Cloud. Die Mengen sind Richtwerte nach öffentlichen '
                  'Empfehlungen, ohne Gewähr.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      ref.read(onboardedProvider.notifier).complete(),
                  child: const Text('Los geht’s'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
