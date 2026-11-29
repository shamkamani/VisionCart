import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class OrderStatusPie extends StatelessWidget {
  final int pending, delivered, cancelled, other;
  const OrderStatusPie({
    super.key,
    required this.pending,
    required this.delivered,
    required this.cancelled,
    required this.other,
  });

  @override
  Widget build(BuildContext context) {
    final total = pending + delivered + cancelled + other;
    final segments = [
      _Seg('Pending',   pending,   AppColors.warning),
      _Seg('Delivered', delivered, AppColors.success),
      _Seg('Cancelled', cancelled, AppColors.error),
      if (other > 0) _Seg('Other', other, AppColors.secondary),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CustomPaint(
              painter: _PiePainter(segments, total), // ✅ removed const
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: segments.map((s) {
                final pct = total == 0 ? 0 : (s.value / total * 100).round();
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                            color: s.color,
                            borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 8),
                    Text('${s.label}: $pct%',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textPrimary)),
                  ]),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Seg {
  final String label;
  final int value;
  final Color color;
  const _Seg(this.label, this.value, this.color);
}

class _PiePainter extends CustomPainter { // ✅ removed const from constructor
  final List<_Seg> segments;
  final int total;
  _PiePainter(this.segments, this.total);

  @override
  void paint(Canvas canvas, Size size) {
    if (total == 0) return;
    const pi = 3.14159265358979;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    double start = -pi / 2;

    for (final seg in segments) {
      final sweep = 2 * pi * seg.value / total;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        Paint()..color = seg.color,
      );
      start += sweep;
    }
    // ✅ Donut hole matches surface color instead of hardcoded white
    canvas.drawCircle(
        center, radius * 0.55, Paint()..color = AppColors.surface);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}