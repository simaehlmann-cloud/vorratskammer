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
  double _moisture = 0.18;
  double _stoveKw = 6;

  static const _hoursPerDay = 8.0;
  static const _amountStep = 0.5;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final units = [
      WoodUnit.stacked,
      WoodUnit.loose,
      WoodUnit.solid,
      if (s.isEn) WoodUnit.cord,
    ];
    final unit = _unit ?? (s.imperial ? WoodUnit.cord : WoodUnit.stacked);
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
                  onPressed: _amount > _amountStep
                      ? () => setState(() => _amount -= _amountStep)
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
                  onPressed: _amount < 50
                      ? () => setState(() => _amount += _amountStep)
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
                    onSelected: (_) => setState(() => _unit = u),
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
            const SizedBox(height: 8),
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
          Text(value, style: style),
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
