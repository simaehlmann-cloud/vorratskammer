import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/back_to_exit.dart';
import '../../core/theme.dart';
import 'storage_notice.dart';
import '../../domain/inventory/catalog.dart';
import '../pro/pro_sheet.dart';
import '../../domain/calculation/supply_calculator.dart';
import '../../domain/scenarios/scenario.dart';
import '../../domain/scenarios/scenario_impact.dart';
import '../custom_items/custom_item_screen.dart';
import '../legal/about_app_screen.dart';
import '../celebrate/celebration.dart';
import '../gaps/gaps_card.dart';
import '../export_pdf/pdf_export.dart';
import '../expiry/expiry_screen.dart';
import '../shopping/shopping_list_screen.dart';
import '../household/household_sheet.dart';
import '../kitchen/kitchen_screen.dart';
import '../medicine/medicine_cabinet_screen.dart';
import '../outdoor/outdoor_screen.dart';
import '../list/inventory_list_view.dart';
import '../reminders/reminders_sheet.dart';
import '../room/room_fullscreen.dart';
import '../room/room_view.dart';
import '../sync/sync_sheet.dart';
import '../../state/providers.dart';
import '../settings/language_flag.dart';
import '../settings/settings_screen.dart';
import '../common/page_layout.dart';

enum _View { room, list }

enum _Menu {
  kitchen,
  outdoor,
  medicine,
  addItem,
  reminders,
  sync,
  pro,
  shopping,
  inventoryPdf,
  settings,
  about,
  demo,
  clear,
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  _View _view = _View.room;

  Future<void> _onMenu(_Menu m) async {
    final inv = ref.read(inventoryProvider.notifier);
    final s = ref.read(stringsProvider);
    switch (m) {
      case _Menu.kitchen:
        await openWithPro(
          context,
          ref,
          reason: s.proReasonKitchen,
          open: () => showKitchen(context),
        );
      case _Menu.outdoor:
        await openWithPro(
          context,
          ref,
          reason: s.proReasonOutdoor,
          open: () => showOutdoor(context),
        );
      case _Menu.medicine:
        await openWithPro(
          context,
          ref,
          reason: s.proReasonCabinet,
          open: () => showMedicineCabinet(context),
        );
      case _Menu.addItem:
        if (requirePro(context, ref, reason: s.proReasonCustom)) {
          await showCustomItemScreen(context, scanOnOpen: !kIsWeb);
        }
      case _Menu.reminders:
        await showRemindersSheet(context);
      case _Menu.sync:
        await showSyncSheet(context);
      case _Menu.pro:
        await showProSheet(context);
      case _Menu.shopping:
        await showShoppingList(context);
      case _Menu.inventoryPdf:
        await exportPdf(context, ref, PdfKind.inventory);
      case _Menu.settings:
        await showSettings(context);
      case _Menu.about:
        await Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const AboutAppScreen()));
      case _Menu.demo:
        if (ref.read(inventoryProvider).isEmpty ||
            await _confirm(s.confirmDemoTitle, s.confirmDemoText)) {
          inv.loadDemo(ref.read(todayProvider));
        }
      case _Menu.clear:
        if (await _confirm(s.confirmClearTitle, s.confirmClearText)) {
          inv.clear();
        }
    }
  }

  Future<bool> _confirm(String title, String text) async {
    final s = ref.read(stringsProvider);
    final ok = await showDialog<bool>(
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
            child: Text(s.yes),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final locked = !ref.watch(proProvider);
    final data = ref.watch(appDataProvider);
    final s = ref.watch(stringsProvider);

    return CelebrationListener(
      child: BackToExit(
        message: s.pressBackAgainToExit,
        // Aus der Liste führt „Zurück“ erst in den Raum.
        onBack: () {
          if (_view == _View.room) return false;
          setState(() => _view = _View.room);
          return true;
        },
        child: Scaffold(
          appBar: AppBar(
            title: FittedTitle(s.appName),
            actions: [
              const LanguageFlagButton(),
              IconButton(
                tooltip: _view == _View.room ? s.menuList : s.menuRoom,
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
                tooltip: s.menuHousehold,
                icon: const Icon(Icons.groups_outlined),
                onPressed: () => showHouseholdSheet(context),
              ),
              PopupMenuButton<_Menu>(
                tooltip: s.more,
                onSelected: _onMenu,
                itemBuilder: (_) => [
                  _lockable(_Menu.kitchen, s.menuKitchen, locked),
                  _lockable(_Menu.outdoor, s.menuOutdoor, locked),
                  _lockable(_Menu.medicine, s.menuMedicine, locked),
                  const PopupMenuDivider(),
                  _lockable(_Menu.addItem, s.menuAddItem, locked),
                  PopupMenuItem(
                    value: _Menu.reminders,
                    child: Text(s.menuReminders),
                  ),
                  PopupMenuItem(value: _Menu.sync, child: Text(s.menuSync)),
                  PopupMenuItem(value: _Menu.pro, child: Text(s.menuPro)),
                  PopupMenuItem(
                    value: _Menu.shopping,
                    child: Text(s.shoppingList),
                  ),
                  PopupMenuItem(
                    value: _Menu.inventoryPdf,
                    child: Text(s.menuInventoryPdf),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: _Menu.settings,
                    child: Text(s.menuSettings),
                  ),
                  PopupMenuItem(value: _Menu.about, child: Text(s.menuAbout)),
                  const PopupMenuDivider(),
                  PopupMenuItem(value: _Menu.demo, child: Text(s.menuDemo)),
                  PopupMenuItem(value: _Menu.clear, child: Text(s.menuClear)),
                ],
              ),
            ],
          ),
          body: data.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(s.loadError(e)),
              ),
            ),
            data: (_) => SafeArea(
              child: LayoutBuilder(
                builder: (context, box) {
                  const header = [
                    StorageNotice(),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: _SummaryCard(),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: _ScenarioSwitch(),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: _ScenarioInfo(),
                    ),
                    SizedBox(height: 8),
                    ExpiryBanner(),
                  ];
                  // Niedrige Fenster (Handy quer): alles scrollt gemeinsam, der
                  // Raum füllt dann genau die Fensterhöhe und bleibt ganz sichtbar.
                  // Ebenso bei sehr großer Schrift.
                  final compact =
                      box.maxHeight < _compactHeight || largeText(context);
                  if (compact && _view == _View.list) {
                    return NestedScrollView(
                      headerSliverBuilder: (_, _) => const [
                        SliverToBoxAdapter(child: Column(children: header)),
                      ],
                      body: const InventoryListView(),
                    );
                  }
                  if (compact) {
                    return ListView(
                      padding: const EdgeInsets.only(bottom: 8),
                      children: [
                        ...header,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: RoomView(
                            maxHeight: box.maxHeight - 16,
                            onFullscreen: () => showRoomFullscreen(context),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: GapsCard(),
                        ),
                        const _Disclaimer(),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      ...header,
                      Expanded(
                        child: switch (_view) {
                          _View.room => const _RoomPane(),
                          _View.list => const InventoryListView(),
                        },
                      ),
                      const _Disclaimer(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Unter dieser Höhe (z. B. Handy quer) scrollt die ganze Seite.
const _compactHeight = 520.0;

/// Raum + Lückenliste. Der Raum passt immer ganz in die verfügbare Höhe;
/// auf breiten Fenstern steht die Lückenliste daneben.
class _RoomPane extends StatelessWidget {
  const _RoomPane();

  /// Ab dieser Breite stehen Raum und Lückenliste nebeneinander, aber nur
  /// im Querformat: Hochkant wird der Raum über der Liste viel größer.
  static const _wideBreakpoint = 900.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Mindesthöhe, damit der Raum auch quer auf dem Handy erkennbar bleibt.
        final roomHeight = (box.maxHeight - 8).clamp(160.0, double.infinity);
        if (box.maxWidth >= _wideBreakpoint &&
            box.maxWidth > box.maxHeight * 1.25) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: RoomView(
                    maxHeight: roomHeight,
                    onFullscreen: () => showRoomFullscreen(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ListView(children: const [GapsCard()]),
                ),
              ],
            ),
          );
        }
        // Der Raum steht mittig im freien Platz über der eingeklappten
        // Lückenliste; erst die ausgeklappte Liste lässt die Seite scrollen.
        final stage = (box.maxHeight - 8 - _gapsReserve).clamp(
          160.0,
          double.infinity,
        );
        // Schmaler Rand, damit der Raum hochkant möglichst breit wird.
        return ListView(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          children: [
            SizedBox(
              height: stage,
              child: RoomView(
                maxHeight: stage,
                alignment: Alignment.center,
                onFullscreen: () => showRoomFullscreen(context),
              ),
            ),
            const SizedBox(height: 12),
            const GapsCard(),
          ],
        );
      },
    );
  }
}

/// Platz für Abstand und eingeklappte Lückenkarte unter dem Raum.
const _gapsReserve = 12.0 + 72.0;

class _SummaryCard extends ConsumerWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(supplyResultProvider);
    final household = ref.watch(householdProvider);
    final s = ref.watch(stringsProvider);
    if (r == null) return const SizedBox.shrink();
    final theme = Theme.of(context);

    final String ringText, title, hint;
    final double ratio;
    if (r.scenario == Scenario.evacuation) {
      // Bei Evakuierung zählt nicht der Vorrat, sondern ob Rucksack und
      // Dokumente bereit sind.
      final bag = r.equipment[Category.goBag];
      final docs = r.equipment[Category.documents];
      ratio = r.coverageOf(Category.goBag);
      ringText = '${(ratio * 100).round()}';
      title = s.goBagPacked(ratio);
      hint = s.goBagHint(
        bag?.complete ?? 0,
        bag?.items ?? 0,
        docs?.complete ?? 0,
        docs?.items ?? 0,
      );
    } else {
      ratio = (r.daysCovered / r.targetDays).clamp(0.0, 1.0);
      ringText = '${r.daysCovered}';
      title = s.daysCovered(r.daysCovered, r.targetDays);
      hint = switch (r.bottleneck) {
        Bottleneck.none => s.goalReached,
        Bottleneck.water => s.bottleneckWater(r.waterMissing),
        Bottleneck.food =>
          r.kcalExcludedByScenario > 0
              ? s.bottleneckFoodNoStove
              : s.bottleneckFood(r.kcalMissing),
      };
    }
    final color = AppColors.forRatio(ratio);
    final pets = household.pets.values.fold(0, (a, b) => a + b);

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
                      ringText,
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
                    title,
                    key: const ValueKey('summary-days'),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(hint, style: theme.textTheme.bodySmall),
                  Text(
                    s.people(household.people, pets: pets > 0),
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

/// Szenario-Auswahl als waagerecht scrollbare Chips. Pro-Szenarien zeigen
/// ein Schloss, solange Pro nicht freigeschaltet ist.
class _ScenarioSwitch extends ConsumerWidget {
  const _ScenarioSwitch();

  static const _icons = {
    Scenario.standard: Icons.checklist_outlined,
    Scenario.blackout: Icons.power_off_outlined,
    Scenario.waterOutage: Icons.water_drop_outlined,
    Scenario.evacuation: Icons.directions_run_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(scenarioProvider);
    final pro = ref.watch(proProvider);
    final strings = ref.watch(stringsProvider);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final s in Scenario.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Builder(
                builder: (chipContext) => ChoiceChip(
                  avatar: Icon(
                    s.pro && !pro ? Icons.lock_outline : _icons[s],
                    size: 18,
                  ),
                  label: Text(strings.scenario(s)),
                  selected: current == s,
                  showCheckmark: false,
                  tooltip: s.pro && !pro
                      ? strings.scenarioLocked(strings.scenario(s))
                      : strings.scenario(s),
                  onSelected: (_) {
                    if (!ref.read(scenarioProvider.notifier).select(s)) {
                      showProSheet(
                        context,
                        reason: strings.scenarioProReason(strings.scenario(s)),
                      );
                      return;
                    }
                    // Gewählten Chip ganz ins Bild holen (schmale Displays).
                    Scrollable.ensureVisible(
                      chipContext,
                      alignment: 0.5,
                      duration: const Duration(milliseconds: 250),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Erklärt das gewählte Szenario und seine Wirkung auf den eigenen Vorrat.
class _ScenarioInfo extends ConsumerWidget {
  const _ScenarioInfo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scenario = ref.watch(scenarioProvider);
    final r = ref.watch(supplyResultProvider);
    final std = ref.watch(standardResultProvider);
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final impact = r != null && std != null ? scenarioImpact(r, std, s) : null;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: Container(
        key: ValueKey(scenario),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: scenario == Scenario.standard
              ? Colors.transparent
              : theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.scenarioDescription(scenario),
                style: theme.textTheme.bodySmall,
              ),
              if (impact != null) ...[
                const SizedBox(height: 4),
                Text(
                  impact,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Disclaimer extends ConsumerWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final std = ref.watch(appDataProvider).value?.standard;
    if (std == null) return const SizedBox.shrink();
    final s = ref.watch(stringsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        s.disclaimer(
          std.sourceName,
          std.sourceAsOf,
          unverified: std.unverifiedValues.isNotEmpty,
        ),
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Menüeintrag, der ohne Vollversion ein Schloss zeigt.
PopupMenuItem<_Menu> _lockable(_Menu value, String text, bool locked) =>
    PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Expanded(child: Text(text)),
          if (locked) ...[
            const SizedBox(width: 12),
            const Icon(Icons.lock_outline, size: 18),
          ],
        ],
      ),
    );
