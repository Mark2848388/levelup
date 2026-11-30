enum Rank { bronze, silver, gold, platinum, diamond, master, grandmaster }

extension RankExtension on Rank {
  String get title => switch (this) {
    Rank.bronze => 'Bronze', Rank.silver => 'Silver', Rank.gold => 'Gold',
    Rank.platinum => 'Platinum', Rank.diamond => 'Diamond',
    Rank.master => 'Master', Rank.grandmaster => 'Grandmaster',
  };
  String get emoji => switch (this) {
    Rank.bronze => '🥉', Rank.silver => '🥈', Rank.gold => '🥇',
    Rank.platinum => '💎', Rank.diamond => '💠', Rank.master => '👑',
    Rank.grandmaster => '🔥',
  };
  static Rank fromLevel(int level) {
    if (level >= 80) return Rank.grandmaster;
    if (level >= 60) return Rank.master;
    if (level >= 45) return Rank.diamond;
    if (level >= 30) return Rank.platinum;
    if (level >= 18) return Rank.gold;
    if (level >= 8) return Rank.silver;
    return Rank.bronze;
  }
}

class UserModel {
  final String uid, displayName, friendCode;
  final String? photoUrl;
  final int level, xp, totalXp, currentStreak, bestStreak;
  final Rank rank;
  final Map<String,double> stats;
  final List<String> friendIds;
  final DateTime createdAt;
  final DateTime? lastActiveAt;
  const UserModel({
    required this.uid, required this.displayName, this.friendCode = '',
    this.photoUrl, this.level = 1, this.xp = 0, this.totalXp = 0,
    this.rank = Rank.bronze, this.currentStreak = 0, this.bestStreak = 0,
    this.stats = const {'strength':0,'endurance':0,'discipline':0,'consistency':0,'focus':0},
    this.friendIds = const [], required this.createdAt, this.lastActiveAt,
  });
  int get xpToNextLevel => (100 * level * 1.4).round();
  double get levelProgress => xpToNextLevel == 0 ? 0 : xp / xpToNextLevel;
  factory UserModel.fromMap(Map<String,dynamic> m) {
    final statsRaw = (m['stats'] as Map?) ?? {};
    return UserModel(
      uid: (m['id'] ?? m['uid']).toString(),
      displayName: (m['display_name'] ?? m['displayName'] ?? 'Player').toString(),
      friendCode: (m['friend_code'] ?? '').toString(),
      photoUrl: m['photo_url'] as String?,
      level: (m['level'] as num?)?.toInt() ?? 1,
      xp: (m['xp'] as num?)?.toInt() ?? 0,
      totalXp: ((m['total_xp'] ?? m['totalXp']) as num?)?.toInt() ?? 0,
      rank: Rank.values.firstWhere((r)=>r.name == (m['rank'] ?? 'bronze'), orElse: ()=>Rank.bronze),
      currentStreak: (m['current_streak'] as num?)?.toInt() ?? 0,
      bestStreak: (m['best_streak'] as num?)?.toInt() ?? 0,
      stats: statsRaw.map((k,v)=>MapEntry(k.toString(), (v as num).toDouble())),
      friendIds: List<String>.from(m['friend_ids'] ?? []),
      createdAt: DateTime.tryParse((m['created_at'] ?? '').toString()) ?? DateTime.now(),
      lastActiveAt: DateTime.tryParse((m['last_active_at'] ?? '').toString()),
    );
  }
}
