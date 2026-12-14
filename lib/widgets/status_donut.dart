import 'dart:math';

import 'package:flutter/material.dart';

import '../models/application.dart';
import 'status_color.dart';

/// A ring split by status, with the total in the middle.
class StatusDonut extends StatelessWidget {
  const StatusDonut(this.applications, {super.key});

  final List<Application> applications;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 190,
      width: 190,
      child: CustomPaint(
        painter: _DonutPainter(
          [
            for (final status in ApplicationStatus.values)
              (
                status.color,
                applications.where((a) => a.status == status).length,
              ),
          ],
          Theme.of(context).colorScheme.outlineVariant,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${applications.length}', style: textTheme.displaySmall),
              const Text('Applications'),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.parts, this.emptyColor);

  final List<(Color, int)> parts;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    const thickness = 22.0;
    final area = (Offset.zero & size).deflate(thickness / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;

    final total = parts.fold(0, (sum, part) => sum + part.$2);
    if (total == 0) {
      canvas.drawArc(area, 0, 2 * pi, false, paint..color = emptyColor);
      return;
    }

    var start = -pi / 2; // 12 o'clock
    for (final (color, count) in parts) {
      final sweep = 2 * pi * count / total;
      if (count > 0) {
        canvas.drawArc(area, start, sweep, false, paint..color = color);
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) => true;
}
