/// Générateur pseudo-aléatoire déterministe.
///
/// Une même graine donne toujours la même suite, sur tous les téléphones et
/// toutes les versions de Dart. Les niveaux et les tirages de pièces en
/// dépendent : ne jamais changer cet algorithme sans migration.
class SeededRandom {
  SeededRandom(int seed) : _state = seed & _mask;

  static const int _mask = 0xFFFFFFFF;

  int _state;

  int _next() {
    _state = (_state * 1664525 + 1013904223) & _mask;
    return _state;
  }

  /// Entier dans [0, max[. [max] doit être supérieur à 0.
  int nextInt(int max) {
    if (max <= 0) {
      throw ArgumentError.value(max, 'max', 'doit être supérieur à 0');
    }
    return (_next() >> 8) % max;
  }
}
