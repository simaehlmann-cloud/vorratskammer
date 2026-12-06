import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/calculation/milestones.dart';
import '../../l10n/strings.dart';
import '../../state/providers.dart';
import '../detail_card/category_info.dart';
import '../../core/feedback.dart';

/// Aktueller Stand für die Erfolgsmomente; `null`, solange nichts geladen ist.
final supplySnapshotProvider = Provider<SupplySnapshot?>((ref) {
  final r = ref.watch(supplyResultProvider);
  if (r == null) return null;
  return SupplySnapshot.of(
    r,
    jsonEncode(ref.watch(householdProvider).toJson()),
  );
});

/// Text und Symbol eines Erfolgsmoments.
(String, IconData) milestoneMessage(Milestone m, S s) => switch (m) {
  GoalReached(:final days) => (s.celebrateGoal(days), Icons.verified_outlined),
  CategoryComplete(:final category) => (
    s.celebrateCategory(s.category(category)),
    categoryInfo[category]!.icon,
  ),
  DaysReached(:final days, :final target) => (
    s.celebrateDays(days, target),
    Icons.trending_up,
  ),
};

/// Hört auf Fortschritte im Vorrat und zeigt einen kurzen Erfolgsmoment
/// oben über allem (auch über offenen Detailkarten), mit leichter
/// Vibration. Umschließt den Startbildschirm.
class CelebrationListener extends ConsumerStatefulWidget {
  const CelebrationListener({super.key, required this.child});

  final Widget child;

  /// Wie lange der Hinweis stehen bleibt.
  static const duration = Duration(milliseconds: 3200);

  @override
  ConsumerState<CelebrationListener> createState() =>
      _CelebrationListenerState();
}

class _CelebrationListenerState extends ConsumerState<CelebrationListener> {
  OverlayEntry? _entry;
  Timer? _timer;

  void _show(Milestone m) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final (text, icon) = milestoneMessage(m, ref.read(stringsProvider));
    _hide();
    buzz(context, Buzz.medium);
    _entry = OverlayEntry(
      builder: (_) => _Toast(text: text, icon: icon),
    );
    overlay.insert(_entry!);
    _timer = Timer(CelebrationListener.duration, _hide);
  }

  void _hide() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }

  @override
  void dispose() {
    _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(supplySnapshotProvider, (prev, next) {
      if (next == null) return;
      final m = milestoneBetween(prev, next);
      // Erfolgsmeldungen lassen sich in den Einstellungen abschalten.
      if (m != null && ref.read(settingsProvider).celebrations) _show(m);
    });
    return widget.child;
  }
}

class _Toast extends StatefulWidget {
  const _Toast({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final slide = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    return Positioned(
      left: 16,
      right: 16,
      top: MediaQuery.paddingOf(context).top + 12,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, -1.4),
                end: Offset.zero,
              ).animate(slide),
              child: FadeTransition(
                opacity: _c,
                // Lässt Tipps durch, damit die App-Leiste darunter
                // bedienbar bleibt.
                child: IgnorePointer(
                  child: Semantics(
                    liveRegion: true,
                    child: Material(
                      key: const ValueKey('celebration'),
                      elevation: 6,
                      color: AppColors.forRatio(1),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            ScaleTransition(
                              scale: Tween(begin: 0.4, end: 1.0).animate(slide),
                              child: Icon(widget.icon, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.text,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
