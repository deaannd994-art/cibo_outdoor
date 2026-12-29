import 'package:flutter/material.dart';

/// Breakpoint adaptif resmi:
/// - Mobile: < 600px
/// - Tablet: 600px – 1024px
/// - Desktop/Web: > 1024px
enum DeviceScreenType { mobile, tablet, desktop }

class AppResponsive {
  AppResponsive._();

  static const double mobileMax = 600;
  static const double tabletMax = 1024;

  static DeviceScreenType of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width > tabletMax) return DeviceScreenType.desktop;
    if (width >= mobileMax) return DeviceScreenType.tablet;
    return DeviceScreenType.mobile;
  }

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileMax;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobileMax && width <= tabletMax;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width > tabletMax;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 900;

  static int catalogColumns(double width) {
    if (width > 1200) return 4;
    if (width > 860) return 3;
    return 2;
  }
}
