import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../data/open_food_facts/off_client.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/inventory/custom_item.dart';
import '../../l10n/strings.dart';
import '../../state/providers.dart';
import 'scanner_screen.dart';
import '../common/page_layout.dart';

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
  final _unit = TextEditingController();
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

  S get _s => ref.read(stringsProvider);

  @override
  void initState() {
    super.initState();
    // Hier und nicht erst beim Zeichnen: Rucksack und Dokumente zeigen das
    // Feld nie, und beim Aufräumen wäre `ref` schon ungültig.
    _unit.text = _s.defaultUnit;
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
    _liters.text = e.liters > 0 ? _s.exact(e.liters) : '';
    _kcal.text = e.kcal > 0 ? _s.exact(e.kcal) : '';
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
      setState(() => _lookupNote = _s.invalidEan);
      return;
    }
    final known = ref
        .read(customItemsProvider)
        .where((i) => i.barcode == code && i.id != _existing?.id)
        .firstOrNull;
    if (known != null) {
      setState(() {
        _load(known);
        _lookupNote = _s.alreadyCreated;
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
            _liters.text = _s.exact(product.litersPerUnit!);
            _unit.text = _s.unitBottle;
          } else {
            _category = Category.food;
            _unit.text = _s.unitPack;
            if (product.kcalPerUnit != null) {
              _kcal.text = '${product.kcalPerUnit!.round()}';
            }
          }
          _lookupNote = product.kcalPerUnit == null && !water
              ? _s.foundAddKcal
              : _s.foundCheck;
        case OffNotFound():
          _lookupNote = _s.notInOff;
        case OffFailed():
          _lookupNote = _s.offOffline;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final barcode = _barcode.text.trim();
    final items = ref.read(customItemsProvider);
    var id =
        _existing?.id ??
        customItemId(
          barcode: barcode.isEmpty ? null : barcode,
          now: DateTime.now(),
        );
    // Die ID kann einem Artikel gehören, dessen Barcode inzwischen geändert
    // wurde. Den nicht überschreiben.
    if (_existing == null && items.any((i) => i.id == id)) {
      id = customItemId(now: DateTime.now());
    }
    final item = buildCustomItem(
      id: id,
      category: _category,
      name: _name.text,
      unit: _unit.text,
      fallbackUnit: _s.defaultUnit,
      doneUnit: _s.isEn ? 'done' : 'erledigt',
      liters: parseDecimal(_liters.text) ?? 0,
      kcal: parseDecimal(_kcal.text, grouped: true) ?? 0,
      needsCooking: _needsCooking,
      target: int.tryParse(_target.text.trim()),
      barcode: barcode,
    );
    final isNew = !items.any((i) => i.id == id);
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
        title: Text(_s.deleteItemTitle(e.name)),
        content: Text(_s.deleteItemText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_s.delete),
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
    final s = ref.watch(stringsProvider);
    final editing = _existing != null;
    final checklist = isChecklistCategory(_category);
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? s.editItem : s.ownItem),
        actions: [
          if (editing)
            IconButton(
              tooltip: s.deleteItem,
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: readingInsets(context, const EdgeInsets.all(16)),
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
                    decoration: InputDecoration(
                      labelText: s.barcodeOptional,
                      helperText: s.barcodeHelper,
                      counterText: '',
                    ),
                    validator: (v) {
                      final code = v?.trim() ?? '';
                      if (code.isEmpty) return null;
                      if (!isValidGtin(code)) return s.barcodeInvalid;
                      final taken = ref
                          .read(customItemsProvider)
                          .any(
                            (i) => i.barcode == code && i.id != _existing?.id,
                          );
                      return taken ? s.alreadyCreated : null;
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
                    tooltip: s.lookupOnline,
                    onPressed: _lookup,
                    icon: const Icon(Icons.search),
                  ),
                if (!kIsWeb) ...[
                  const SizedBox(width: 4),
                  IconButton.filledTonal(
                    tooltip: s.scanBarcode,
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
              decoration: InputDecoration(labelText: s.name, counterText: ''),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? s.nameMissing : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Category>(
              initialValue: _category,
              isExpanded: true,
              key: ValueKey(_category),
              decoration: InputDecoration(labelText: s.area),
              items: [
                for (final c in Category.values)
                  DropdownMenuItem(value: c, child: Text(s.category(c))),
              ],
              onChanged: (c) => setState(() => _category = c ?? _category),
            ),
            const SizedBox(height: 16),
            if (!checklist)
              TextFormField(
                controller: _unit,
                maxLength: 20,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: s.unit,
                  helperText: s.unitHelper,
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
                  labelText: s.litersPer(_unitLabel()),
                ),
                validator: (v) {
                  final x = parseDecimal(v ?? '');
                  if (x == null || x <= 0) return s.litersMissing;
                  if (x > 1000) return s.litersTooHigh;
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
                  labelText: s.kcalPer(_unitLabel()),
                  helperText: s.kcalHelper,
                ),
                validator: (v) {
                  final x = parseDecimal(v ?? '', grouped: true);
                  if (x == null || x <= 0) return s.kcalMissing;
                  if (x > 50000) return s.kcalTooHigh;
                  return null;
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.needsCooking),
                subtitle: Text(s.needsCookingHint),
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
                decoration: InputDecoration(
                  labelText: s.targetQty,
                  helperText: s.targetQtyHelper,
                ),
                validator: (v) {
                  final x = int.tryParse(v?.trim() ?? '');
                  if (x == null || x < 1) return s.atLeastOne;
                  if (x > 999) return s.atMost999;
                  return null;
                },
              ),
            ],
            if (!editing && !checklist) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text(s.haveNow)),
                  IconButton(
                    tooltip: s.less,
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
                    tooltip: s.more,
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
              child: Text(editing ? s.save : s.createItem),
            ),
            if (_fromOff || _barcode.text.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(s.offLicense, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }

  String _unitLabel() {
    final u = _unit.text.trim();
    return u.isEmpty ? _s.defaultUnit : u;
  }
}
