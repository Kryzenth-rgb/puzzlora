/// Courbe d'expérience du joueur (GDD, section 9).
///
/// Niveaux 1 à 5 : valeurs du GDD (0, 100, 250, 450, 700 XP cumulés).
/// Au-delà : même suite prolongée par la formule
/// 25 x (niveau - 1) x (niveau + 2), qui ralentit progressivement.
abstract final class ProgressionConfig {
  static const int maxLevel = 100;

  /// XP cumulés nécessaires pour atteindre [level].
  static int experienceForLevel(int level) {
    if (level <= 1) return 0;
    return 25 * (level - 1) * (level + 2);
  }

  /// Niveau correspondant à une quantité d'XP cumulés.
  static int levelForExperience(int experience) {
    var level = 1;
    while (level < maxLevel && experienceForLevel(level + 1) <= experience) {
      level++;
    }
    return level;
  }
}
