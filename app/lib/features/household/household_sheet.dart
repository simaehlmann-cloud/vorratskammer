import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/standards/country_standard.dart';
import '../../domain/outdoor/firewood.dart' show firewoodId;
import '../../domain/standards/countries.dart';
import '../../state/providers.dart';

Future<void> showHouseholdSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const HouseholdSheet(),
    );

/// Haushaltsprofil im Bottom Sheet.
class HouseholdSheet extends ConsumerWidget {
  const HouseholdSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ref.watch(stringsProvider).household,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const HouseholdForm(),
        ],
      ),
    );
  }
}

/// Eingaben zum Haushalt: Personen, Haustiere, Zielzeitraum.
/// Wird im Bottom Sheet und im Onboarding genutzt.
class HouseholdForm extends ConsumerWidget {
  const HouseholdForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = ref.watch(householdProvider);
    final notifier = ref.read(householdProvider.notifier);
    final standard = ref.watch(appDataProvider).value?.standard;
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    void setPet(PetType t, int v) =>
        notifier.update((x) => x.copyWith(pets: {...x.pets, t: v}));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.country, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final c in countries)
              ChoiceChip(
                label: Text(s.countryName(c.code)),
                selected: h.country == c.code,
                // Neues Land: Empfehlung des Landes als Dauer übernehmen.
                onSelected: (_) {
                  // Vorhandenes Brennholz behält seine Einheit, sonst
                  // würden aus 3 Raummetern stillschweigend 3 Cord.
                  final hasWood =
                      quantityOf(ref.read(inventoryProvider), firewoodId) > 0;
                  notifier.update(
                    (x) => x.country == c.code
                        ? x
                        : x.copyWith(
                            country: c.code,
                            targetDays: c.defaultDays,
                            firewoodUnit: hasWood ? x.firewoodUnit : null,
                          ),
                  );
                },
              ),
          ],
        ),
        if (standard?.hint case final hint?
            when standard!.country.toLowerCase() == h.country) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(hint, style: theme.textTheme.bodySmall)),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _Stepper(
          label: s.adults,
          value: h.adults,
          min: 1,
          onChanged: (v) => notifier.update((x) => x.copyWith(adults: v)),
        ),
        _Stepper(
          label: s.children,
          value: h.children,
          onChanged: (v) => notifier.update((x) => x.copyWith(children: v)),
        ),
        _Stepper(
          label: s.babies,
          value: h.babies,
          onChanged: (v) => notifier.update((x) => x.copyWith(babies: v)),
        ),
        _Stepper(
          label: s.dogs,
          value: h.pets[PetType.dog] ?? 0,
          onChanged: (v) => setPet(PetType.dog, v),
        ),
        _Stepper(
          label: s.cats,
          value: h.pets[PetType.cat] ?? 0,
          onChanged: (v) => setPet(PetType.cat, v),
        ),
        const SizedBox(height: 16),
        Text(s.planFor, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final d in standard?.dayOptions ?? const [3, 10, 14])
              ChoiceChip(
                label: Text(
                  s.dayOption(d, recommended: d == standard?.defaultDays),
                ),
                selected: h.targetDays == d,
                onSelected: (_) =>
                    notifier.update((x) => x.copyWith(targetDays: d)),
              ),
          ],
        ),
      ],
    );
  }
}

class _Stepper extends ConsumerWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
  });

  static const max = 20;

  final String label;
  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          tooltip: s.decrease(label),
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: s.increase(label),
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
