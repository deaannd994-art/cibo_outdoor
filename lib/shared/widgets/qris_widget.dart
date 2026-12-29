import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Visualisasi QR Code deterministik (untuk QRIS & Kode Ambil Toko) tanpa dependency eksternal.
class QrisVisualWidget extends StatelessWidget {
  const QrisVisualWidget({
    super.key,
    required this.seed,
    this.size = 180,
  });

  final String seed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: CustomPaint(
        painter: _QrMatrixPainter(seed),
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  _QrMatrixPainter(this.seed);

  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 21;
    final cell = size.width / grid;
    final paint = Paint()..color = AppColors.charcoal;

    int hash = 5381;
    for (final code in seed.codeUnits) {
      hash = ((hash << 5) + hash) + code;
    }

    bool isFinder(int r, int c) {
      return (r < 7 && c < 7) ||
          (r < 7 && c >= grid - 7) ||
          (r >= grid - 7 && c < 7);
    }

    void drawFinder(int top, int left) {
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 7; c++) {
          final outer = r == 0 || r == 6 || c == 0 || c == 6;
          final inner = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          if (outer || inner) {
            canvas.drawRect(
              Rect.fromLTWH((left + c) * cell, (top + r) * cell, cell, cell),
              paint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, grid - 7);
    drawFinder(grid - 7, 0);

    for (int r = 0; r < grid; r++) {
      for (int c = 0; c < grid; c++) {
        if (isFinder(r, c)) continue;
        final val = ((hash ^ (r * 31 + c * 17)) * 2654435761) & 0xFFFF;
        if (val % 3 != 0) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell - 0.3, cell - 0.3),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
