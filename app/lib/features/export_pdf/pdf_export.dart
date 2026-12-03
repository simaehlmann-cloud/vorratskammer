import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/format.dart';
import '../gaps/gaps_card.dart';
import '../../state/providers.dart';
import 'pdf_documents.dart';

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
  final docs = PdfDocuments(
    standard: data.standard,
    catalog: catalog,
    household: ref.read(householdProvider),
    result: result,
    today: today,
  );
  final messenger = ScaffoldMessenger.of(context);
  try {
    final bytes = switch (kind) {
      PdfKind.shopping => await docs.shoppingList(ref.read(gapsProvider)),
      PdfKind.inventory => await docs.inventoryList(
        ref.read(inventoryProvider),
      ),
    };
    final name = switch (kind) {
      PdfKind.shopping => 'Einkaufsliste',
      PdfKind.inventory => 'Bestandsliste',
    };
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Vorratskammer-$name-${isoDate(today)}.pdf',
    );
  } catch (e) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Das PDF konnte nicht erstellt werden.')),
    );
  }
}
