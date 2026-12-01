import 'dart:ui';

/// Palette officielle Puzzlora (GDD, section 2.2).
/// Toutes les couleurs de l'application viennent d'ici.
abstract final class AppColors {
  // Fonds
  static const Color backgroundPrimary = Color(0xFF11182B); // Bleu nuit
  static const Color backgroundSecondary = Color(0xFF202B45); // Bleu ardoise

  // Couleurs de marque
  static const Color primary = Color(0xFF7957F5); // Violet
  static const Color secondary = Color(0xFF40C8E8); // Cyan
  static const Color accent = Color(0xFFFF856F); // Corail
  static const Color reward = Color(0xFFFFC857); // Or doux

  // Textes
  static const Color textPrimary = Color(0xFFF7F8FC); // Blanc cassé
  static const Color textSecondary = Color(0xFFA9B4CB); // Gris bleuté

  // États
  static const Color success = Color(0xFF62D6A2); // Vert doux
  static const Color error = Color(0xFFFF6B78); // Rouge corail
}
