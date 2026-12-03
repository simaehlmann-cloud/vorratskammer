import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/calculation/supply_calculator.dart';
import '../../domain/scenarios/scenario.dart';
import '../gaps/gaps_card.dart';
import '../household/household_sheet.dart';
import '../list/inventory_list_view.dart';
import '../room/room_view.dart';
import '../../state/providers.dart';

enum _View { room, list }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  _View _view = _View.room;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vorratskammer'),
        actions: [
          IconButton(
            tooltip: _view == _View.room ? 'Liste' : 'Raum',
            icon: Icon(
              _view == _View.room
                  ? Icons.view_list_outlined
                  : Icons.home_outlined,
            ),
            onPressed: () => setState(
              () => _view = _view == _View.room ? _View.list : _View.room,
            ),
          ),
          IconButton(
            tooltip: 'Haushalt',
            icon: const Icon(Icons.groups_outlined),
            onPressed: () => showHouseholdSheet(context),
          ),
          PopupMenuButton<String>(
            tooltip: 'Mehr',
            onSelected: (v) {
              final inv = ref.read(inventoryProvider.notifier);
              if (v == 'demo') inv.loadDemo(ref.read(todayProvider));
              if (v == 'clear') inv.clear();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'demo', child: Text('Beispielvorrat laden')),
              PopupMenuItem(value: 'clear', child: Text('Vorrat leeren')),
            ],
          ),
        ],
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Die Empfehlungen konnten nicht geladen werden.\n$e'),
          ),
        ),
        data: (_) => SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: _SummaryCard(),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: _ScenarioSwitch(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: switch (_view) {
                  _View.room => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    children: const [
                      RoomView(),
                      SizedBox(height: 12),
                      GapsCard(),
                    ],
                  ),
                  _View.list => const InventoryListView(),
                },
              ),
              const _Disclaimer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends ConsumerWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(supplyResultProvider);
    final household = ref.watch(householdProvider);
    if (r == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final ratio = (r.daysCovered / r.targetDays).clamp(0.0, 1.0);
    final color = AppColors.forRatio(ratio);

    final hint = switch (r.bottleneck) {
      Bottleneck.none => 'Ziel erreicht. Prima!',
      Bottleneck.water =>
        'Engpass: Wasser – es fehlen ${r.waterMissing.ceil()} l',
      Bottleneck.food =>
        r.kcalExcludedByScenario > 0
            ? 'Engpass: Essen – ohne Kocher und Brennstoff bleibt Kochbares liegen'
            : 'Engpass: Essen – es fehlen ca. ${(r.kcalMissing / 1000).ceil()}.000 kcal',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: ratio,
                    strokeWidth: 7,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.15),
                  ),
                  Center(
                    child: Text(
                      '${r.daysCovered}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${r.daysCovered} von ${r.targetDays} Tagen versorgt',
                    key: const ValueKey('summary-days'),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(hint, style: theme.textTheme.bodySmall),
                  Text(
                    '${household.people} Personen'
                    '${household.pets.values.fold(0, (a, b) => a + b) > 0 ? ' + Haustiere' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScenarioSwitch extends ConsumerWidget {
  const _ScenarioSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(scenarioProvider);
    return SegmentedButton<Scenario>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: Scenario.standard, label: Text('Standard')),
        ButtonSegment(
          value: Scenario.blackout,
          label: Text('Stromausfall'),
          icon: Icon(Icons.power_off_outlined),
        ),
      ],
      selected: {s},
      onSelectionChanged: (v) =>
          ref.read(scenarioProvider.notifier).select(v.first),
    );
  }
}

class _Disclaimer extends ConsumerWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final std = ref.watch(appDataProvider).value?.standard;
    if (std == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        'Richtwerte ohne Gewähr, orientiert an: ${std.sourceName} '
        '(Stand ${std.sourceAsOf}).'
        '${std.unverifiedValues.isNotEmpty ? ' Prototyp: einige Werte noch ungeprüft.' : ''}',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        textAlign: TextAlign.center,
      ),
    );
  }
}
