/// Grid 4/8 pt.
abstract final class AppSpacing {
  static const double xs = 4, sm = 8, md = 16, lg = 24, xl = 32;
}

abstract final class AppSizes {
  static const double button = 52; // 52px logis (dp/pt)
  static const double buttonGap = 12;
  static const double metricWidth = 240;
}

abstract final class AppRadius {
  static const double md = 12, lg = 20;
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
}
