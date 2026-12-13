/// Les deux styles visuels de Block Puzzle. Ils changent seulement
/// l'apparence, jamais les règles ni la difficulté.
enum BlockStyle {
  crystal, // « Cristal » : blocs brillants et colorés
  classic, // « Classique » : sobre et net
}

extension BlockStyleLabel on BlockStyle {
  String get label => switch (this) {
        BlockStyle.crystal => 'Cristal',
        BlockStyle.classic => 'Classique',
      };
}
