import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/outdoor/firewood.dart';
import '../../state/providers.dart';

/// Brennholz-Rechner am Holzunterstand: Holzart, Menge mit Raummaß und
/// Holzfeuchte → Wassergehalt, Heizwert, Gewicht, Heizöl-Gleichwert und
/// wie viele Tage ein Kaminofen damit heizt.
class FirewoodCalculator extends ConsumerStatefulWidget {
  const FirewoodCalculator({super.key});

  @override
  ConsumerState<FirewoodCalculator> createState() => _FirewoodCalculatorState();
}

class _FirewoodCalculatorState extends ConsumerState<FirewoodCalculator> {
  WoodSpecies _species = WoodSpecies.beech;
  WoodUnit? _unit;
  double _amount = 2;
  double _moisture = stockMoisture;
  double _stoveKw = typicalStoveKw;
  bool _fromStock = false;

  static const _hoursPerDay = heatingHoursPerDay;

  @override
  void initState() {
    super.initState();
    // Mit dem eigenen Vorrat starten, wenn Brennholz erfasst ist.
    final household = ref.read(householdProvider);
    _species = household.firewoodSpecies;
    final stock = quantityOf(ref.read(inventoryProvider), firewoodId);
    if (stock > 0) {
      _unit = household.firewoodUnit;
      _amount = stock;
      _fromStock = true;
    }
  }

  /// Übernimmt Menge, Einheit und Holzart in den Vorrat.
  void _saveAsStock(WoodUnit unit) {
    ref
        .read(householdProvider.notifier)
        .update(
          (h) => h.copyWith(firewoodUnit: unit, firewoodSpecies: _species),
        );
    ref.read(inventoryProvider.notifier).setTotal(firewoodId, _amount);
    final s = ref.read(stringsProvider);
    setState(() => _fromStock = true);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          s.firewoodSaved(
            '${s.qty(_amount)} ${s.woodUnitName(unit, _amount)} '
            '${_species.label.of(s)}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final units = [
      WoodUnit.stacked,
      WoodUnit.loose,
      WoodUnit.solid,
      WoodUnit.kilogram,
      if (s.isEn) WoodUnit.cord,
    ];
    final unit = _unit ?? ref.read(householdProvider).firewoodUnit;
    final step = unit.step;
    final r = computeFirewood(
      species: _species,
      amount: _amount,
      unit: unit,
      moisture: _moisture,
    );
    final days = r.heatingDays(stoveKw: _stoveKw, hoursPerDay: _hoursPerDay);
    final tooWet = _moisture >= legalMoistureLimit;
    final dryEnough = _moisture <= goodMoisture;

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(text, style: theme.textTheme.labelLarge),
    );

    return Card(
      key: const ValueKey('firewood-calculator'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.firewoodCalcTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            label(s.firewoodSpecies),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final sp in WoodSpecies.values)
                  ChoiceChip(
                    key: ValueKey('wood-${sp.name}'),
                    label: Text(sp.label.of(s)),
                    selected: sp == _species,
                    onSelected: (_) => setState(() => _species = sp),
                  ),
              ],
            ),
            label(s.firewoodAmount),
            Row(
              children: [
                IconButton.outlined(
                  key: const ValueKey('wood-less'),
                  tooltip: s.firewoodLess,
                  onPressed: _amount > step
                      ? () => setState(() => _amount -= step)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Text(
                    '${s.qty(_amount)} ${s.woodUnitShort(unit)}',
                    key: const ValueKey('wood-amount'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton.outlined(
                  key: const ValueKey('wood-more'),
                  tooltip: s.firewoodMore,
                  onPressed: _amount < (unit.isMass ? 5000 : 50)
                      ? () => setState(() => _amount += step)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final u in units)
                  ChoiceChip(
                    key: ValueKey('unit-${u.name}'),
                    label: Text(s.woodUnit(u)),
                    selected: u == unit,
                    onSelected: (_) => setState(() {
                      // Menge mitnehmen, damit es dieselbe Holzmenge bleibt.
                      final converted = convertWood(
                        amount: _amount,
                        from: unit,
                        to: u,
                        species: _species,
                        moisture: _moisture,
                      );
                      _amount = u.isMass
                          ? (converted / 5).round() * 5.0
                          : (converted / 0.5).round() * 0.5;
                      if (_amount < u.step) _amount = u.step;
                      _unit = u;
                    }),
                  ),
              ],
            ),
            label(s.firewoodMoisture(s.percent(_moisture))),
            Slider(
              key: const ValueKey('wood-moisture'),
              value: _moisture,
              min: 0.10,
              max: 0.60,
              divisions: 50,
              label: s.percent(_moisture),
              onChanged: (v) => setState(() => _moisture = v),
            ),
            Text(
              s.firewoodWaterContent(s.percent(r.waterContent)),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            _Verdict(
              color: tooWet
                  ? scheme.errorContainer
                  : dryEnough
                  ? scheme.primaryContainer
                  : scheme.secondaryContainer,
              icon: tooWet
                  ? Icons.water_drop
                  : dryEnough
                  ? Icons.check_circle_outline
                  : Icons.info_outline,
              text: tooWet
                  ? s.firewoodTooWet
                  : dryEnough
                  ? s.firewoodDry
                  : s.firewoodAlmost,
            ),
            const Divider(height: 32),
            _ResultRow(
              key: const ValueKey('wood-kwh'),
              label: s.firewoodEnergy,
              value: '${s.int_(_round(r.kwh, 10))} kWh',
              strong: true,
            ),
            _ResultRow(
              label: s.firewoodOil,
              value: s.firewoodOilValue(r.oilLiters),
            ),
            _ResultRow(
              label: s.firewoodWeight,
              value: s.weightKg(_round(r.weightKg, 10)),
            ),
            _ResultRow(
              label: s.firewoodPerKg,
              value: '${s.qty(_round(r.kwhPerKg, 0.1))} kWh/kg',
            ),
            label(s.firewoodStove),
            Wrap(
              spacing: 6,
              children: [
                for (final kw in const [4.0, 6.0, 8.0])
                  ChoiceChip(
                    key: ValueKey('stove-${kw.toInt()}'),
                    label: Text('${kw.toInt()} kW'),
                    selected: kw == _stoveKw,
                    onSelected: (_) => setState(() => _stoveKw = kw),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _ResultRow(
              key: const ValueKey('wood-days'),
              label: s.firewoodDays(_hoursPerDay.toInt()),
              value: s.firewoodDaysValue(days),
              strong: true,
            ),
            const SizedBox(height: 12),
            if (_fromStock)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  s.firewoodFromStock,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            OutlinedButton.icon(
              key: const ValueKey('wood-save-stock'),
              onPressed: () => _saveAsStock(unit),
              icon: const Icon(Icons.inventory_2_outlined),
              label: Text(s.firewoodSaveStock),
            ),
            const SizedBox(height: 12),
            Text(s.firewoodNote, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

double _round(double v, double step) => (v / step).round() * step;

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(child: Text(value, style: style)),
        ],
      ),
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict({required this.color, required this.icon, required this.text});

  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('wood-verdict'),
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
