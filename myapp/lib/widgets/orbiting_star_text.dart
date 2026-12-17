import 'package:flutter/material.dart';
import 'package:flutter/material.dart';

class OrbitingStarText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const OrbitingStarText({
    super.key,
    required this.text,
    required this.style,
  });

  @override
  State<OrbitingStarText> createState() =>
      _OrbitingStarTextState();
}

class _OrbitingStarTextState extends State<OrbitingStarText>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _UnderlineStarPainter(
        animation: _controller,
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          left: 8,
          right: 8,
          bottom: 10,
        ),
        child: Text(
          widget.text,
          style: widget.style,
        ),
      ),
    );
  }
}

class _UnderlineStarPainter extends CustomPainter {
  final Animation<double> animation;

  _UnderlineStarPainter({
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {

    const double padding = 8;
    const double trailLength = 35;
    const double radius = 5;

    final double y = size.height - 5;

    final double x = padding +
        animation.value * (size.width - padding * 2);

    final bool movingRight =
        animation.status != AnimationStatus.reverse;

    final double trailEnd = (
      movingRight ? x - trailLength : x + trailLength
    ).clamp(padding, size.width - padding).toDouble();

    // Glowing underline trail.
    if ((x - trailEnd).abs() > 0.1) {
      final trailPaint = Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [
            Color(0x00215E3D),
            Color(0xFF70FFAA),
          ],
        ).createShader(
          Rect.fromPoints(
            Offset(trailEnd, y),
            Offset(x, y),
          ),
          textDirection: movingRight
              ? TextDirection.ltr
              : TextDirection.rtl,
        );

      canvas.drawLine(
        Offset(trailEnd, y),
        Offset(x, y),
        trailPaint,
      );
    }

    // Green glow.
    final glowPaint = Paint()
      ..color = const Color(0xFF70FFAA)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        5,
      );

    canvas.drawCircle(
      Offset(x, y),
      radius,
      glowPaint,
    );

    // Four-point white star.
    final star = Path()
      ..moveTo(x, y - radius)
      ..lineTo(x + 1.5, y - 1.5)
      ..lineTo(x + radius, y)
      ..lineTo(x + 1.5, y + 1.5)
      ..lineTo(x, y + radius)
      ..lineTo(x - 1.5, y + 1.5)
      ..lineTo(x - radius, y)
      ..lineTo(x - 1.5, y - 1.5)
      ..close();

    canvas.drawPath(
      star,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(
    covariant _UnderlineStarPainter oldDelegate,
  ) {
    return oldDelegate.animation != animation;
  }
}