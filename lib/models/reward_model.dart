class Reward {
  final RewardType type;
  final String description;
  final int pointsRequired;

  Reward({
    required this.type,
    required this.description,
    required this.pointsRequired,
  });
}

class UserProgress {
  int points;
  Map<String, bool> claimedToday;

  UserProgress({
    required this.points,
    required this.claimedToday,
  });

  factory UserProgress.fromMap(Map<String, dynamic> map) {
    return UserProgress(
      points: map['points'] ?? 0,
      claimedToday: Map<String, bool>.from(map['claimedToday'] ??
          {
            'morning': false,
            'afternoon': false,
            'evening': false,
            'night': false,
          }),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'points': points,
      'claimedToday': claimedToday,
    };
  }
}

final List<Reward> rewards = [
  Reward(
    type: RewardType.bronze,
    description: 'Filter by time of day',
    pointsRequired: 0,
  ),
  Reward(
    type: RewardType.silver,
    description: 'Filter by user recordings',
    pointsRequired: 1,
  ),
  Reward(
    type: RewardType.gold,
    description: 'Filter by date range',
    pointsRequired: 5,
  ),
  Reward(
    type: RewardType.platinum,
    description: 'Filter by noise tag',
    pointsRequired: 10,
  ),
];

enum RewardType {
  bronze,
  silver,
  gold,
  platinum,
}
