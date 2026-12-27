import 'package:flutter/widgets.dart';

import '../core/theme.dart';

/// A small spoon seen from above. No stock icon shows a level or half spoon,
/// and for a medicine recipe the amount has to be unmistakable.
class SpoonPicture extends StatelessWidget {
  const SpoonPicture({super.key, required this.fill, required this.color});

  /// Share of the bowl that is filled, 0 to 1.
  final double fill;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size.square(100), painter: _SpoonPainter(fill, color));
}

class _SpoonPainter extends CustomPainter {
  const _SpoonPainter(this.fill, this.color);

  final double fill;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 100;
    Rect rect(double l, double t, double w, double h) =>
        Rect.fromLTWH(l * unit, t * unit, w * unit, h * unit);

    final metal = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect(45, 50, 10, 46), Radius.circular(5 * unit)),
      metal,
    );
    canvas.drawOval(rect(28, 4, 44, 56), metal);

    final bowl = rect(33, 9, 34, 46);
    canvas.drawOval(bowl, Paint()..color = Palette.card);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(bowl.left, bowl.bottom - bowl.height * fill, bowl.right, bowl.bottom),
    );
    canvas.drawOval(bowl, Paint()..color = Palette.sun);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpoonPainter old) => old.fill != fill || old.color != color;
}
