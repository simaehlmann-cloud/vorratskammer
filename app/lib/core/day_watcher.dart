import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/providers.dart';
import 'format.dart';

/// Hält [todayProvider] aktuell. iOS lässt Apps oft tagelang im Speicher;
/// ohne Auffrischen zeigte die App dann MHD-Hinweise und Tage vom letzten
/// Start. Prüft bei der Rückkehr in die App und um Mitternacht.
class DayWatcher extends ConsumerStatefulWidget {
  const DayWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DayWatcher> createState() => _DayWatcherState();
}

class _DayWatcherState extends ConsumerState<DayWatcher> {
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    _arm();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _onResume() {
    _check();
    _arm();
    if (ref.read(saveFailedProvider)) {
      ref.read(saveFailedProvider.notifier).retry();
    }
  }

  void _check() {
    final now = ref.read(clockProvider)();
    if (calendarDaysBetween(ref.read(todayProvider), now) != 0) {
      ref.invalidate(todayProvider);
    }
  }

  void _arm() {
    _midnight?.cancel();
    final now = ref.read(clockProvider)();
    // Eine Sekunde Reserve, damit der Wecker sicher nach Mitternacht kommt.
    final wait =
        addCalendarDays(now, 1).difference(now) + const Duration(seconds: 1);
    _midnight = Timer(wait, () {
      _check();
      _arm();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
