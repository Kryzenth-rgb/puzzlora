/// Barème de score de Block Puzzle (GDD, section 4.5).
///
/// Le GDD fixe 1 point par case et 10 points par ligne ou colonne, et
/// demande un bonus cumulatif pour les suppressions simultanées sans en
/// donner le montant. Choix retenu : bonus = unité x n x (n - 1) / 2, soit
/// 0, 10, 30, 60, 100... pour 1, 2, 3, 4, 5 lignes. Valeurs modifiables ici.
class ScoreConfig {
  const ScoreConfig({
    this.perCell = 1,
    this.perLine = 10,
    this.multiLineBonusUnit = 10,
  });

  final int perCell;
  final int perLine;
  final int multiLineBonusUnit;

  /// Bonus pour [lines] lignes ou colonnes supprimées en même temps.
  int multiLineBonus(int lines) {
    if (lines < 0) {
      throw ArgumentError.value(lines, 'lines', 'ne peut pas être négatif');
    }
    if (lines <= 1) return 0;
    return multiLineBonusUnit * lines * (lines - 1) ~/ 2;
  }

  /// Points gagnés pour un placement de [cells] cases qui supprime [lines]
  /// lignes ou colonnes.
  int forPlacement({required int cells, required int lines}) {
    if (cells < 0) {
      throw ArgumentError.value(cells, 'cells', 'ne peut pas être négatif');
    }
    return cells * perCell + lines * perLine + multiLineBonus(lines);
  }
}
