import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Skala tipografi Plus Jakarta Sans Cibo Outdoor dengan dukungan angka tabular.
class AppTextStyles {
  AppTextStyles._();

  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    required double height,
    double letterSpacing = 0,
    Color color = AppColors.onSurface,
    bool tabular = false,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: height / size,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: tabular ? tabularFeatures : null,
    );
  }

  static TextStyle displayLg({Color color = AppColors.onSurface}) => _base(
        size: 44,
        weight: FontWeight.w700,
        height: 52,
        letterSpacing: -0.88,
        color: color,
      );

  static TextStyle displayLgMobile({Color color = AppColors.onSurface}) =>
      _base(
        size: 32,
        weight: FontWeight.w700,
        height: 40,
        letterSpacing: -0.64,
        color: color,
      );

  static TextStyle displayMd({Color color = AppColors.onSurface}) => _base(
        size: 36,
        weight: FontWeight.w700,
        height: 44,
        letterSpacing: -0.72,
        color: color,
      );

  static TextStyle displayMdMobile({Color color = AppColors.onSurface}) =>
      _base(
        size: 28,
        weight: FontWeight.w700,
        height: 36,
        letterSpacing: -0.56,
        color: color,
      );

  static TextStyle headlineLg({Color color = AppColors.onSurface}) => _base(
        size: 32,
        weight: FontWeight.w700,
        height: 40,
        letterSpacing: -0.48,
        color: color,
      );

  static TextStyle headlineMd({Color color = AppColors.onSurface}) => _base(
        size: 24,
        weight: FontWeight.w700,
        height: 32,
        letterSpacing: -0.36,
        color: color,
      );

  static TextStyle headlineSm({Color color = AppColors.onSurface}) => _base(
        size: 20,
        weight: FontWeight.w700,
        height: 28,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle titleLg({Color color = AppColors.onSurface}) => _base(
        size: 18,
        weight: FontWeight.w600,
        height: 26,
        letterSpacing: -0.18,
        color: color,
      );

  static TextStyle titleMd({Color color = AppColors.onSurface}) => _base(
        size: 16,
        weight: FontWeight.w600,
        height: 24,
        color: color,
      );

  static TextStyle titleSm({Color color = AppColors.onSurface}) => _base(
        size: 14,
        weight: FontWeight.w600,
        height: 20,
        color: color,
      );

  static TextStyle bodyLg({Color color = AppColors.onSurface}) => _base(
        size: 16,
        weight: FontWeight.w400,
        height: 24,
        color: color,
      );

  static TextStyle bodyMd({Color color = AppColors.onSurface}) => _base(
        size: 14,
        weight: FontWeight.w400,
        height: 21,
        color: color,
      );

  static TextStyle bodySm({Color color = AppColors.onSurfaceVariant}) => _base(
        size: 12,
        weight: FontWeight.w400,
        height: 18,
        color: color,
      );

  static TextStyle labelLg({Color color = AppColors.onSurface}) => _base(
        size: 14,
        weight: FontWeight.w600,
        height: 20,
        letterSpacing: 0.14,
        color: color,
      );

  static TextStyle labelMd({Color color = AppColors.onSurface}) => _base(
        size: 12,
        weight: FontWeight.w600,
        height: 16,
        letterSpacing: 0.24,
        color: color,
      );

  static TextStyle labelSm({Color color = AppColors.onSurfaceVariant}) => _base(
        size: 11,
        weight: FontWeight.w600,
        height: 15,
        letterSpacing: 0.22,
        color: color,
      );

  static TextStyle priceLg({Color color = AppColors.onSurface}) => _base(
        size: 20,
        weight: FontWeight.w700,
        height: 28,
        color: color,
        tabular: true,
      );

  static TextStyle priceMd({Color color = AppColors.onSurface}) => _base(
        size: 16,
        weight: FontWeight.w700,
        height: 24,
        color: color,
        tabular: true,
      );

  static TextStyle priceSm({Color color = AppColors.onSurface}) => _base(
        size: 14,
        weight: FontWeight.w700,
        height: 20,
        color: color,
        tabular: true,
      );
}
