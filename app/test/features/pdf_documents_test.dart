import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/calculation/gaps.dart';
import 'package:vorratskammer/domain/calculation/supply_calculator.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/features/export_pdf/pdf_documents.dart';

import '../helpers.dart';

void main() {
  final data = loadTestAppData();
  final today = DateTime(2026, 12, 3);
  const household = Household(adults: 2, children: 1, pets: {});

  PdfDocuments docsFor(List<Batch> batches) => PdfDocuments(
    standard: data.standard,
    catalog: data.catalog,
    household: household,
    result: SupplyCalculator(data.standard, data.catalog).calculate(
      household: household,
      batches: batches,
      scenario: Scenario.standard,
      today: today,
    ),
    today: today,
  );

  bool isPdf(List<int> bytes) =>
      bytes.length > 500 && ascii.decode(bytes.sublist(0, 5)) == '%PDF-';

  test('Emojis fallen im Ausdruck weg, Umlaute und Zeichen bleiben', () {
    expect(PdfDocuments.printable('🥫 Suppe'), 'Suppe');
    expect(PdfDocuments.printable('👨‍👩‍👧'), '–');
    expect(PdfDocuments.printable('Öl ½ l – 3 €'), 'Öl ½ l – 3 €');
    expect(PdfDocuments.printable('Żurek łódź'), 'Żurek łódź');
  });

  test('Einkaufsliste: leer und voll', () async {
    final docs = docsFor(const []);
    final gaps = computeGaps(
      result: docs.result,
      scenario: Scenario.standard,
      catalog: data.catalog,
      batches: const [],
      today: today,
    );
    expect(isPdf(await docs.shoppingList(gaps)), isTrue);
    expect(isPdf(await docs.shoppingList(const [])), isTrue);
  });

  test('Bestandsliste mit vielen Chargen läuft über mehrere Seiten', () async {
    final batches = [
      for (var i = 0; i < 300; i++)
        Batch(
          id: '$i',
          itemId: data.catalog.items.elementAt(i % 20).id,
          quantity: 1 + i % 4,
          bestBefore: i.isEven ? today.add(Duration(days: i - 50)) : null,
          location: i % 3 == 0 ? 'Keller hinten rechts' : null,
        ),
    ];
    final bytes = await docsFor(batches).inventoryList(batches);
    expect(isPdf(bytes), isTrue);
    expect(isPdf(await docsFor(const []).inventoryList(const [])), isTrue);
  });
}
