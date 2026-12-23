import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/back_to_exit.dart';
import '../home/storage_notice.dart';
import '../household/household_sheet.dart';
import '../settings/language_flag.dart';
import '../../state/providers.dart';

/// Erster Start: Haushalt festlegen und sofort loslegen. Ziel: unter
/// 60 Sekunden, ohne Konto und ohne Pflichtfelder.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    return BackToExit(
      message: s.pressBackAgainToExit,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                children: [
                  const StorageNotice(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.kitchen_outlined,
                        size: 48,
                        color: theme.colorScheme.primary,
                      ),
                      const Spacer(),
                      const LanguageFlagButton(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(s.onboardingTitle, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(s.onboardingIntro, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 24),
                  const HouseholdForm(),
                  const SizedBox(height: 24),
                  Text(
                    s.onboardingPrivacy,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () =>
                        ref.read(onboardedProvider.notifier).complete(),
                    child: Text(s.start),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
