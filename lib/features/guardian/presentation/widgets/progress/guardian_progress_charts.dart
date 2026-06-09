import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_base_widgets.dart';

class GuardianChartCard extends StatelessWidget {
  const GuardianChartCard({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class GuardianBarsChart extends StatelessWidget {
  const GuardianBarsChart({
    super.key,
    required this.values,
  });

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    const labels = [
      'السبت',
      'الأحد',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة'
    ];
    final maxValue = values.reduce(math.max);

    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (index) {
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 20,
                      height: 120 * (values[index] / maxValue),
                      decoration: BoxDecoration(
                        color: index.isEven
                            ? AppColor.primaryColor
                            : const Color(0xFF8AD9D8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(labels[index],
                    style: TextStyle(
                        color: context.adaptiveTextSecondary, fontSize: 11)),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class GuardianLineChart extends StatelessWidget {
  const GuardianLineChart({
    super.key,
    required this.values,
  });

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: CustomPaint(
        painter: _GuardianLineChartPainter(values),
        child: Container(),
      ),
    );
  }
}

class GuardianDonutLegendChart extends StatelessWidget {
  const GuardianDonutLegendChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _GuardianLegendRow(
                  label: 'علاج طبيعي',
                  percent: '45%',
                  color: AppColor.primaryColor),
              SizedBox(height: 10),
              _GuardianLegendRow(
                  label: 'علاج نطق', percent: '30%', color: Color(0xFFF0A72E)),
              SizedBox(height: 10),
              _GuardianLegendRow(
                  label: 'علاج وظيفي',
                  percent: '25%',
                  color: Color(0xFF2E90FA)),
            ],
          ),
        ),
        SizedBox(width: 16),
        SizedBox(
          width: 130,
          height: 130,
          child: CustomPaint(
            painter: _GuardianDonutPainter(),
          ),
        ),
      ],
    );
  }
}

class _GuardianLegendRow extends StatelessWidget {
  const _GuardianLegendRow({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final String percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, textAlign: TextAlign.right)),
        const SizedBox(width: 10),
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 10),
        Text(percent, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _GuardianLineChartPainter extends CustomPainter {
  _GuardianLineChartPainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final maxValue = values.reduce(math.max);
    final minValue = values.reduce(math.min);
    final range = math.max(maxValue - minValue, 1);
    final stepX = size.width / (values.length - 1);

    final linePaint = Paint()
      ..color = AppColor.primaryColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x3328B0A8), Color(0x0028B0A8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    final path = Path();
    final fillPath = Path();

    for (var i = 0; i < values.length; i++) {
      final x = stepX * i;
      final normalized = (values[i] - minValue) / range;
      final y = size.height - (normalized * (size.height - 24)) - 12;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      canvas.drawCircle(
          Offset(x, y), 4, Paint()..color = AppColor.primaryColor);
      canvas.drawCircle(
        Offset(x, y),
        7,
        Paint()..color = AppColor.primaryColor.withValues(alpha: 0.16),
      );
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GuardianDonutPainter extends CustomPainter {
  const _GuardianDonutPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    const segments = [
      _GuardianDonutSegment(color: AppColor.primaryColor, value: 0.45),
      _GuardianDonutSegment(color: Color(0xFFF0A72E), value: 0.30),
      _GuardianDonutSegment(color: Color(0xFF2E90FA), value: 0.25),
    ];

    var startAngle = -math.pi / 2;
    for (final segment in segments) {
      final sweep = 2 * math.pi * segment.value;
      final paint = Paint()
        ..color = segment.color
        ..strokeWidth = 18
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep + 0.04;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GuardianDonutSegment {
  const _GuardianDonutSegment({required this.color, required this.value});

  final Color color;
  final double value;
}
