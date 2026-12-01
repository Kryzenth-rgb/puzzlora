/// Dimensions communes Puzzlora (marges, rayons, tailles).
abstract final class AppDimensions {
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  static const double radiusSmall = 12;
  static const double radiusMedium = 16;
  static const double radiusLarge = 24;

  static const double minTouchTarget = 48;
  static const double buttonHeight = 56;
}

/// Durées d'animation (GDD, section 2.6).
abstract final class AppDurations {
  static const Duration interaction = Duration(milliseconds: 140);
  static const Duration transition = Duration(milliseconds: 240);
  static const Duration reward = Duration(milliseconds: 450);
}
