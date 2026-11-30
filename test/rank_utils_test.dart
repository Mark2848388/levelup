import 'package:flutter_test/flutter_test.dart';
import 'package:levelup_app/models/user_model.dart';
import 'package:levelup_app/utils/rank_utils.dart';

void main() {
  test('rank thresholds map to the seven sprite ranks', () {
    expect(RankUtils.rankFromLevel(1), Rank.bronze);
    expect(RankUtils.rankFromLevel(8), Rank.silver);
    expect(RankUtils.rankFromLevel(18), Rank.gold);
    expect(RankUtils.rankFromLevel(30), Rank.platinum);
    expect(RankUtils.rankFromLevel(45), Rank.diamond);
    expect(RankUtils.rankFromLevel(60), Rank.master);
    expect(RankUtils.rankFromLevel(80), Rank.grandmaster);
  });

  test('XP rolls over to the next level', () {
    final result = RankUtils.applyXp(
      currentLevel: 1,
      currentXp: 0,
      earnedXp: RankUtils.xpForLevel(1),
    );
    expect(result.level, 2);
    expect(result.xp, 0);
    expect(result.leveledUp, isTrue);
  });
}
