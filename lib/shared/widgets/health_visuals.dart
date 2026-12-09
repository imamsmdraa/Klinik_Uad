import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Custom radial progress ring for health scores & medication adherence.
class RadialGaugeWidget extends StatelessWidget {
  const RadialGaugeWidget({
    super.key,
    required this.progress,
    required this.valueText,
    required this.subtitle,
    required this.colors,
    this.size = 76,
    this.strokeWidth = 7.5,
    this.trackColor = const Color(0xFFE6F0EA),
    this.valueColor,
    this.subtitleColor,
  });

  final double progress;
  final String valueText;
  final String subtitle;
  final List<Color> colors;
  final double size;
  final double strokeWidth;
  final Color trackColor;
  final Color? valueColor;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadialGaugePainter(
          progress: progress.clamp(0.0, 1.0),
          colors: colors,
          strokeWidth: strokeWidth,
          trackColor: trackColor,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    valueText,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: valueColor ?? colors.first,
                      height: 1.1,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: subtitleColor ?? const Color(0xFF6B7F74),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadialGaugePainter extends CustomPainter {
  const _RadialGaugePainter({
    required this.progress,
    required this.colors,
    required this.strokeWidth,
    required this.trackColor,
  });

  final double progress;
  final List<Color> colors;
  final double strokeWidth;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweepAngle = 2 * math.pi * progress;
    final gradient = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: 3 * math.pi / 2,
      colors: colors.length >= 2 ? colors : [colors.first, colors.first],
    );

    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _RadialGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Smooth curved area sparkline chart with glowing endpoint dot.
class SmoothSparkline extends StatelessWidget {
  const SmoothSparkline({
    super.key,
    required this.points,
    required this.color,
    this.height = 46,
  });

  final List<double> points;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SmoothSparklinePainter(points: points, color: color),
      ),
    );
  }
}

class _SmoothSparklinePainter extends CustomPainter {
  const _SmoothSparklinePainter({required this.points, required this.color});

  final List<double> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    const padTop = 6.0;
    const padBottom = 4.0;
    const padHorizontal = 4.0;
    final usableW = size.width - padHorizontal * 2;
    final usableH = size.height - padTop - padBottom;
    final stepX = usableW / (points.length - 1);

    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = padHorizontal + i * stepX;
      final normalized = points[i].clamp(0.05, 0.98);
      final y = padTop + usableH * (1 - normalized);
      offsets.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final controlX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withAlpha(70), color.withAlpha(5)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(areaPath, areaPaint);

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // Subtle glow + white-bordered active dot on the last point
    final last = offsets.last;
    canvas.drawCircle(last, 6.5, Paint()..color = color.withAlpha(45));
    canvas.drawCircle(last, 4.0, Paint()..color = Colors.white);
    canvas.drawCircle(last, 2.8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SmoothSparklinePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.points != points;
  }
}

/// Decorative dashed divider for clinic queue tickets.
class DashedDivider extends StatelessWidget {
  const DashedDivider({
    super.key,
    this.color = const Color(0xFFD5E2DA),
    this.dashWidth = 5,
    this.dashSpace = 4,
    this.height = 1,
  });

  final Color color;
  final double dashWidth;
  final double dashSpace;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _DashedDividerPainter(
          color: color,
          dashWidth: dashWidth,
          dashSpace: dashSpace,
        ),
      ),
    );
  }
}

class _DashedDividerPainter extends CustomPainter {
  const _DashedDividerPainter({
    required this.color,
    required this.dashWidth,
    required this.dashSpace,
  });

  final Color color;
  final double dashWidth;
  final double dashSpace;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;

    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(math.min(startX + dashWidth, size.width), size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedDividerPainter oldDelegate) => false;
}
