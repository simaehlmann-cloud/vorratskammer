import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/providers.dart';
import 'room_layout.dart';
import 'room_view.dart';

/// Öffnet den Raum bildschirmfüllend; Querformat ist erlaubt, Zoomen mit
/// zwei Fingern. Zurück oder ✕ schließt.
Future<void> showRoomFullscreen(BuildContext context, {RoomLayout? layout}) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => RoomFullscreen(layout: layout),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class RoomFullscreen extends ConsumerStatefulWidget {
  const RoomFullscreen({super.key, this.layout});

  final RoomLayout? layout;

  @override
  ConsumerState<RoomFullscreen> createState() => _RoomFullscreenState();
}

class _RoomFullscreenState extends ConsumerState<RoomFullscreen> {
  @override
  void initState() {
    super.initState();
    // Statusleiste und Navigationsleiste ausblenden; Wischen holt sie
    // kurz zurück.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          InteractiveViewer(
            maxScale: 4,
            child: RoomView(layout: widget.layout, alignment: Alignment.center),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton.filledTonal(
                  key: const ValueKey('room-fullscreen-close'),
                  tooltip: s.roomFullscreenClose,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
