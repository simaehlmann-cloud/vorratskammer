import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/providers.dart';

/// Stärke des Vibrierens.
enum Buzz { light, medium, heavy }

/// Vibriert kurz, sofern in den Einstellungen nicht abgeschaltet.
void buzz(BuildContext context, Buzz strength) {
  if (!_settings(context).haptics) return;
  switch (strength) {
    case Buzz.light:
      HapticFeedback.lightImpact();
    case Buzz.medium:
      HapticFeedback.mediumImpact();
    case Buzz.heavy:
      HapticFeedback.heavyImpact();
  }
}

/// Signalton der Zeitschaltuhr, sofern eingeschaltet.
void timerAlert(BuildContext context) {
  if (!_settings(context).timerSound) return;
  SystemSound.play(SystemSoundType.alert);
}

_SettingsView _settings(BuildContext context) {
  final s = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(settingsProvider);
  return (haptics: s.haptics, timerSound: s.timerSound);
}

typedef _SettingsView = ({bool haptics, bool timerSound});
