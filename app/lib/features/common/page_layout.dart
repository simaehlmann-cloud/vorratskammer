import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'night_dim.dart';

/// Breiter sollen Texte und Listen nicht werden: Auf dem iPad liefe eine
/// Zeile sonst über den ganzen Bildschirm.
const readingWidth = 720.0;

/// Innenabstand einer bildschirmfüllenden Liste. Auf breiten Geräten wächst
/// der Rand, damit der Inhalt mittig bleibt und trotzdem überall gescrollt
/// werden kann.
EdgeInsets readingInsets(BuildContext context, EdgeInsets base) {
  final extra = math.max(
    0.0,
    (MediaQuery.sizeOf(context).width - readingWidth) / 2,
  );
  return base + EdgeInsets.symmetric(horizontal: extra);
}

/// Titel für die App-Leiste: Passt er nicht in eine Zeile, wird die Schrift
/// etwas kleiner, danach darf er zwei Zeilen haben. So steht nirgends
/// „Feuer aufbauen: drei Art…“.
class FittedTitle extends StatelessWidget {
  const FittedTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final size = style.fontSize ?? 22;
    return LayoutBuilder(
      builder: (context, box) {
        for (final f in [1.0, 0.9, 0.8]) {
          if (textFits(
            context,
            text,
            TextStyle(fontSize: size * f),
            width: box.maxWidth,
            maxLines: 1,
          )) {
            return Text(text, style: TextStyle(fontSize: size * f));
          }
        }
        final small = TextStyle(fontSize: size * 0.75, height: 1.15);
        if (textFits(context, text, small, width: box.maxWidth, maxLines: 2)) {
          return Text(text, maxLines: 2, style: small);
        }
        // Ein einzelnes langes Wort oder sehr große Schrift: lieber kleiner
        // als mitten im Wort umbrochen.
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text, style: small),
        );
      },
    );
  }
}

/// Passt [text] in höchstens [maxLines] Zeilen der Breite [width], ohne dass
/// ein Wort zerrissen wird? `maxHeight` begrenzt zusätzlich die Höhe.
///
/// Jedes Wort wird einzeln gemessen: Nach dem Umbruch meldet der
/// `TextPainter` nur noch die Breite der schon zerrissenen Teile.
bool textFits(
  BuildContext context,
  String text,
  TextStyle? style, {
  required double width,
  required int maxLines,
  double maxHeight = double.infinity,
}) {
  if (width <= 0) return false;
  final merged = DefaultTextStyle.of(context).style.merge(style);
  TextPainter paint(String part, double maxWidth, int lines) => TextPainter(
    text: TextSpan(text: part, style: merged),
    maxLines: lines,
    textScaler: MediaQuery.textScalerOf(context),
    textDirection: Directionality.of(context),
  )..layout(maxWidth: maxWidth);

  for (final word in text.split(RegExp(r'[ -]'))) {
    final painter = paint(word, double.infinity, 1);
    final wide = painter.width + 1 > width;
    painter.dispose();
    if (wide) return false;
  }
  final whole = paint(text, width, maxLines);
  final ok = !whole.didExceedMaxLines && whole.height <= maxHeight;
  whole.dispose();
  return ok;
}

/// Bild mit runden Ecken, das im Dunkelmodus wie die Räume gedämpft wird.
class RoundedPicture extends StatelessWidget {
  const RoundedPicture({
    super.key,
    required this.asset,
    required this.aspectRatio,
    this.radius = 16,
    this.crop,
    this.semanticLabel,
  });

  final String asset;
  final double aspectRatio;
  final double radius;

  /// Ausschnitt um einen Platz. `null` = ganzes Bild, mittig beschnitten.
  final PictureCrop? crop;

  /// Beschreibung für Screenreader; ohne Text gilt das Bild als Schmuck.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
    Widget image(BoxFit fit) => Image.asset(
      asset,
      fit: fit,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => fallback,
    );
    final picture = AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: LayoutBuilder(
          builder: (context, box) {
            final c = crop;
            if (c == null) {
              return Stack(
                fit: StackFit.expand,
                children: [image(BoxFit.cover), const NightDim()],
              );
            }
            final r = c.windowFor(aspectRatio);
            final w = box.maxWidth / r.width;
            final h = w / c.imageAspectRatio;
            return Stack(
              children: [
                Positioned(
                  left: -r.left * w,
                  top: -r.top * h,
                  width: w,
                  height: h,
                  child: image(BoxFit.fill),
                ),
                const Positioned.fill(child: NightDim()),
              ],
            );
          },
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: picture)
        : Semantics(image: true, label: label, child: picture);
  }
}

/// Ausschnitt um einen Platz in einem Raumbild.
class PictureCrop {
  const PictureCrop(this.spot, this.imageAspectRatio);

  /// Der Platz im Bild (0..1).
  final Rect spot;
  final double imageAspectRatio;

  /// Kleiner wird der Ausschnitt nicht, sonst wirkt das Bild unscharf.
  static const minWidth = 0.36;

  /// Fenster mit dem Seitenverhältnis [aspect], das den Platz mit etwas Luft
  /// enthält und ganz im Bild liegt.
  Rect windowFor(double aspect) {
    // Höhe eines Fensters der Breite w, beides relativ zum Bild.
    double heightOf(double w) => w * imageAspectRatio / aspect;
    final maxW = math.min(1.0, aspect / imageAspectRatio);
    final wanted = math.max(
      spot.width * 1.3,
      spot.height * 1.15 * aspect / imageAspectRatio,
    );
    final w = wanted.clamp(math.min(minWidth, maxW), maxW).toDouble();
    final h = heightOf(w);
    return Rect.fromLTWH(
      (spot.center.dx - w / 2).clamp(0.0, 1 - w).toDouble(),
      (spot.center.dy - h / 2).clamp(0.0, math.max(0.0, 1 - h)).toDouble(),
      w,
      h,
    );
  }
}

/// Bild des fertigen Gerichts (art/blender/build_rezepte.py).
String recipeAsset(String recipeId) => 'assets/recipes/$recipeId.webp';
