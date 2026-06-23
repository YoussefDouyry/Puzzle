import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/tube_model.dart';

class TubeWidget extends StatelessWidget {
  const TubeWidget({
    super.key,
    required this.tube,
    required this.isSelected,
    required this.onTap,
    this.width = 56,
    this.height = 180,
  });

  final TubeModel tube;
  final bool isSelected;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _TubePainter(tube: tube, isSelected: isSelected),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _TubePainter extends CustomPainter {
  _TubePainter({required this.tube, required this.isSelected});

  final TubeModel tube;
  final bool isSelected;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 8, size.width - 4, size.height - 12),
      const Radius.circular(14),
    );

    final borderPaint = Paint()
      ..color = isSelected ? AppColors.primary : AppColors.tubeBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3 : 2;

    final fillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(rect, fillPaint);
    canvas.drawRRect(rect, borderPaint);

    if (tube.colors.isEmpty) return;

    final blockHeight = (size.height - 20) / tube.capacity;
    final bottom = size.height - 14;

    for (var i = 0; i < tube.colors.length; i++) {
      final color = AppColors.getLiquidColor(tube.colors[i]);
      final blockTop = bottom - (i + 1) * blockHeight;
      final blockRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(8, blockTop + 1, size.width - 16, blockHeight - 2),
        const Radius.circular(8),
      );

      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.9),
          color,
        ],
      );

      final paint = Paint()
        ..shader = gradient.createShader(blockRect.outerRect);
      canvas.drawRRect(blockRect, paint);

      final shine = Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            blockRect.left + 4,
            blockRect.top + 2,
            (blockRect.width) * 0.3,
            blockHeight * 0.4,
          ),
          const Radius.circular(4),
        ),
        shine,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TubePainter oldDelegate) {
    return oldDelegate.tube.colors != tube.colors ||
        oldDelegate.isSelected != isSelected;
  }
}
