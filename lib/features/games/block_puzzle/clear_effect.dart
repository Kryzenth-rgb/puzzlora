import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ce qui vient de disparaître après un coup. Sert uniquement à
/// l'animation, jamais aux règles.
class ClearEffect {
  const ClearEffect({
    required this.id,
    required this.cells,
    required this.lines,
    required this.points,
  });

  /// Numéro croissant : chaque coup qui vide des lignes a le sien.
  final int id;

  /// Cases vidées : numéro de case (ligne x taille + colonne) -> pièce.
  final Map<int, String> cells;

  /// Lignes et colonnes vidées en même temps.
  final int lines;

  /// Points gagnés avec ce coup.
  final int points;

  /// Mot d'encouragement selon le nombre de lignes vidées d'un coup.
  String get word => wordForLines(lines);

  /// « Combo ×N » à partir de deux lignes d'un coup, sinon rien.
  String? get comboLabel => lines >= 2 ? 'Combo ×$lines' : null;

  static String wordForLines(int lines) {
    if (lines <= 1) return 'Bien !';
    if (lines == 2) return 'Super !';
    if (lines == 3) return 'Excellent !';
    if (lines == 4) return 'Incroyable !';
    return 'Phénoménal !';
  }
}

/// Dernier effet de disparition à jouer (null = aucun).
final clearEffectProvider =
    StateProvider.autoDispose<ClearEffect?>((ref) => null);
