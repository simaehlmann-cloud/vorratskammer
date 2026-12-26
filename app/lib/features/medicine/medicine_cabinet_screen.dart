import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/inventory/catalog.dart';
import '../../domain/medicine/medicine_cabinet.dart';
import '../../state/providers.dart';
import '../../domain/medicine/health_notice.dart';
import '../common/guide_icons.dart';
import '../common/health_notice.dart';
import '../detail_card/detail_sheet.dart';
import '../common/page_layout.dart';

Future<void> showMedicineCabinet(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const MedicineCabinetScreen()));

/// Die Hausapotheke: Der Schrank aus dem Vorratsraum öffnet sich, jeder
/// Gegenstand darin lässt sich antippen.
class MedicineCabinetScreen extends ConsumerStatefulWidget {
  const MedicineCabinetScreen({super.key});

  @override
  ConsumerState<MedicineCabinetScreen> createState() =>
      _MedicineCabinetScreenState();
}

class _MedicineCabinetScreenState extends ConsumerState<MedicineCabinetScreen>
    with SingleTickerProviderStateMixin {
  // Die ersten 25 % der Laufzeit bleibt der Schrank zu (siehe _Cabinet),
  // damit man ihn nach dem Seitenwechsel kurz geschlossen sieht.
  late final AnimationController _doors = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
    reverseDuration: const Duration(milliseconds: 900),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Beim Hereinkommen öffnet sich der Schrank. Ohne Animationen
    // (Bedienungshilfen) steht er gleich offen.
    if (MediaQuery.disableAnimationsOf(context)) {
      _doors.value = 1;
    } else {
      _doors.forward();
    }
  }

  @override
  void dispose() {
    _doors.dispose();
    super.dispose();
  }

  void _toggle() =>
      _doors.status == AnimationStatus.forward || _doors.value > 0.5
      ? _doors.reverse()
      : _doors.forward();

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.cabinetTitle),
        actions: [
          AnimatedBuilder(
            animation: _doors,
            builder: (context, _) {
              final open = _doors.value > 0.5;
              return IconButton(
                key: const Key('cabinet-toggle'),
                tooltip: open ? s.cabinetClose : s.cabinetOpen,
                onPressed: _toggle,
                icon: Icon(open ? Icons.door_front_door : Icons.meeting_room),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: readingInsets(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 32),
        ),
        children: [
          const HealthNotice(
            kind: HealthNoticeKind.medicine,
            margin: EdgeInsets.only(bottom: 24),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: _Cabinet(doors: _doors, onClosedTap: _toggle),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            s.cabinetHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('cabinet-stock'),
            onPressed: () => showCategorySheet(context, Category.health),
            icon: const Icon(Icons.inventory_2_outlined),
            label: Text(s.cabinetStock),
          ),
          const SizedBox(height: 16),
          Text(cabinetDisclaimer.of(s), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Der Schrank: Innenraum mit drei Fächern, davor zwei Türen, die sich um
/// ihre Scharniere nach außen drehen.
class _Cabinet extends StatelessWidget {
  const _Cabinet({required this.doors, required this.onClosedTap});

  final Animation<double> doors;
  final VoidCallback onClosedTap;

  static const _curve = Interval(0.25, 1, curve: Curves.easeInOutCubic);
  static const _frame = Color(0xFFF4F2EC);
  static const _inside = Color(0xFFE7E2D6);
  static const _shelf = Color(0xFFB98B5E);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.74,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _frame,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final half = box.maxWidth / 2;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Innenraum mit Fächern
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _inside,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        for (final shelf in CabinetShelf.values)
                          Expanded(child: _ShelfRow(shelf: shelf)),
                      ],
                    ),
                  ),
                ),
                // Türen
                AnimatedBuilder(
                  animation: doors,
                  builder: (context, _) {
                    final t = _curve.transform(doors.value);
                    final angle = t * math.pi * 0.62;
                    // Offen: Türen lassen Tipps auf die Fächer durch.
                    return IgnorePointer(
                      ignoring: t > 0.3,
                      child: GestureDetector(
                        key: const Key('cabinet-doors'),
                        onTap: onClosedTap,
                        // Für Screenreader gibt es den Knopf darunter.
                        excludeFromSemantics: true,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              width: half,
                              child: Transform(
                                alignment: Alignment.centerLeft,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.0006)
                                  ..rotateY(angle),
                                child: const _Door(left: true),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              width: half,
                              child: Transform(
                                alignment: Alignment.centerRight,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.0006)
                                  ..rotateY(-angle),
                                child: const _Door(left: false),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ShelfRow extends ConsumerWidget {
  const _ShelfRow({required this.shelf});

  final CabinetShelf shelf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final items = cabinetItems.where((i) => i.shelf == shelf).toList();
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _Cabinet._shelf, width: 5)),
      ),
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final item in items)
            Expanded(
              child: Semantics(
                button: true,
                label: item.name.of(s),
                excludeSemantics: true,
                child: InkWell(
                  key: ValueKey('cabinet-${item.id}'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _showItem(context, item),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: FittedBox(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                guideIcon(item.icon),
                                color: const Color(0xFFB3412F),
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.name.of(s),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            height: 1.1,
                            color: Color(0xFF3B352C),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Eine Schranktür; das rote Kreuz liegt halb auf jeder Tür, damit es bei
/// geschlossenem Schrank ganz zu sehen ist.
class _Door extends StatelessWidget {
  const _Door({required this.left});

  final bool left;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DoorPainter(left: left),
    child: const SizedBox.expand(),
  );
}

class _DoorPainter extends CustomPainter {
  const _DoorPainter({required this.left});

  final bool left;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final panel = RRect.fromRectAndRadius(
      r.deflate(1),
      const Radius.circular(6),
    );
    canvas.drawRRect(panel, Paint()..color = const Color(0xFFFBFAF7));
    canvas.drawRRect(
      panel,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFD8D3C8),
    );
    // Füllung (Kassette)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        r.deflate(size.width * 0.12),
        const Radius.circular(4),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFE6E1D6),
    );
    // Halbes Kreuz an der Innenkante
    final c = Offset(left ? size.width : 0, size.height * 0.45);
    final arm = size.width * 0.36;
    final bar = arm * 0.36;
    final red = Paint()..color = const Color(0xFFC8372B);
    canvas.save();
    canvas.clipRect(r);
    canvas.drawRect(
      Rect.fromCenter(center: c, width: arm * 2, height: bar),
      red,
    );
    canvas.drawRect(
      Rect.fromCenter(center: c, width: bar, height: arm * 2),
      red,
    );
    canvas.restore();
    // Griff
    final knob = Offset(left ? size.width - 12 : 12, size.height * 0.78);
    canvas.drawCircle(knob, 5, Paint()..color = const Color(0xFFB0AA9F));
  }

  @override
  bool shouldRepaint(_DoorPainter old) => old.left != left;
}

void _showItem(BuildContext context, CabinetItem item) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ItemSheet(item: item),
  );
}

class _ItemSheet extends ConsumerWidget {
  const _ItemSheet({required this.item});

  final CabinetItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final catalog = ref.watch(catalogProvider);
    final batches = ref.watch(inventoryProvider);
    final linked = item.catalogId == null ? null : catalog?[item.catalogId!];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(guideIcon(item.icon), color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(item.name.of(s), style: theme.textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(s.cabinetWhat, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(item.what.of(s)),
          const SizedBox(height: 12),
          Text(s.cabinetTip, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(item.tip.of(s)),
          if (linked != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  quantityOf(batches, linked.id) > 0
                      ? Icons.check_circle_outline
                      : Icons.radio_button_unchecked,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.cabinetInStock(
                      linked.name,
                      quantityOf(batches, linked.id) > 0,
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(cabinetDisclaimer.of(s), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
