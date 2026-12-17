/// Layout and spacing values shared across screens.
class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Cards in the project grid never get wider than this on desktop.
  static const double contentMaxWidth = 900;

  /// Phone / tablet breakpoint. Below this we use bottom nav and sheets.
  static const double breakpoint = 720;

  /// Minimum tap target size required by the design.
  static const double tapTarget = 44;
}

/// Common border radius values.
class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 100;
}
