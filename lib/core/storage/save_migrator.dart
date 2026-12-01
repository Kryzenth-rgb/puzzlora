/// Version actuelle du format de sauvegarde.
const int kSaveVersion = 1;

typedef SaveMigration = Map<String, dynamic> Function(
  Map<String, dynamic> data,
);

/// Fait évoluer d'anciennes sauvegardes vers le format actuel.
class SaveMigrator {
  const SaveMigrator({
    required this.currentVersion,
    this.migrations = const {},
  });

  final int currentVersion;

  /// migrations[n] transforme les données de la version n vers n + 1.
  final Map<int, SaveMigration> migrations;

  /// Retourne null si la version est inconnue : plus récente que
  /// l'application, invalide, ou s'il manque une étape de migration.
  Map<String, dynamic>? migrate(int version, Map<String, dynamic> data) {
    if (version < 1 || version > currentVersion) return null;
    var current = Map<String, dynamic>.from(data);
    for (var v = version; v < currentVersion; v++) {
      final step = migrations[v];
      if (step == null) return null;
      current = step(current);
    }
    return current;
  }
}
