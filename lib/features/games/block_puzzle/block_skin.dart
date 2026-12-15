import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Les styles visuels des blocs de Block Puzzle. Ils changent seulement
/// l'apparence, jamais les règles ni la difficulté.
enum BlockSkin {
  classic('classic', 'Classique', 'Blocs en biseau, nets et lisibles.'),
  crystal('crystal', 'Cristal', 'Gemmes taillées qui captent la lumière.'),
  jelly('jelly', 'Gelée', 'Blocs doux, brillants et rebondis.'),
  biscuit('biscuit', 'Biscuit', 'Petits biscuits dorés, glacés à la couleur.'),
  wood('wood', 'Bois', 'Blocs de bois teintés, au veinage chaleureux.'),
  neon('neon', 'Néon', 'Contours lumineux sur fond sombre.');

  const BlockSkin(this.id, this.label, this.description);

  final String id;
  final String label;
  final String description;

  /// Retrouve un style à partir de son identifiant. Un identifiant inconnu
  /// ou absent donne le style Classique.
  static BlockSkin fromId(String? id) {
    for (final skin in values) {
      if (skin.id == id) return skin;
    }
    return BlockSkin.classic;
  }
}

/// Style actuellement utilisé par les blocs. La valeur enregistrée est
/// fournie au démarrage de l'application.
final blockSkinProvider = StateProvider<BlockSkin>((ref) => BlockSkin.classic);
