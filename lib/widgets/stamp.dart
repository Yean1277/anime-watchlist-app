import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../album.dart';
import '../theme.dart';

/// Both atlases are arranged as four by four, with no gutter.
class Scene extends StatelessWidget {
  const Scene(this.art, {super.key});
  final int art;
  @override
  Widget build(BuildContext context) {
    final x = art % 4;
    final y = (art % 16) ~/ 4;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: 380,
          height: 250,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: -x * 384.0 - 2,
                top: -y * 256.0 - 3,
                width: 1536,
                height: 1024,
                child: Image.asset(
                  art < 16 ? 'assets/scenes.png' : 'assets/motifs.png',
                  excludeFromSemantics: true,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: Color(0xff657b75)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StampView extends StatelessWidget {
  const StampView(
    this.entry, {
    super.key,
    this.mini = false,
    this.specimen = false,
    this.onTap,
  });
  final Stamp entry;
  final bool mini, specimen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = entry.title;
    return Semantics(
      button: onTap != null,
      label: '第 ${entry.id} 枚，$title',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: CustomPaint(
          painter: _Edge(mini),
          child: LayoutBuilder(
            builder: (context, c) {
              final pad = mini ? 3.0 : (c.maxWidth * .066).clamp(8.0, 16.0);
              return Padding(
                padding: EdgeInsets.all(pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        clipBehavior: Clip.none,
                        children: [
                          Scene(entry.art),
                          if (!mini)
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                color: cream,
                                padding: const EdgeInsets.fromLTRB(4, 1, 6, 3),
                                child: Text(
                                  specimen ? 'Y O I' : '№ ${entry.number}',
                                  textScaler: TextScaler.noScaling,
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: (c.maxWidth * .08).clamp(11, 20),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (!mini) ...[
                      SizedBox(height: pad * .48),
                      Text(
                        title,
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w700,
                          height: 1.34,
                          fontSize: (c.maxWidth * .095).clamp(14, 23),
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Edge extends CustomPainter {
  const _Edge(this.mini);
  final bool mini;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final edge = Path()..addRect(rect);
    final holes = Path();
    final step = mini ? 5.0 : 10.0;
    final radius = step * .24;
    final w = math.max(2, (size.width / step).round());
    final h = math.max(2, (size.height / step).round());
    for (var i = 0; i < w; i++) {
      for (final y in [0.0, size.height]) {
        holes.addOval(
          Rect.fromCircle(
            center: Offset((i + .5) * size.width / w, y),
            radius: radius,
          ),
        );
      }
    }
    for (var j = 0; j < h; j++) {
      for (final x in [0.0, size.width]) {
        holes.addOval(
          Rect.fromCircle(
            center: Offset(x, (j + .5) * size.height / h),
            radius: radius,
          ),
        );
      }
    }
    final shape = Path.combine(PathOperation.difference, edge, holes);
    canvas.drawShadow(shape, const Color(0x80403220), mini ? 1 : 3, false);
    canvas.drawPath(shape, Paint()..color = cream);
    canvas.drawPath(
      shape,
      Paint()
        ..color = const Color(0x33725b3c)
        ..strokeWidth = .65
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Edge old) => old.mini != mini;
}

class Postmark extends StatelessWidget {
  const Postmark(this.caption, {super.key});
  final String caption;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Transform.rotate(
      angle: -.27,
      child: CustomPaint(
        painter: _Seal(),
        child: SizedBox.square(
          dimension: 86,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '映  集',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: vermilion,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                caption,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: vermilion,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                '★',
                textScaler: TextScaler.noScaling,
                style: TextStyle(fontSize: 11, color: vermilion),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Seal extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = vermilion
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(const Offset(43, 43), 41, pen);
    pen.strokeWidth = 1;
    canvas.drawCircle(const Offset(43, 43), 37, pen);
    for (final y in [37.0, 55.0]) {
      canvas.drawLine(Offset(9, y), Offset(77, y), pen);
    }
    for (var i = 0; i < 3; i++) {
      final y = 35.0 + 9 * i;
      canvas.drawPath(
        Path()
          ..moveTo(-34, y)
          ..cubicTo(-14, y - 10, -14, y + 7, 2, y),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_Seal old) => false;
}

class PaperGrid extends CustomPainter {
  const PaperGrid(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: .14);
    for (double y = 6; y < size.height; y += 16) {
      for (double x = 6; x < size.width; x += 16) {
        canvas.drawCircle(Offset(x, y), .8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(PaperGrid old) => old.color != color;
}
