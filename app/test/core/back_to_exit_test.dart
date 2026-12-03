import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/core/back_to_exit.dart';

void main() {
  Future<List<int>> pump(
    WidgetTester tester, {
    bool Function()? onBack,
    Duration window = const Duration(seconds: 2),
  }) async {
    final exits = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: BackToExit(
          message: 'Nochmal drücken',
          onBack: onBack,
          window: window,
          exit: () async => exits.add(1),
          child: const Scaffold(body: Text('Start')),
        ),
      ),
    );
    return exits;
  }

  testWidgets('erst der zweite Druck beendet die App', (tester) async {
    final exits = await pump(tester);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Nochmal drücken'), findsOneWidget);
    expect(exits, isEmpty);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, hasLength(1));
  });

  testWidgets('nach Ablauf der Frist zählt der Druck wieder als erster', (
    tester,
  ) async {
    // Frist 0: Jeder Druck kommt „zu spät“ und zeigt nur den Hinweis.
    final exits = await pump(tester, window: Duration.zero);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 5));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('onBack kann den Druck selbst verbrauchen', (tester) async {
    var consumed = 0;
    final exits = await pump(
      tester,
      onBack: () {
        consumed++;
        return consumed == 1;
      },
    );
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(consumed, 1);
    expect(find.text('Nochmal drücken'), findsNothing);

    // Danach greift wieder der Hinweis, erst der Doppeldruck beendet.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Nochmal drücken'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, hasLength(1));
  });

  testWidgets('offene Unterseiten schließt Zurück ganz normal', (tester) async {
    final exits = await pump(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Unterseite')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Unterseite'), findsNothing);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Nochmal drücken'), findsNothing);
    expect(exits, isEmpty);
  });
}
