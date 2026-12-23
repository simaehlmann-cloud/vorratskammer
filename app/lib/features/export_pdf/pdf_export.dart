import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/format.dart';
import '../gaps/gaps_card.dart';
import '../../state/providers.dart';
import 'pdf_documents.dart';

/// Lädt die mitgelieferte Schrift (Roboto: Latein, Griechisch, Kyrillisch).
Future<pw.ThemeData> loadPdfFonts(AssetBundle bundle) async =>
    pw.ThemeData.withFont(
      base: pw.Font.ttf(await bundle.load('assets/fonts/Roboto-Regular.ttf')),
      bold: pw.Font.ttf(await bundle.load('assets/fonts/Roboto-Bold.ttf')),
    );

enum PdfKind { shopping, inventory }

/// Erzeugt das PDF und öffnet den Teilen-/Drucken-Dialog des Systems.
Future<void> exportPdf(
  BuildContext context,
  WidgetRef ref,
  PdfKind kind,
) async {
  final data = ref.read(appDataProvider).value;
  final result = ref.read(supplyResultProvider);
  final catalog = ref.read(catalogProvider);
  if (data == null || result == null || catalog == null) return;
  final today = ref.read(todayProvider);
  final s = ref.read(stringsProvider);
  final messenger = ScaffoldMessenger.of(context);
  final household = ref.read(householdProvider);
  final gaps = ref.read(gapsProvider);
  final batches = ref.read(inventoryProvider);
  try {
    final docs = PdfDocuments(
      strings: s,
      standard: data.standard,
      catalog: catalog,
      household: household,
      result: result,
      today: today,
      fonts: await loadPdfFonts(rootBundle),
    );
    final bytes = switch (kind) {
      PdfKind.shopping => await docs.shoppingList(gaps),
      PdfKind.inventory => await docs.inventoryList(batches),
    };
    final name = switch (kind) {
      PdfKind.shopping => s.shoppingList,
      PdfKind.inventory => s.inventoryList,
    };
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'Vorratskammer-${name.replaceAll(' ', '-')}-${isoDate(today)}.pdf',
    );
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(s.pdfFailed)));
  }
}
