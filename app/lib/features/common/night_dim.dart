import 'package:material_ui/material_ui.dart';

/// Dämpft die gerenderten Raumbilder im Dunkelmodus leicht ab, damit das
/// helle Tageslicht der Bilder nicht aus der dunklen Oberfläche heraus
/// blendet. Im hellen Modus unsichtbar.
class NightDim extends StatelessWidget {
  const NightDim({super.key});

  /// Abdunklung im Dunkelmodus: ein kühles Blaugrau mit 30 % Deckkraft.
  static const color = Color(0x4D0B1020);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: AnimatedContainer(
        key: const ValueKey('night-dim'),
        duration: const Duration(milliseconds: 300),
        color: dark ? color : const Color(0x000B1020),
      ),
    );
  }
}
