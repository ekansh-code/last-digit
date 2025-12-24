/// Match Model
/// Represents a cricket match
class MatchModel {
  final String id;
  final String matchName;
  final String team1;
  final String team2;
  final DateTime matchDate;
  final DateTime stopTime; // After this time, no contest entry allowed
  final String status; // 'upcoming', 'live', 'completed'
  final int? team1Score;
  final int? team2Score;
  final int? team1Wickets;
  final int? team2Wickets;
  final int? currentInning; // 1 or 2
  final int? currentInningScore; // Last digit of current inning score
  final int? inning1Score; // Score of inning 1
  final int? inning2Score; // Score of inning 2
  final DateTime? scoreUpdatedAt; // When scores were last updated
  final DateTime createdAt;

  MatchModel({
    required this.id,
    required this.matchName,
    required this.team1,
    required this.team2,
    required this.matchDate,
    required this.stopTime,
    required this.status,
    this.team1Score,
    this.team2Score,
    this.team1Wickets,
    this.team2Wickets,
    this.currentInning,
    this.currentInningScore,
    this.inning1Score,
    this.inning2Score,
    this.scoreUpdatedAt,
    required this.createdAt,
  });

  // Check if stopTime has passed
  bool get isStopTimePassed => DateTime.now().isAfter(stopTime);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'matchName': matchName,
      'team1': team1,
      'team2': team2,
      'matchDate': matchDate.toIso8601String(),
      'stopTime': stopTime.toIso8601String(),
      'status': status,
      'team1Score': team1Score,
      'team2Score': team2Score,
      'team1Wickets': team1Wickets,
      'team2Wickets': team2Wickets,
      'currentInning': currentInning,
      'currentInningScore': currentInningScore,
      'inning1Score': inning1Score,
      'inning2Score': inning2Score,
      'scoreUpdatedAt': scoreUpdatedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MatchModel.fromMap(Map<String, dynamic> map) {
    return MatchModel(
      id: map['id'] ?? '',
      matchName: map['matchName'] ?? '${map['team1'] ?? ''} vs ${map['team2'] ?? ''}',
      team1: map['team1'] ?? '',
      team2: map['team2'] ?? '',
      matchDate: map['matchDate'] != null
          ? DateTime.parse(map['matchDate'])
          : DateTime.now(),
      stopTime: map['stopTime'] != null
          ? DateTime.parse(map['stopTime'])
          : (map['matchDate'] != null
              ? DateTime.parse(map['matchDate'])
              : DateTime.now()),
      status: map['status'] ?? 'upcoming',
      team1Score: map['team1Score'],
      team2Score: map['team2Score'],
      team1Wickets: map['team1Wickets'],
      team2Wickets: map['team2Wickets'],
      currentInning: map['currentInning'],
      currentInningScore: map['currentInningScore'],
      inning1Score: map['inning1Score'],
      inning2Score: map['inning2Score'],
      scoreUpdatedAt: map['scoreUpdatedAt'] != null
          ? DateTime.parse(map['scoreUpdatedAt'])
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  MatchModel copyWith({
    String? id,
    String? matchName,
    String? team1,
    String? team2,
    DateTime? matchDate,
    DateTime? stopTime,
    String? status,
    int? team1Score,
    int? team2Score,
    int? team1Wickets,
    int? team2Wickets,
    int? currentInning,
    int? currentInningScore,
    int? inning1Score,
    int? inning2Score,
    DateTime? scoreUpdatedAt,
    DateTime? createdAt,
  }) {
    return MatchModel(
      id: id ?? this.id,
      matchName: matchName ?? this.matchName,
      team1: team1 ?? this.team1,
      team2: team2 ?? this.team2,
      matchDate: matchDate ?? this.matchDate,
      stopTime: stopTime ?? this.stopTime,
      status: status ?? this.status,
      team1Score: team1Score ?? this.team1Score,
      team2Score: team2Score ?? this.team2Score,
      team1Wickets: team1Wickets ?? this.team1Wickets,
      team2Wickets: team2Wickets ?? this.team2Wickets,
      currentInning: currentInning ?? this.currentInning,
      currentInningScore: currentInningScore ?? this.currentInningScore,
      inning1Score: inning1Score ?? this.inning1Score,
      inning2Score: inning2Score ?? this.inning2Score,
      scoreUpdatedAt: scoreUpdatedAt ?? this.scoreUpdatedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

