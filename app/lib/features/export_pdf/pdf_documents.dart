import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/calculation/gaps.dart';
import '../../domain/calculation/supply_calculator.dart';
import '../../domain/household/household.dart';
import '../../domain/inventory/batch.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/standards/country_standard.dart';
import '../../l10n/strings.dart';

/// Druckfertige PDFs als analoges Backup. Reiner Dart-Code (ohne Flutter),
/// dadurch vollständig offline und im Unit-Test prüfbar.
///
/// Schrift: Helvetica aus dem PDF-Standard (WinAnsi). Deckt deutsche
/// Umlaute ab; Sonderzeichen außerhalb davon bitte vermeiden.
class PdfDocuments {
  const PdfDocuments({
    required this.standard,
    required this.catalog,
    required this.household,
    required this.result,
    required this.today,
    this.strings = S.de,
    this.fonts,
  });

  final CountryStandard standard;
  final Catalog catalog;
  final Household household;
  final SupplyResult result;
  final DateTime today;
  final S strings;

  /// Schrift mit allen europäischen Zeichen, siehe `loadPdfFonts`.
  final pw.ThemeData? fonts;

  S get _s => strings;

  /// Standard des Pakets sind 20 Seiten, das reicht ab rund 700 Chargen
  /// nicht mehr.
  static const _maxPages = 1000;

  /// Emojis aus eigenen Artikelnamen und Lagerorten kennt die PDF-Schrift
  /// nicht und druckt dafür Kästchen; im Ausdruck fallen sie deshalb weg.
  static String printable(String text) {
    final clean = String.fromCharCodes(
      text.runes.where(
        (r) => r < 0x2190 && r != 0x200D || (r >= 0x2C60 && r < 0xD800),
      ),
    ).replaceAll(RegExp(r'\s+'), ' ').trim();
    return clean.isEmpty ? '–' : clean;
  }

  /// Einkaufs- und Lückenliste zum Abhaken.
  Future<Uint8List> shoppingList(List<Gap> gaps) {
    final doc = _doc(_s.shoppingList);
    doc.addPage(
      pw.MultiPage(
        maxPages: _maxPages,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (_) => _header(_s.shoppingListTitle),
        footer: _footer,
        build: (_) => [
          _summary(),
          pw.SizedBox(height: 16),
          if (gaps.isEmpty)
            pw.Text(
              _s.nothingMissing(result.targetDays),
              style: const pw.TextStyle(fontSize: 13),
            )
          else
            for (final c in Category.values)
              if (gaps.any((g) => g.category == c)) ...[
                pw.SizedBox(height: 10),
                pw.Text(
                  _s.category(c),
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                for (final g in gaps.where((g) => g.category == c))
                  _checkRow(g.title, g.hint),
              ],
        ],
      ),
    );
    return doc.save();
  }

  /// Bestandsliste mit Menge, MHD und Lagerort.
  Future<Uint8List> inventoryList(List<Batch> batches) {
    final doc = _doc(_s.inventoryList);
    final rows = <List<String>>[];
    for (final c in Category.values) {
      for (final item in catalog.inCategory(c)) {
        final mine = batches.where((b) => b.itemId == item.id).toList()
          ..sort((a, b) {
            final x = a.bestBefore, y = b.bestBefore;
            if (x == null) return y == null ? 0 : 1;
            if (y == null) return -1;
            return x.compareTo(y);
          });
        for (final b in mine) {
          final status = b.statusOn(today);
          rows.add([
            _s.category(c),
            printable(item.name),
            '${_s.qty(b.quantity)} ${item.unitFor(b.quantity)}',
            b.bestBefore == null
                ? '–'
                : _s.date(b.bestBefore!) +
                      (status == BestBeforeStatus.expired
                          ? ' (${_s.expired})'
                          : status == BestBeforeStatus.soon
                          ? ' (${_s.soonShort})'
                          : ''),
            printable(b.location ?? '–'),
          ]);
        }
      }
    }

    doc.addPage(
      pw.MultiPage(
        maxPages: _maxPages,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (_) => _header(_s.inventoryListTitle),
        footer: _footer,
        build: (_) => [
          _summary(),
          pw.SizedBox(height: 16),
          if (rows.isEmpty)
            pw.Text(_s.noSuppliesYet)
          else
            pw.TableHelper.fromTextArray(
              headers: _s.inventoryHeaders,
              data: rows,
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
              ),
              cellStyle: const pw.TextStyle(fontSize: 10),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
              cellAlignment: pw.Alignment.centerLeft,
              columnWidths: const {
                0: pw.FlexColumnWidth(2.2),
                1: pw.FlexColumnWidth(3),
                2: pw.FlexColumnWidth(1.6),
                3: pw.FlexColumnWidth(2),
                4: pw.FlexColumnWidth(2.6),
              },
            ),
        ],
      ),
    );
    return doc.save();
  }

  pw.Document _doc(String title) => pw.Document(
    theme: fonts,
    title: '$title – Vorratskammer',
    author: 'Vorratskammer',
    creator: 'Vorratskammer – Notvorrat einfach planen',
  );

  pw.Widget _header(String title) => pw.Container(
    padding: const pw.EdgeInsets.only(bottom: 8),
    margin: const pw.EdgeInsets.only(bottom: 12),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey400)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(_s.asOf(today)),
      ],
    ),
  );

  pw.Widget _summary() {
    final pets = household.pets.values.fold(0, (a, b) => a + b);
    return pw.Text(
      _s.pdfSummary(
        adults: household.adults,
        children: household.children,
        babies: household.babies,
        pets: pets,
        target: result.targetDays,
        covered: result.daysCovered,
      ),
      style: const pw.TextStyle(fontSize: 11),
    );
  }

  pw.Widget _checkRow(String title, String hint) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 11,
          height: 11,
          margin: const pw.EdgeInsets.only(top: 1, right: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey700),
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                printable(title),
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.Text(
                hint,
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  pw.Widget _footer(pw.Context context) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Divider(color: PdfColors.grey400),
      pw.Text(
        _s.pdfFooter(standard.sourceName, standard.sourceAsOf),
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
      ),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          _s.page(context.pageNumber, context.pagesCount),
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
        ),
      ),
    ],
  );
}
