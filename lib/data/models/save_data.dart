/// Données sauvegardées du joueur (GDD, partie VIII).
class SaveData {
  const SaveData({
    required this.nickname,
    required this.level,
    required this.experience,
    required this.shards,
    required this.grantedRewardIds,
    required this.lastActivity,
    required this.debugTouches,
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.vibrationEnabled = true,
    this.animationsEnabled = true,
    this.blockBestScore = 0,
    this.blockSkin = 'classic',
  });

  /// Valeurs par défaut d'une nouvelle partie.
  factory SaveData.defaults() => const SaveData(
        nickname: 'Joueur',
        level: 1,
        experience: 0,
        shards: 0,
        grantedRewardIds: <String>[],
        lastActivity: null,
        debugTouches: 0,
      );

  /// Lecture tolérante : toute valeur absente ou invalide devient la
  /// valeur par défaut, sans jamais faire planter l'application.
  factory SaveData.fromJson(Map<String, dynamic> json) {
    final defaults = SaveData.defaults();
    final rewards = json['grantedRewardIds'];
    final activity = json['lastActivity'];
    final skin = json['blockSkin'];
    return SaveData(
      nickname: json['nickname'] is String
          ? json['nickname'] as String
          : defaults.nickname,
      level: _readInt(json['level'], defaults.level, min: 1),
      experience: _readInt(json['experience'], defaults.experience),
      shards: _readInt(json['shards'], defaults.shards),
      grantedRewardIds: rewards is List
          ? rewards.whereType<String>().toList(growable: false)
          : defaults.grantedRewardIds,
      lastActivity: activity is String ? DateTime.tryParse(activity) : null,
      debugTouches: _readInt(json['debugTouches'], defaults.debugTouches),
      soundEnabled: _readBool(json['soundEnabled'], defaults.soundEnabled),
      musicEnabled: _readBool(json['musicEnabled'], defaults.musicEnabled),
      vibrationEnabled:
          _readBool(json['vibrationEnabled'], defaults.vibrationEnabled),
      animationsEnabled:
          _readBool(json['animationsEnabled'], defaults.animationsEnabled),
      blockBestScore:
          _readInt(json['blockBestScore'], defaults.blockBestScore),
      blockSkin: skin is String && skin.isNotEmpty ? skin : defaults.blockSkin,
    );
  }

  final String nickname;
  final int level;
  final int experience;

  /// Monnaie virtuelle (Éclats).
  final int shards;

  /// Identifiants des récompenses déjà accordées (jamais deux fois).
  final List<String> grantedRewardIds;
  final DateTime? lastActivity;

  /// Compteur provisoire pour tester la sauvegarde. À retirer plus tard.
  final int debugTouches;

  // Réglages (GDD, section 3.5).
  final bool soundEnabled;
  final bool musicEnabled;
  final bool vibrationEnabled;
  final bool animationsEnabled;

  /// Meilleur score de Block Puzzle (mode classique).
  final int blockBestScore;

  /// Style des blocs de Block Puzzle (identifiant du style).
  final String blockSkin;

  static int _readInt(Object? value, int fallback, {int min = 0}) {
    if (value is int && value >= min) return value;
    return fallback;
  }

  static bool _readBool(Object? value, bool fallback) {
    if (value is bool) return value;
    return fallback;
  }

  Map<String, dynamic> toJson() => {
        'nickname': nickname,
        'level': level,
        'experience': experience,
        'shards': shards,
        'grantedRewardIds': grantedRewardIds,
        'lastActivity': lastActivity?.toIso8601String(),
        'debugTouches': debugTouches,
        'soundEnabled': soundEnabled,
        'musicEnabled': musicEnabled,
        'vibrationEnabled': vibrationEnabled,
        'animationsEnabled': animationsEnabled,
        'blockBestScore': blockBestScore,
        'blockSkin': blockSkin,
      };

  SaveData copyWith({
    String? nickname,
    int? level,
    int? experience,
    int? shards,
    List<String>? grantedRewardIds,
    int? debugTouches,
    bool? soundEnabled,
    bool? musicEnabled,
    bool? vibrationEnabled,
    bool? animationsEnabled,
    int? blockBestScore,
    String? blockSkin,
  }) =>
      SaveData(
        nickname: nickname ?? this.nickname,
        level: level ?? this.level,
        experience: experience ?? this.experience,
        shards: shards ?? this.shards,
        grantedRewardIds: grantedRewardIds ?? this.grantedRewardIds,
        lastActivity: lastActivity,
        debugTouches: debugTouches ?? this.debugTouches,
        soundEnabled: soundEnabled ?? this.soundEnabled,
        musicEnabled: musicEnabled ?? this.musicEnabled,
        vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
        animationsEnabled: animationsEnabled ?? this.animationsEnabled,
        blockBestScore: blockBestScore ?? this.blockBestScore,
        blockSkin: blockSkin ?? this.blockSkin,
      );

  SaveData withActivity(DateTime moment) => SaveData(
        nickname: nickname,
        level: level,
        experience: experience,
        shards: shards,
        grantedRewardIds: grantedRewardIds,
        lastActivity: moment,
        debugTouches: debugTouches,
        soundEnabled: soundEnabled,
        musicEnabled: musicEnabled,
        vibrationEnabled: vibrationEnabled,
        animationsEnabled: animationsEnabled,
        blockBestScore: blockBestScore,
        blockSkin: blockSkin,
      );

  /// Garde le meilleur score de Block Puzzle : il ne baisse jamais.
  SaveData withBlockScore(int score) =>
      score > blockBestScore ? copyWith(blockBestScore: score) : this;

  /// Accorde une récompense une seule fois. Si l'identifiant a déjà été
  /// accordé, rien ne change.
  SaveData grantReward({
    required String rewardId,
    int shards = 0,
    int experience = 0,
  }) {
    if (grantedRewardIds.contains(rewardId)) return this;
    return copyWith(
      shards: this.shards + shards,
      experience: this.experience + experience,
      grantedRewardIds: [...grantedRewardIds, rewardId],
    );
  }
}
