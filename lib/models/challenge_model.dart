enum ChallengeType { xpRace, workoutCount, streak, calories }
enum ChallengeStatus { pending, active, completed, declined, expired }

class ChallengeModel {
  final String id;
  final String creatorId;
  final String opponentId;
  final ChallengeType type;
  final ChallengeStatus status;
  final int targetValue;
  final int creatorProgress;
  final int opponentProgress;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime createdAt;
  final String? winnerId;
  final String? title;

  // Optional display fields (joined)
  final String? creatorName;
  final String? opponentName;

  const ChallengeModel({
    required this.id,
    required this.creatorId,
    required this.opponentId,
    required this.type,
    required this.status,
    required this.targetValue,
    this.creatorProgress = 0,
    this.opponentProgress = 0,
    required this.startsAt,
    required this.endsAt,
    required this.createdAt,
    this.winnerId,
    this.title,
    this.creatorName,
    this.opponentName,
  });

  bool get isFinished =>
      status == ChallengeStatus.completed ||
      status == ChallengeStatus.expired ||
      DateTime.now().isAfter(endsAt);

  int progressFor(String uid) =>
      uid == creatorId ? creatorProgress : opponentProgress;

  int opponentProgressFor(String uid) =>
      uid == creatorId ? opponentProgress : creatorProgress;

  String typeTitle() {
    switch (type) {
      case ChallengeType.xpRace:
        return 'Гонка XP';
      case ChallengeType.workoutCount:
        return 'Больше тренировок';
      case ChallengeType.streak:
        return 'Стрик';
      case ChallengeType.calories:
        return 'Калории';
    }
  }

  String typeEmoji() {
    switch (type) {
      case ChallengeType.xpRace:
        return '⚡';
      case ChallengeType.workoutCount:
        return '🏋️';
      case ChallengeType.streak:
        return '🔥';
      case ChallengeType.calories:
        return '🔥';
    }
  }

  factory ChallengeModel.fromMap(Map<String, dynamic> m) {
    return ChallengeModel(
      id: m['id'].toString(),
      creatorId: m['creator_id'].toString(),
      opponentId: m['opponent_id'].toString(),
      type: ChallengeType.values.firstWhere(
        (t) => t.name == m['type'],
        orElse: () => ChallengeType.xpRace,
      ),
      status: ChallengeStatus.values.firstWhere(
        (s) => s.name == m['status'],
        orElse: () => ChallengeStatus.pending,
      ),
      targetValue: (m['target_value'] as num?)?.toInt() ?? 100,
      creatorProgress: (m['creator_progress'] as num?)?.toInt() ?? 0,
      opponentProgress: (m['opponent_progress'] as num?)?.toInt() ?? 0,
      startsAt: DateTime.parse(m['starts_at'].toString()),
      endsAt: DateTime.parse(m['ends_at'].toString()),
      createdAt: DateTime.parse(m['created_at'].toString()),
      winnerId: m['winner_id']?.toString(),
      title: m['title'] as String?,
      creatorName: m['creator_name'] as String?,
      opponentName: m['opponent_name'] as String?,
    );
  }

  Map<String, dynamic> toInsertMap() => {
        'id': id,
        'creator_id': creatorId,
        'opponent_id': opponentId,
        'type': type.name,
        'status': status.name,
        'target_value': targetValue,
        'creator_progress': creatorProgress,
        'opponent_progress': opponentProgress,
        'starts_at': startsAt.toUtc().toIso8601String(),
        'ends_at': endsAt.toUtc().toIso8601String(),
        'title': title,
      };
}
