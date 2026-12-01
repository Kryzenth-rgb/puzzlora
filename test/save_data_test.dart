import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/data/models/save_data.dart';

void main() {
  test('Une nouvelle partie démarre avec les valeurs par défaut', () {
    final data = SaveData.defaults();
    expect(data.level, 1);
    expect(data.experience, 0);
    expect(data.shards, 0);
    expect(data.grantedRewardIds, isEmpty);
    expect(data.lastActivity, isNull);
  });

  test('Écriture puis lecture JSON : aucune donnée perdue', () {
    final original = SaveData.defaults()
        .copyWith(
          nickname: 'Léa',
          level: 4,
          experience: 450,
          shards: 120,
          grantedRewardIds: ['a', 'b'],
          debugTouches: 7,
        )
        .withActivity(DateTime.utc(2026, 11, 27, 19, 30));

    final restored = SaveData.fromJson(original.toJson());

    expect(restored.toJson(), original.toJson());
  });

  test('Une lecture avec des valeurs invalides retombe sur les défauts', () {
    final data = SaveData.fromJson({
      'nickname': 5,
      'level': 'x',
      'shards': -3,
      'grantedRewardIds': 'oups',
      'lastActivity': 'pas une date',
    });

    expect(data.toJson(), SaveData.defaults().toJson());
  });

  test('Une récompense n\'est accordée qu\'une seule fois', () {
    final first = SaveData.defaults()
        .grantReward(rewardId: 'level_up_2', shards: 10, experience: 20);
    final second =
        first.grantReward(rewardId: 'level_up_2', shards: 10, experience: 20);

    expect(first.shards, 10);
    expect(first.experience, 20);
    expect(second.shards, 10);
    expect(second.experience, 20);
    expect(second.grantedRewardIds, ['level_up_2']);
  });

  test('Deux récompenses différentes se cumulent', () {
    final data = SaveData.defaults()
        .grantReward(rewardId: 'a', shards: 10)
        .grantReward(rewardId: 'b', shards: 5);

    expect(data.shards, 15);
  });
}
