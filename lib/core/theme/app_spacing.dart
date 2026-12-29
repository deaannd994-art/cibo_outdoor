/// Token jarak (skala 8pt), radius, dan durasi gerak Cibo Outdoor.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double pageMargin = 16;
  static const double desktopPageMargin = 32;
  static const double maxContentWidth = 1280;
  static const double adminSidebarWidth = 240;
}

class AppRadius {
  AppRadius._();

  static const double xs = 4;
  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double full = 9999;
}

class AppMotion {
  AppMotion._();

  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 240);
  static const Duration surfaceExit = Duration(milliseconds: 160);
}
