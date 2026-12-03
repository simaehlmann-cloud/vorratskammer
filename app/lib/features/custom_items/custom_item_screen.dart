import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../data/open_food_facts/off_client.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/inventory/custom_item.dart';
import '../../state/providers.dart';
import 'scanner_screen.dart';

/// Öffnet das Formular für einen neuen oder vorhandenen eigenen Artikel.
Future<void> showCustomItemScreen(
  BuildContext context, {
  CatalogItem? existing,
  Category? category,
  bool scanOnOpen = false,
}) => Navigator.of(context).push(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => CustomItemScreen(
      existing: existing,
      initialCategory: category,
      scanOnOpen: scanOnOpen,
    ),
  ),
);

/// Eigener Artikel (Pro): von Hand oder per Barcode mit Daten aus
/// Open Food Facts. Alles bleibt lokal; online geht nur die Barcode-Nummer.
class CustomItemScreen extends ConsumerStatefulWidget {
  const CustomItemScreen({
    super.key,
    this.existing,
    this.initialCategory,
    this.scanOnOpen = false,
  });

  final CatalogItem? existing;
  final Category? initialCategory;
  final bool scanOnOpen;

  @override
  ConsumerState<CustomItemScreen> createState() => _CustomItemScreenState();
}

class _CustomItemScreenState extends ConsumerState<CustomItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _barcode = TextEditingController();
  final _name = TextEditingController();
  final _unit = TextEditingController(text: 'Stück');
  final _liters = TextEditingController();
  final _kcal = TextEditingController();
  final _target = TextEditingController(text: '1');

  CatalogItem? _existing;
  late Category _category;
  bool _needsCooking = false;
  int _initialQty = 1;
  bool _looking = false;
  String? _lookupNote;
  bool _fromOff = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? Category.food;
    final e = widget.existing;
    if (e != null) _load(e);
    if (widget.scanOnOpen && !kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scan());
    }
  }

  void _load(CatalogItem e) {
    _existing = e;
    _category = e.category;
    _barcode.text = e.barcode ?? '';
    _name.text = e.name;
    _unit.text = e.unit;
    _liters.text = e.liters > 0 ? formatQty(e.liters) : '';
    _kcal.text = e.kcal > 0 ? formatQty(e.kcal) : '';
    _target.text = '${e.target ?? 1}';
    _needsCooking = e.needsCooking;
  }

  @override
  void dispose() {
    for (final c in [_barcode, _name, _unit, _liters, _kcal, _target]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _scan() async {
    final code = await scanBarcode(context);
    if (!mounted || code == null) return;
    _barcode.text = code;
    await _lookup();
  }

  /// Sucht zuerst lokal (schon angelegt?), dann bei Open Food Facts.
  Future<void> _lookup() async {
    final code = _barcode.text.trim();
    if (!isValidGtin(code)) {
      setState(
        () => _lookupNote =
            'Bitte eine gültige EAN (8 oder 13 '
            'Ziffern) eingeben.',
      );
      return;
    }
    final known = ref
        .read(customItemsProvider)
        .where((i) => i.barcode == code && i.id != _existing?.id)
        .firstOrNull;
    if (known != null) {
      setState(() {
        _load(known);
        _lookupNote = 'Diesen Artikel hast du schon angelegt.';
      });
      return;
    }
    setState(() {
      _looking = true;
      _lookupNote = null;
    });
    final result = await ref.read(offClientProvider).lookup(code);
    if (!mounted) return;
    setState(() {
      _looking = false;
      switch (result) {
        case OffFound(:final product):
          _fromOff = true;
          _name.text = product.name;
          final water =
              product.litersPerUnit != null &&
              (product.kcalPerUnit == null || product.kcalPerUnit! < 5);
          if (water) {
            _category = Category.water;
            _liters.text = formatQty(product.litersPerUnit!);
            _unit.text = 'Flasche';
          } else {
            _category = Category.food;
            _unit.text = 'Packung';
            if (product.kcalPerUnit != null) {
              _kcal.text = formatQty(product.kcalPerUnit!);
            }
          }
          _lookupNote = product.kcalPerUnit == null && !water
              ? 'Gefunden. Kalorien pro Packung bitte ergänzen.'
              : 'Gefunden. Bitte Angaben kurz prüfen.';
        case OffNotFound():
          _lookupNote = 'Nicht in Open Food Facts. Bitte von Hand ausfüllen.';
        case OffFailed():
          _lookupNote =
              'Gerade keine Verbindung. Du kannst alles von Hand '
              'ausfüllen.';
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final barcode = _barcode.text.trim();
    final id =
        _existing?.id ??
        customItemId(
          barcode: barcode.isEmpty ? null : barcode,
          now: DateTime.now(),
        );
    final item = buildCustomItem(
      id: id,
      category: _category,
      name: _name.text,
      unit: _unit.text,
      liters: parseDecimal(_liters.text) ?? 0,
      kcal: parseDecimal(_kcal.text) ?? 0,
      needsCooking: _needsCooking,
      target: int.tryParse(_target.text.trim()),
      barcode: barcode,
    );
    final isNew = !ref.read(customItemsProvider).any((i) => i.id == id);
    ref.read(customItemsProvider.notifier).add(item);
    if (isNew && _initialQty > 0 && !item.isChecklist) {
      ref.read(inventoryProvider.notifier).addBatch(id, _initialQty.toDouble());
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final e = _existing!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('„${e.name}“ löschen?'),
        content: const Text(
          'Der Artikel und alle seine Chargen werden '
          'entfernt.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ref.read(customItemsProvider.notifier).remove(e.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = _existing != null;
    final checklist = isChecklistCategory(_category);
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Artikel bearbeiten' : 'Eigener Artikel'),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Artikel löschen',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcode,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 14,
                    decoration: const InputDecoration(
                      labelText: 'Barcode (optional)',
                      helperText: 'Nummer unter dem Strichcode',
                      counterText: '',
                    ),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty || isValidGtin(s)) return null;
                      return 'Kein gültiger Barcode';
                    },
                    onChanged: (_) => setState(() {}),
                    onFieldSubmitted: (_) => _lookup(),
                  ),
                ),
                const SizedBox(width: 8),
                if (_looking)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  IconButton.filledTonal(
                    tooltip: 'Online nachschlagen',
                    onPressed: _lookup,
                    icon: const Icon(Icons.search),
                  ),
                if (!kIsWeb) ...[
                  const SizedBox(width: 4),
                  IconButton.filledTonal(
                    tooltip: 'Barcode scannen',
                    onPressed: _looking ? null : _scan,
                    icon: const Icon(Icons.qr_code_scanner),
                  ),
                ],
              ],
            ),
            if (_lookupNote != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _lookupNote!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Name',
                counterText: '',
              ),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Bitte einen Namen' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Category>(
              initialValue: _category,
              key: ValueKey(_category),
              decoration: const InputDecoration(labelText: 'Bereich'),
              items: [
                for (final c in Category.values)
                  DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: (c) => setState(() => _category = c ?? _category),
            ),
            const SizedBox(height: 16),
            if (!checklist)
              TextFormField(
                controller: _unit,
                maxLength: 20,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Einheit',
                  helperText: 'z. B. Flasche, Dose, Packung, Stück',
                  counterText: '',
                ),
              ),
            if (_category == Category.water) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _liters,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: decimal,
                decoration: InputDecoration(
                  labelText: 'Liter pro ${_unitLabel()}',
                ),
                validator: (v) {
                  final x = parseDecimal(v ?? '');
                  if (x == null || x <= 0) return 'Bitte Liter angeben';
                  if (x > 1000) return 'Bitte prüfen (höchstens 1000 l)';
                  return null;
                },
              ),
            ],
            if (_category == Category.food) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _kcal,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: decimal,
                decoration: InputDecoration(
                  labelText: 'Kilokalorien pro ${_unitLabel()}',
                  helperText: 'steht auf der Packung (kcal je 100 g × Gewicht)',
                ),
                validator: (v) {
                  final x = parseDecimal(v ?? '');
                  if (x == null || x <= 0) return 'Bitte kcal angeben';
                  if (x > 50000) return 'Bitte prüfen (sehr hoch)';
                  return null;
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Muss gekocht werden'),
                subtitle: const Text('zählt bei Stromausfall nur mit Kocher'),
                value: _needsCooking,
                onChanged: (v) => setState(() => _needsCooking = v),
              ),
            ],
            if (!checklist &&
                _category != Category.water &&
                _category != Category.food) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _target,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Sollmenge',
                  helperText: 'wie viele du vorrätig haben möchtest',
                ),
                validator: (v) {
                  final x = int.tryParse(v?.trim() ?? '');
                  if (x == null || x < 1) return 'Mindestens 1';
                  if (x > 999) return 'Höchstens 999';
                  return null;
                },
              ),
            ],
            if (!editing && !checklist) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: Text('Davon jetzt vorhanden')),
                  IconButton(
                    tooltip: 'Weniger',
                    onPressed: _initialQty > 0
                        ? () => setState(() => _initialQty--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  SizedBox(
                    width: 32,
                    child: Text(
                      '$_initialQty',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Mehr',
                    onPressed: _initialQty < 99
                        ? () => setState(() => _initialQty++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _looking ? null : _save,
              child: Text(editing ? 'Speichern' : 'Artikel anlegen'),
            ),
            if (_fromOff || _barcode.text.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Produktdaten: Open Food Facts, Datenbank unter Open '
                'Database License (ODbL). Angaben ohne Gewähr.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _unitLabel() {
    final u = _unit.text.trim();
    return u.isEmpty ? 'Stück' : u;
  }
}
