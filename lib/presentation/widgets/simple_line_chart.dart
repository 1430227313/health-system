import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';

class SimpleLineChart extends StatelessWidget {
  final List<DailyStats> data;
  final String title;
  final String emptyText;

  const SimpleLineChart({
    super.key,
    required this.data,
    required this.title,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty || data.every((d) => d.intakeCalories == 0 && d.burnCalories == 0)) {
      return Card(
        child: Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Expanded(
                child: Center(
                  child: Text(emptyText, style: const TextStyle(color: Color(0xFF999999))),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final maxValue = data
        .map((d) => math.max(d.intakeCalories, d.burnCalories))
        .reduce(math.max)
        .toDouble();
    final normalizedMax = maxValue > 0 ? maxValue : 1.0;

    return Card(
      child: Container(
        height: 200,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: CustomPaint(
                size: const Size(double.infinity, double.infinity),
                painter: _LineChartPainter(data, normalizedMax),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendItem(color: AppColors.primaryGreen, label: '摄入'),
                SizedBox(width: 16),
                _LegendItem(color: AppColors.primaryBlue, label: '消耗'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<DailyStats> data;
  final double maxValue;

  _LineChartPainter(this.data, this.maxValue);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final intakePaint = Paint()
      ..color = AppColors.primaryGreen
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final burnPaint = Paint()
      ..color = AppColors.primaryBlue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..style = PaintingStyle.fill;

    final dashWidth = size.width / (data.length - 1);

    // Draw intake line
    final intakePath = Path();
    for (int i = 0; i < data.length; i++) {
      final x = i * dashWidth;
      final y = size.height - (data[i].intakeCalories / maxValue * size.height);
      if (i == 0) {
        intakePath.moveTo(x, y);
      } else {
        intakePath.lineTo(x, y);
      }
    }
    canvas.drawPath(intakePath, intakePaint);

    // Draw burn line
    final burnPath = Path();
    for (int i = 0; i < data.length; i++) {
      final x = i * dashWidth;
      final y = size.height - (data[i].burnCalories / maxValue * size.height);
      if (i == 0) {
        burnPath.moveTo(x, y);
      } else {
        burnPath.lineTo(x, y);
      }
    }
    canvas.drawPath(burnPath, burnPaint);

    // Draw points
    for (int i = 0; i < data.length; i++) {
      final x = i * dashWidth;
      final yIntake = size.height - (data[i].intakeCalories / maxValue * size.height);
      final yBurn = size.height - (data[i].burnCalories / maxValue * size.height);

      pointPaint.color = AppColors.primaryGreen;
      canvas.drawCircle(Offset(x, yIntake), 4, pointPaint);

      pointPaint.color = AppColors.primaryBlue;
      canvas.drawCircle(Offset(x, yBurn), 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
