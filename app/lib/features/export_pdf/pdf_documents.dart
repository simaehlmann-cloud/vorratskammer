import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/format.dart';
import '../../domain/calculation/gaps.dart';
import '../../domain/calculation/supply_calculator.dart';
import '../../domain/household/household.dart';
import '../../domain/inventory/batch.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/standards/country_standard.dart';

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
  });

  final CountryStandard standard;
  final Catalog catalog;
  final Household household;
  final SupplyResult result;
  final DateTime today;

  /// Einkaufs- und Lückenliste zum Abhaken.
  Future<Uint8List> shoppingList(List<Gap> gaps) {
    final doc = _doc('Einkaufsliste');
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (_) => _header('Einkaufsliste Notvorrat'),
        footer: _footer,
        build: (_) => [
          _summary(),
          pw.SizedBox(height: 16),
          if (gaps.isEmpty)
            pw.Text(
              'Es fehlt nichts für ${result.targetDays} Tage. Prima!',
              style: const pw.TextStyle(fontSize: 13),
            )
          else
            for (final c in Category.values)
              if (gaps.any((g) => g.category == c)) ...[
                pw.SizedBox(height: 10),
                pw.Text(
                  c.label,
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
    final doc = _doc('Bestandsliste');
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
            c.label,
            item.name,
            '${formatQty(b.quantity)} ${item.unitFor(b.quantity)}',
            b.bestBefore == null
                ? '–'
                : formatDate(b.bestBefore!) +
                      (status == BestBeforeStatus.expired
                          ? ' (abgelaufen)'
                          : status == BestBeforeStatus.soon
                          ? ' (bald)'
                          : ''),
            b.location ?? '–',
          ]);
        }
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (_) => _header('Bestandsliste Notvorrat'),
        footer: _footer,
        build: (_) => [
          _summary(),
          pw.SizedBox(height: 16),
          if (rows.isEmpty)
            pw.Text('Noch keine Vorräte erfasst.')
          else
            pw.TableHelper.fromTextArray(
              headers: const ['Bereich', 'Artikel', 'Menge', 'MHD', 'Lagerort'],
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
        pw.Text('Stand ${formatDate(today)}'),
      ],
    ),
  );

  pw.Widget _summary() {
    final pets = household.pets.values.fold(0, (a, b) => a + b);
    return pw.Text(
      'Haushalt: ${household.adults} Erwachsene, ${household.children} '
      'Kinder, ${household.babies} Babys'
      '${pets > 0 ? ', $pets Haustiere' : ''}. '
      'Ziel: ${result.targetDays} Tage. '
      'Aktuell versorgt: ${result.daysCovered} Tage.',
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
              pw.Text(title, style: const pw.TextStyle(fontSize: 11)),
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
        'Richtwerte ohne Gewähr, orientiert an: ${standard.sourceName} '
        '(Stand ${standard.sourceAsOf}). Erstellt mit Vorratskammer.',
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
      ),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Seite ${context.pageNumber} von ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
        ),
      ),
    ],
  );
}
