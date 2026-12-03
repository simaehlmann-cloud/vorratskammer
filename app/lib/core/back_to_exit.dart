import 'package:flutter/services.dart' show SystemNavigator;
import 'package:material_ui/material_ui.dart';

/// Schützt die Startseite vor versehentlichem Beenden mit der
/// Android-Zurück-Taste: Der erste Druck zeigt einen Hinweis, erst ein
/// zweiter Druck innerhalb von [window] schließt die App.
///
/// [onBack] darf den Druck vorher selbst verbrauchen (z. B. von der Liste
/// zurück zum Raum) und gibt dann `true` zurück.
class BackToExit extends StatefulWidget {
  const BackToExit({
    super.key,
    required this.child,
    required this.message,
    this.onBack,
    this.window = const Duration(seconds: 2),
    this.exit = SystemNavigator.pop,
  });

  final Widget child;
  final String message;
  final bool Function()? onBack;
  final Duration window;

  /// Beendet die App; in Tests austauschbar.
  final Future<void> Function() exit;

  @override
  State<BackToExit> createState() => _BackToExitState();
}

class _BackToExitState extends State<BackToExit> {
  DateTime? _lastPress;

  void _handleBack() {
    if (widget.onBack?.call() ?? false) {
      _lastPress = null;
      return;
    }
    final now = DateTime.now();
    final last = _lastPress;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (last != null && now.difference(last) <= widget.window) {
      messenger?.hideCurrentSnackBar();
      widget.exit();
      return;
    }
    _lastPress = now;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.message),
          duration: widget.window,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _handleBack();
    },
    child: widget.child,
  );
}
