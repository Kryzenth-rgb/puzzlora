import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/data/models/save_data.dart';

void main() {
  test('Le meilleur score de Block Puzzle part de 0', () {
    expect(SaveData.defaults().blockBestScore, 0);
  });

  test('Un score plus haut remplace le record, un score plus bas non', () {
    final first = SaveData.defaults().withBlockScore(120);

    expect(first.blockBestScore, 120);
    expect(first.withBlockScore(80).blockBestScore, 120);
    expect(first.withBlockScore(120).blockBestScore, 120);
    expect(first.withBlockScore(300).blockBestScore, 300);
  });

  test('Le record survit à l\'écriture puis à la lecture', () {
    final saved = SaveData.defaults().withBlockScore(4200);

    final restored = SaveData.fromJson(saved.toJson());

    expect(restored.blockBestScore, 4200);
  });

  test('Une ancienne sauvegarde sans record reste lisible', () {
    final data = SaveData.fromJson({'nickname': 'Léa', 'shards': 5});

    expect(data.blockBestScore, 0);
    expect(data.nickname, 'Léa');
    expect(data.shards, 5);
  });

  test('Un record invalide est ignoré', () {
    expect(SaveData.fromJson({'blockBestScore': -4}).blockBestScore, 0);
    expect(SaveData.fromJson({'blockBestScore': 'x'}).blockBestScore, 0);
  });

  test('Enregistrer un record ne change pas les autres données', () {
    final data = SaveData.defaults().copyWith(shards: 7).withBlockScore(50);

    expect(data.shards, 7);
    expect(data.blockBestScore, 50);
  });
}
