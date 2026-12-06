import 'package:material_ui/material_ui.dart';

/// Karte mit Kopfzeile, die ihren Inhalt per Tippen aus- und einklappt.
/// Startet eingeklappt, damit das Bild darüber im Mittelpunkt bleibt
/// (wie „Was noch fehlt“ im Vorratsraum).
class CollapsibleCard extends StatefulWidget {
  const CollapsibleCard({
    super.key,
    required this.id,
    required this.title,
    required this.children,
    required this.expandLabel,
    required this.collapseLabel,
    this.leading,
    this.count,
    this.initiallyExpanded = false,
  });

  /// Kennung für Tests (`collapsible-<id>`).
  final String id;
  final String title;
  final List<Widget> children;
  final String expandLabel;
  final String collapseLabel;
  final IconData? leading;

  /// Anzahl der Einträge als kleines Abzeichen in der Kopfzeile.
  final int? count;
  final bool initiallyExpanded;

  @override
  State<CollapsibleCard> createState() => _CollapsibleCardState();
}

class _CollapsibleCardState extends State<CollapsibleCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            child: InkWell(
              key: ValueKey('collapsible-${widget.id}'),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    if (widget.leading case final icon?) ...[
                      Icon(icon, color: scheme.primary),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        widget.title,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (widget.count case final n?)
                      Container(
                        margin: const EdgeInsets.only(right: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$n',
                          style: TextStyle(
                            color: scheme.onSecondaryContainer,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        semanticLabel: _expanded
                            ? widget.collapseLabel
                            : widget.expandLabel,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: widget.children,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
